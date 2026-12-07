#!/usr/bin/env bash
# Leva o tema para a tela de login do GDM: cursor Future, realce verde e o
# papel de parede com blur no fundo (a logo da distro não é tocada).
#
# O GDM roda com um usuário próprio, que não lê a home de ninguém: por isso o
# cursor instalado em ~/.local/share/icons não aparece no login. Este script:
#   1. copia o tema para /usr/share/icons/Future-cursors (pasta sem dono de
#      pacote; é o mesmo que o install.sh do projeto faz quando roda como root);
#   2. cria /etc/dconf/profile/gdm, que é o perfil empacotado em
#      /usr/share/dconf/profile/gdm com uma camada a mais (system-db:gdm);
#   3. copia o papel de parede para /usr/share/backgrounds e a extensão
#      extensions/login-blur@dotfiles (o blur) para /usr/share/gnome-shell/extensions;
#   4. grava cursor, realce, papel de parede e a extensão habilitada em
#      /etc/dconf/db/gdm.d/ e roda `dconf update`.
# Os arquivos da distro (/usr/share/gdm, /etc/dconf/db/local.d) não são editados.
#
# Uso:
#   sudo ./desktop/gnome/login-cursor.sh          # aplica (vale no próximo login/boot)
#   sudo ./desktop/gnome/login-cursor.sh --undo   # volta o login ao padrão
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

theme=Future-cursors
dest=/usr/share/icons/$theme
profile=/etc/dconf/profile/gdm
packaged=/usr/share/dconf/profile/gdm
db_dir=/etc/dconf/db/gdm.d
key_file=$db_dir/10-dotfiles-cursor
marker='# dotfiles: desktop/gnome/login-cursor.sh'
uuid=login-blur@dotfiles
ext=/usr/share/gnome-shell/extensions/$uuid
wall=/usr/share/backgrounds/dotfiles.jpg

die() { echo "ERRO: $*" >&2; exit 1; }
[[ $EUID -eq 0 ]] || die "rode com sudo."
command -v dconf >/dev/null || die "comando 'dconf' não encontrado."

if [[ ${1:-} == --undo ]]; then
    [[ -f $key_file ]] && unlink "$key_file"
    # Só remove o perfil se foi este script que o criou.
    if [[ -f $profile ]] && grep -qxF "$marker" "$profile"; then unlink "$profile"; fi
    [[ -f /etc/dconf/db/gdm ]] && unlink /etc/dconf/db/gdm
    dconf update
    rm -rf "$ext"
    rm -f "$wall"
    echo "Tela de login de volta ao padrão. O tema do cursor continua em $dest (inofensivo)."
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

echo "== Papel de parede ($wall) e extensão do blur ($ext)"
install -Dm644 "$here/../../common/wallpaper.jpg" "$wall"
install -d -m 755 "$ext"
install -m 644 "$here/extensions/$uuid/metadata.json" "$here/extensions/$uuid/extension.js" "$ext/"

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

echo "== Chaves do login ($key_file)"
install -d -m 755 "$db_dir"
cat >"$key_file" <<EOF
$marker
[org/gnome/desktop/interface]
cursor-theme='$theme'
accent-color='green'

[org/gnome/desktop/background]
picture-uri='file://$wall'
picture-uri-dark='file://$wall'

[org/gnome/shell]
enabled-extensions=['$uuid']
EOF
chmod 644 "$key_file"
dconf update

echo "Pronto: cursor, realce e fundo com blur valem na tela de login a partir do próximo boot (ou ao sair da sessão)."
echo "Para desfazer: sudo $0 --undo"
