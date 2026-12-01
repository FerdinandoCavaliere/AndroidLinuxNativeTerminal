#!/bin/bash
# Ripristino dell'ambiente nella VM Debian dell'app Terminale (Guida 6).
# Uso, da un terminale normale dell'app Terminale o da xterm:
#   bash /mnt/shared/Download/kit/ripristina.sh
# Si puo rilanciare senza danni: i passi gia fatti vengono saltati.

KIT="$(cd "$(dirname "$0")" && pwd)"
CERCA="$HOME/Downloads /mnt/shared/Download"

if [ "$(id -u)" -eq 0 ]; then
    echo "Non lanciarlo come root: usa l'utente normale (droid)."
    exit 1
fi

passo() { echo; echo "=== $1 ==="; }

# Primo file che corrisponde a un modello, nelle cartelle di download
trova() {
    for d in $CERCA; do
        for f in "$d"/$1; do
            [ -f "$f" ] && { echo "$f"; return 0; }
        done
    done
    return 1
}

# Aggiunge una riga in fondo a un file, solo se non c'e gia
aggiungi_riga() {
    grep -qxF -- "$2" "$1" 2>/dev/null && return 0
    [ -n "$(tail -c1 "$1" 2>/dev/null)" ] && echo >> "$1"
    echo "$2" >> "$1"
}

passo "1/7 Pacchetti (apt)"
sudo apt update
sudo apt install -y --no-install-recommends xfce4 xfce4-terminal dbus-x11 xwayland x11-xserver-utils wayland-utils
sudo apt install -y xterm mousepad wget gpg unzip gvfs firefox-esr thunar-archive-plugin xarchiver \
    gnome-keyring libsecret-1-0 libxkbcommon-tools x11-utils wmctrl libicu-dev \
    xfonts-base papirus-icon-theme arc-theme greybird-gtk-theme fonts-inter xfce4-whiskermenu-plugin bibata-cursor-theme

# Fuso orario (la VM parte in UTC)
sudo timedatectl set-timezone Europe/Rome

passo "2/7 File di configurazione"
mkdir -p ~/.config/autostart ~/.config/xkb/symbols ~/.config/xarchiver ~/.config/xfce4 ~/.local/share/applications ~/opt

cp "$KIT/start-xfce.sh" ~/start-xfce.sh && chmod +x ~/start-xfce.sh
cp "$KIT/xkb/symbols/itfix" ~/.config/xkb/symbols/itfix
cp "$KIT/keyring.desktop" ~/.config/autostart/keyring.desktop
cp "$KIT/xarchiverrc" ~/.config/xarchiver/xarchiverrc
cp "$KIT/rider.desktop" "$KIT/datagrip.desktop" ~/.local/share/applications/
chmod +x ~/.local/share/applications/rider.desktop ~/.local/share/applications/datagrip.desktop
cp -r "$KIT/xfce4/." ~/.config/xfce4/

# Sfondo: la configurazione di XFCE punta a ~/Pictures/<nome file>
mkdir -p ~/Pictures
[ -d "$KIT/sfondi" ] && cp -n "$KIT/sfondi/"* ~/Pictures/

if ! grep -q 'DOTNET_ROOT' ~/.bashrc; then
    cat >> ~/.bashrc <<'EOF'

export DOTNET_ROOT=$HOME/.dotnet
export PATH=$PATH:$HOME/.dotnet
EOF
fi
if ! grep -q 'GDK_BACKEND=x11' ~/.bashrc; then
    cat >> ~/.bashrc <<'EOF'

if [ "$XDG_SESSION_TYPE" = x11 ]; then
    export DISPLAY=:5 GDK_BACKEND=x11
fi
EOF
fi

# Weston: si cambia solo il layout, il resto del file della VM resta com'e
W=~/.config/weston.ini
[ -f "$W" ] && cp -n "$W" "$W.orig"
if grep -q '^keymap_layout=' "$W" 2>/dev/null; then
    sed -i 's/^keymap_layout=.*/keymap_layout=itfix/' "$W"
    grep -q '^keymap_options=' "$W" || sed -i '/^keymap_layout=/a keymap_options=lv3:ralt_switch' "$W"
else
    printf '\n[keyboard]\nkeymap_layout=itfix\nkeymap_options=lv3:ralt_switch\n' >> "$W"
fi

passo "3/7 .NET SDK"
if [ -x ~/.dotnet/dotnet ]; then
    echo "Gia installato, salto."
else
    cd ~ && wget -O dotnet-install.sh https://dot.net/v1/dotnet-install.sh && chmod +x dotnet-install.sh && ./dotnet-install.sh
fi

passo "4/7 Visual Studio Code"
if command -v code >/dev/null 2>&1; then
    echo "Gia installato, salto."
else
    wget -O /var/tmp/code.deb "https://update.code.visualstudio.com/latest/linux-deb-arm64/stable" \
        && sudo apt install -y /var/tmp/code.deb
    rm -f /var/tmp/code.deb
