#!/usr/bin/env bash
# Leva o cursor Future para a tela de login do GDM.
#
# O GDM roda com um usuário próprio, que não lê a home de ninguém: por isso o
# cursor instalado em ~/.local/share/icons não aparece no login. Este script:
#   1. copia o tema para /usr/share/icons/Future-cursors (pasta sem dono de
#      pacote; é o mesmo que o install.sh do projeto faz quando roda como root);
#   2. cria /etc/dconf/profile/gdm, que é o perfil empacotado em
#      /usr/share/dconf/profile/gdm com uma camada a mais (system-db:gdm);
#   3. grava só a chave do cursor em /etc/dconf/db/gdm.d/ e roda `dconf update`.
# Os arquivos da distro (/usr/share/gdm, /etc/dconf/db/local.d) não são editados.
#
# Uso:
#   sudo ./desktop/gnome/login-cursor.sh          # aplica (vale no próximo login/boot)
#   sudo ./desktop/gnome/login-cursor.sh --undo   # volta o login ao cursor padrão
set -euo pipefail

theme=Future-cursors
dest=/usr/share/icons/$theme
profile=/etc/dconf/profile/gdm
packaged=/usr/share/dconf/profile/gdm
db_dir=/etc/dconf/db/gdm.d
key_file=$db_dir/10-dotfiles-cursor
marker='# dotfiles: desktop/gnome/login-cursor.sh'

die() { echo "ERRO: $*" >&2; exit 1; }
[[ $EUID -eq 0 ]] || die "rode com sudo."
command -v dconf >/dev/null || die "comando 'dconf' não encontrado."

if [[ ${1:-} == --undo ]]; then
    [[ -f $key_file ]] && unlink "$key_file"
    # Só remove o perfil se foi este script que o criou.
    if [[ -f $profile ]] && grep -qxF "$marker" "$profile"; then unlink "$profile"; fi
    [[ -f /etc/dconf/db/gdm ]] && unlink /etc/dconf/db/gdm
    dconf update
    echo "Tela de login de volta ao cursor padrão. O tema continua em $dest (inofensivo)."
    exit 0
fi
[[ $# -eq 0 ]] || die "uso: sudo $0 [--undo]"

user="${SUDO_USER:-}"
[[ -n $user && $user != root ]] || die "rode com sudo a partir do seu usuário."
src="$(getent passwd "$user" | cut -d: -f6)/.local/share/icons/$theme"
[[ -f $src/index.theme && -d $src/cursors ]] \
    || die "$src não existe; rode ./desktop/gnome/cursor.sh antes (sem sudo)."
[[ -f $packaged ]] || die "$packaged não existe: este GDM não usa o perfil dconf 'gdm'; nada foi alterado."

echo "== Tema em $dest"
install -d -m 755 "$dest"
cp -a --no-preserve=ownership "$src/index.theme" "$src/cursors" "$dest/"
chown -R root:root "$dest"
chmod -R a+rX "$dest"

echo "== Perfil dconf do GDM ($profile)"
if [[ -f $profile ]] && ! grep -qxF "$marker" "$profile"; then
    die "$profile já existe e não foi criado por este script; revise à mão (precisa ter a linha system-db:gdm)."
fi
{
    echo "$marker"
    # As camadas do perfil empacotado, com a nossa logo depois da do usuário.
    awk '{ print } /^user-db:/ { print "system-db:gdm" }' "$packaged"
} >"$profile"
grep -qx 'system-db:gdm' "$profile" || die "não consegui montar o perfil; confira $packaged."
chmod 644 "$profile"

echo "== Chave do cursor ($key_file)"
install -d -m 755 "$db_dir"
cat >"$key_file" <<EOF
$marker
[org/gnome/desktop/interface]
cursor-theme='$theme'
EOF
chmod 644 "$key_file"
dconf update

echo "Pronto: a tela de login usa o $theme a partir do próximo boot (ou ao sair da sessão)."
echo "Para desfazer: sudo $0 --undo"
