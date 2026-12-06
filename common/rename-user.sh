#!/usr/bin/env bash
# Renomeia o usuário de login e a pasta home (ex.: jeffersonx → jefferson),
# mantendo UID, GID, senha, grupos e todos os arquivos.
#
# Um usuário não pode ser renomeado enquanto tem processos rodando, então o
# trabalho é feito no próximo boot, antes da tela de login:
#
#   sudo ./common/rename-user.sh <novo-nome>   # agenda (não muda nada ainda)
#   reboot                                      # a troca acontece no boot
#   ...entrar com o novo nome (mesma senha)...
#   ./common/rename-user.sh --after             # ajustes da sessão (sem sudo)
#
#   sudo ./common/rename-user.sh --cancel       # desiste antes de reiniciar
#
# O que a troca faz no boot (log em /var/log/rename-user.log):
#   - backup de passwd, shadow, group, gshadow, subuid e subgid em /var/backups;
#   - usermod -l / groupmod -n / usermod -d -m: login, grupo e /home/<novo>
#     (dentro do mesmo sistema de arquivos é só um rename, sem copiar nada);
#   - subuid/subgid, AccountsService (foto e sessão do GDM) e sudoers.d;
#   - links simbólicos absolutos que apontavam para a home antiga;
#   - caminhos fixos em arquivos de texto conhecidos (favoritos do GTK, fish);
#   - /home/<antigo> vira um link para /home/<novo>: qualquer caminho antigo
#     gravado por algum programa continua funcionando.
# Se uma etapa falhar, o boot segue normal e a troca tenta completar no boot
# seguinte; todas as etapas conferem o estado antes de agir.
set -euo pipefail

self="$(readlink -f "${BASH_SOURCE[0]}")"
installed=/usr/local/sbin/dotfiles-rename-user
pending=/etc/dotfiles-rename-user.pending
unit=/etc/systemd/system/dotfiles-rename-user.service
log=/var/log/rename-user.log

die() { echo "ERRO: $*" >&2; exit 1; }
need_root() { [[ $EUID -eq 0 ]] || die "rode com sudo."; }

schedule() { # schedule <novo>
    need_root
    local new="$1" old="${SUDO_USER:-}"
    [[ -n $old && $old != root ]] || die "rode com sudo a partir do usuário que será renomeado."
    [[ $new =~ ^[a-z_][a-z0-9_-]{0,31}$ ]] || die "nome inválido: '$new' (minúsculas, dígitos, _ e -)."
    [[ $new != "$old" ]] || die "o nome novo é igual ao atual."
    ! getent passwd "$new" >/dev/null || die "já existe um usuário '$new'."
    ! getent group "$new" >/dev/null || die "já existe um grupo '$new'."
    local old_home; old_home="$(getent passwd "$old" | cut -d: -f6)"
    local new_home; new_home="$(dirname "$old_home")/$new"
    [[ -d $old_home && ! -L $old_home ]] || die "home atual não é um diretório comum: $old_home"
    [[ ! -e $new_home ]] || die "já existe $new_home."
    [[ $(stat -c %d "$old_home") == $(stat -c %d "$(dirname "$old_home")") ]] \
        || die "$old_home é um ponto de montagem próprio; este script só trata home dentro de /home."
    [[ $(id -gn "$old") == "$old" ]] || die "o grupo primário de '$old' não se chama '$old'; ajuste à mão."

    install -m 755 "$self" "$installed"
    printf 'OLD=%q\nNEW=%q\nOLD_HOME=%q\nNEW_HOME=%q\n' "$old" "$new" "$old_home" "$new_home" >"$pending"
    # Before=keyd.service: o keyd lê /etc/keyd/*.conf (links para a home) uma vez
    # ao iniciar; se subir durante a troca, encontra o link quebrado e fica sem
    # mapeamento até um `keyd reload`.
    cat >"$unit" <<EOF
[Unit]
Description=Dotfiles: renomear usuario $old para $new
ConditionPathExists=$pending
After=local-fs.target
Before=display-manager.service systemd-user-sessions.service getty.target keyd.service

[Service]
Type=oneshot
ExecStart=$installed --run
StandardOutput=append:$log
StandardError=append:$log

[Install]
WantedBy=multi-user.target
EOF
    systemctl daemon-reload
    systemctl enable dotfiles-rename-user.service >/dev/null
    cat <<EOF
Agendado: $old → $new   ($old_home → $new_home)
Nada mudou ainda. Feche seus programas e reinicie; no boot a troca é feita
antes da tela de login. Depois entre como '$new' (mesma senha) e rode:
    ~/Áreas/dotfiles/common/rename-user.sh --after
Para desistir antes de reiniciar: sudo $self --cancel
EOF
}

cancel() {
    need_root
    systemctl disable dotfiles-rename-user.service >/dev/null 2>&1 || true
    for f in "$pending" "$unit" "$installed"; do [[ -e $f ]] && unlink "$f"; done
    systemctl daemon-reload
    echo "Cancelado: nada será renomeado."
}