fi
# Chiave del repository Microsoft (senza, apt update da Missing key EB3E94ADBE1229CF)
if [ -f /etc/apt/sources.list.d/vscode.sources ]; then
    wget -O /var/tmp/microsoft.asc https://packages.microsoft.com/keys/microsoft.asc \
        && sudo gpg --dearmor --yes -o /usr/share/keyrings/microsoft.gpg /var/tmp/microsoft.asc \
        && sudo apt update
    rm -f /var/tmp/microsoft.asc
fi

# Estrae un archivio JetBrains gia scaricato e aggiunge XToolkit alle opzioni
jetbrains() {
    nome="$1"; modello="$2"; cartella="$3"; vmopt="$4"
    if [ -d ~/opt/"$cartella" ]; then
        echo "$nome: ~/opt/$cartella esiste gia, salto."
    else
        f="$(trova "$modello")" || { echo "$nome: archivio $modello non trovato in $CERCA. Scaricalo dal sito JetBrains (versione Linux aarch64) e rilancia lo script."; return; }
        echo "$nome: uso $f"
        gzip -t "$f" || { echo "$nome: archivio corrotto, riscaricalo."; return; }
        top="$(tar -tzf "$f" | head -1 | cut -d/ -f1)"
        tar -xzf "$f" -C ~/opt && mv ~/opt/"$top" ~/opt/"$cartella"
    fi
    if [ -f ~/opt/"$cartella"/bin/"$vmopt" ]; then
        aggiungi_riga ~/opt/"$cartella"/bin/"$vmopt" "-Dawt.toolkit.name=XToolkit"
    fi
}

passo "5/7 Rider"
jetbrains Rider "JetBrains.Rider-*-aarch64.tar.gz" rider rider64.vmoptions

passo "6/7 DataGrip"
jetbrains DataGrip "datagrip-*-aarch64.tar.gz" datagrip datagrip64.vmoptions

passo "7/7 Font Cascadia Code"
if fc-list : family | grep -qi 'cascadia code'; then
    echo "Gia installato, salto."
else
    z="$(trova 'CascadiaCode-*.zip')" || z=""
    if [ -z "$z" ]; then
        echo "Zip del font non trovato in $CERCA. Scaricalo da github.com/microsoft/cascadia-code/releases e rilancia lo script."
    else
        rm -rf /var/tmp/cascadia && mkdir -p /var/tmp/cascadia ~/.local/share/fonts
        unzip -q -o "$z" -d /var/tmp/cascadia
        find /var/tmp/cascadia -path '*/ttf/static/*.ttf' -exec cp {} ~/.local/share/fonts/ \;
        rm -rf /var/tmp/cascadia
        fc-cache -f
        echo "Font installati: $(ls ~/.local/share/fonts | wc -l) file."
    fi
fi

passo "Extra: Google Chrome (opzionale)"
if command -v google-chrome >/dev/null 2>&1; then
    echo "Gia installato, salto."
else
    d="$(trova 'google-chrome-stable_current_arm64.deb')" || d=""
    if [ -z "$d" ]; then
        echo "Pacchetto di Chrome non trovato in $CERCA. Scaricalo (google-chrome-stable_current_arm64.deb) e rilancia lo script."
    else
        sudo apt install -y "$d"
    fi
fi

passo "Extra: ONLYOFFICE Desktop Editors (opzionale, dal repository ufficiale)"
if dpkg -s onlyoffice-desktopeditors >/dev/null 2>&1 && [ -f /etc/apt/sources.list.d/onlyoffice.list ]; then
    echo "Gia installato con il repository, salto."
else
    if [ ! -f /usr/share/keyrings/onlyoffice.gpg ]; then
        mkdir -p -m 700 ~/.gnupg
        rm -f /var/tmp/onlyoffice.gpg
        gpg --no-default-keyring --keyring gnupg-ring:/var/tmp/onlyoffice.gpg \
            --keyserver hkp://keyserver.ubuntu.com:80 --recv-keys CB2DE8E5 \
            && chmod 644 /var/tmp/onlyoffice.gpg \
            && sudo chown root:root /var/tmp/onlyoffice.gpg \
            && sudo mv /var/tmp/onlyoffice.gpg /usr/share/keyrings/onlyoffice.gpg
    fi
    if [ -f /usr/share/keyrings/onlyoffice.gpg ]; then
        echo 'deb [signed-by=/usr/share/keyrings/onlyoffice.gpg] https://download.onlyoffice.com/repo/debian squeeze main' \
            | sudo tee /etc/apt/sources.list.d/onlyoffice.list >/dev/null
        sudo apt update && sudo apt install -y onlyoffice-desktopeditors
    else
        echo "ONLYOFFICE: chiave del repository non scaricata (rete o keyserver). Salto: vedi Guida 5, sezione 5."
    fi
fi

echo
echo "=== Fine ==="
echo "Ora: chiudi e riapri l'app Terminale (Weston legge weston.ini solo all'avvio),"
echo "poi avvia XFCE come al solito (xterm, schermo intero, ~/start-xfce.sh)."
echo "Alla prima apertura il portachiavi chiede una password: lasciala vuota (Invio)."
