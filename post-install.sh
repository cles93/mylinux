#!/usr/bin/env bash
set -e

if [ "$EUID" -eq 0 ]; then
    echo "Bitte führe dieses Skript als normaler Benutzer aus (nicht mit sudo/root)."
    exit 1
fi

# Sudo-Passwort einmalig abfragen und Sitzung im Hintergrund aktiv halten
sudo -v
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &

echo "=== 1. multilib-Repository in /etc/pacman.conf aktivieren ==="
if grep -q "^#\[multilib\]" /etc/pacman.conf; then
    sudo sed -i '/^#\[multilib\]/,+1 s/^#//' /etc/pacman.conf
    echo "multilib wurde aktiviert."
else
    echo "multilib ist bereits aktiv."
fi

echo "=== 2. System aktualisieren & offizielle Programme installieren ==="
sudo pacman -Syu --needed --noconfirm \
    alacritty \
    fish \
    fastfetch \
    htop \
    nano \
    veracrypt \
    steam \
    discord \
    zram-generator \
    flatpak \
    pacman-contrib \
    lib32-nvidia-utils \
    libva-nvidia-driver \
    gamemode \
    lib32-gamemode

echo "=== 3. Flathub einrichten & Brave Browser installieren ==="
sudo flatpak remote-add --system --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
sudo flatpak install --system -y flathub com.brave.Browser

echo "=== 4. ZRAM konfigurieren (falls noch nicht vorhanden) ==="
if [ ! -f /etc/systemd/zram-generator.conf ]; then
    sudo tee /etc/systemd/zram-generator.conf > /dev/null << 'EOF'
[zram0]
zram-size = ram / 2
compression-algorithm = zstd
EOF
    sudo systemctl daemon-reload
    sudo systemctl start systemd-zram-setup@zram0.service
    echo "ZRAM wurde eingerichtet und gestartet."
else
    echo "ZRAM-Konfiguration existiert bereits."
fi

echo "=== 5. Systemdienste (SSD TRIM & Pacman-Cache) aktivieren ==="
sudo systemctl enable --now fstrim.timer
sudo systemctl enable --now paccache.timer

echo "=== 6. fish als Standard-Shell setzen ==="
if [ "$SHELL" != "/usr/bin/fish" ]; then
    sudo chsh -s /usr/bin/fish "$USER"
    echo "Standard-Shell auf fish geändert (wird beim nächsten Login aktiv)."
fi

echo "=== 7. Alacritty-Konfiguration herunterladen ==="
mkdir -p "$HOME/.config/alacritty"
curl -fsSL https://raw.githubusercontent.com/cles93/mylinux/main/alacritty.toml -o "$HOME/.config/alacritty/alacritty.toml"
echo "Alacritty-Konfiguration wurde eingerichtet."

echo "=== 8. KDE Plasma Einstellungen übernehmen ==="
KDE_FILES=("kdeglobals" "kwinrc" "kglobalshortcutsrc" "konsolerc" "plasmashellrc")

for file in "${KDE_FILES[@]}"; do
    curl -fsSL "https://raw.githubusercontent.com/cles93/mylinux/main/kde/$file" -o "$HOME/.config/$file"
done
echo "KDE-Einstellungen wurden eingespielt."

echo "=== Fertig! (Hinweis: PyCharm bei Bedarf noch manuell installieren) ==="
read -rp "Wollen Sie jetzt neustarten? [j/N] " antwort
if [[ "$antwort" =~ ^[jJyY]$ ]]; then
    echo "System wird neu gestartet..."
    sudo reboot
else
    echo "Neustart übersprungen. Bitte später manuell neustarten, damit KDE, Flatpak & fish alles übernehmen."
fi