run() { # no boot, como root
    need_root
    # shellcheck disable=SC1090
    source "$pending"
    echo "=== $(date -Is) rename-user: $OLD → $NEW"
    if pgrep -u "$(id -u "$OLD" 2>/dev/null || id -u "$NEW")" >/dev/null 2>&1; then
        die "há processos do usuário rodando; a troca só roda antes do login."
    fi

    local backup=/var/backups/rename-user
    if [[ ! -d $backup ]]; then
        install -d -m 700 "$backup"
        cp -a /etc/passwd /etc/shadow /etc/group /etc/gshadow /etc/subuid /etc/subgid "$backup/"
        echo "backup em $backup"
    fi

    if getent passwd "$OLD" >/dev/null; then
        usermod -l "$NEW" "$OLD"
        echo "login renomeado"
    fi
    if getent group "$OLD" >/dev/null; then
        groupmod -n "$NEW" "$OLD"
        echo "grupo renomeado"
    fi
    if [[ -d $OLD_HOME && ! -L $OLD_HOME && ! -e $NEW_HOME ]]; then
        usermod -d "$NEW_HOME" -m "$NEW"
        echo "home movida para $NEW_HOME"
    elif [[ $(getent passwd "$NEW" | cut -d: -f6) != "$NEW_HOME" ]]; then
        usermod -d "$NEW_HOME" "$NEW"
    fi
    [[ -d $NEW_HOME ]] || die "$NEW_HOME não existe depois da troca."

    # Faixas de sub-UID/GID (Podman rootless): o usermod nem sempre renomeia.
    sed -i "s/^$OLD:/$NEW:/" /etc/subuid /etc/subgid

    # GDM/AccountsService: foto, idioma e última sessão.
    local as=/var/lib/AccountsService
    for d in users icons; do
        [[ -e $as/$d/$OLD && ! -e $as/$d/$NEW ]] && mv "$as/$d/$OLD" "$as/$d/$NEW"
    done
    [[ -f $as/users/$NEW ]] && sed -i "s|$as/icons/$OLD\$|$as/icons/$NEW|" "$as/users/$NEW"

    # sudoers.d que cite o nome antigo (o grupo wheel não precisa de ajuste).
    local f tmp
    for f in /etc/sudoers.d/*; do
        [[ -f $f ]] && grep -qw "$OLD" "$f" || continue
        tmp="$(mktemp)"
        sed "s/\b$OLD\b/$NEW/g" "$f" >"$tmp"
        if visudo -cf "$tmp" >/dev/null; then cat "$tmp" >"$f"; echo "sudoers ajustado: $f"; fi
        unlink "$tmp"
    done

    # Caminho antigo continua válido para o que ficou gravado por programas.
    [[ -e $OLD_HOME || -L $OLD_HOME ]] || ln -s "$(basename "$NEW_HOME")" "$OLD_HOME"

    # Links simbólicos absolutos (ou relativos passando pela home antiga).
    local link target
    while IFS= read -r -d '' link; do
        target="$(readlink "$link")"
        ln -sfn "${target//$OLD_HOME/$NEW_HOME}" "$link"
        chown -h --reference="$NEW_HOME" "$link" 2>/dev/null || true
    done < <(find "$NEW_HOME" -xdev -type l -lname "*$OLD_HOME*" \
        -not -path '*/.cache/*' -not -path '*/.var/*' -print0)
    while IFS= read -r -d '' link; do # links de sistema que entram na home (keyd)
        target="$(readlink "$link")"
        ln -sfn "${target//${OLD_HOME#/}/${NEW_HOME#/}}" "$link"
    done < <(find /etc -xdev -type l -lname "*${OLD_HOME#/}*" -print0)

    # Arquivos de texto conhecidos com o caminho fixo.
    for f in .config/gtk-3.0/bookmarks .config/fish/config.fish .config/user-dirs.dirs \
        .config/xdg-terminals.list .local/share/kio/servicemenus/com.anthropic.Claude.SendTo.desktop \
        .local/share/kservices5/ServiceMenus/com.anthropic.Claude.SendTo.desktop; do
        [[ -f $NEW_HOME/$f && ! -L $NEW_HOME/$f ]] && sed -i "s|$OLD_HOME|$NEW_HOME|g" "$NEW_HOME/$f"
    done

    unlink "$pending"
    systemctl disable dotfiles-rename-user.service >/dev/null 2>&1 || true
    echo "=== concluído: entre como '$NEW'"
}

after() { # na sessão do novo usuário, sem sudo
    [[ $EUID -ne 0 ]] || die "rode sem sudo, já logado com o nome novo."
    local repo; repo="$(cd "$(dirname "$self")/.." && pwd)"
    echo "Usuário: $(id -un) · HOME=$HOME"
    [[ $HOME == "$(getent passwd "$(id -un)" | cut -d: -f6)" ]] || die "HOME não bate com o passwd; saia e entre de novo."
    "$repo/deploy.sh"                                  # links do Stow (relativos; só confere)
    command -v mise >/dev/null && mise reshim          # shims com o caminho novo
    if [[ ${XDG_CURRENT_DESKTOP:-} == *GNOME* ]]; then # papel de parede guarda o caminho no dconf
        "$repo/desktop/gnome/apply.sh" --apply >/dev/null
    fi
    "$repo/install.sh" verify | grep -E '^FAIL|Resumo' || true
    # A home antiga é o link, ao lado da nova, que aponta para ela.
    local l old_home=''
    for l in "$(dirname "$HOME")"/*; do
        [[ -L $l && $(readlink -f "$l") == "$HOME" ]] && old_home="$l"
    done
    [[ -n $old_home ]] || return 0
    echo "Arquivos de configuração que ainda citam $old_home (continuam funcionando pelo link):"
    grep -rIl --exclude-dir={.cache,.git,Cache,logs,projects} -e "$old_home/" \
        "$HOME/.config" "$HOME/.local/share" "$HOME/.claude.json" 2>/dev/null | head -30 || true
}

case "${1:-}" in
    --run) run ;;
    --cancel) cancel ;;
    --after) after ;;
    '' | -h | --help) sed -n '2,25p' "$self" ;;
    -*) die "opção desconhecida: $1" ;;
    *) schedule "$1" ;;
esac
