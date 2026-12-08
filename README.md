# mylinux

Persönliches Post-Install-Skript für eine **Arch Linux (KDE Plasma)** Installation.

## Installation starten

Nach dem ersten Login im Terminal ausführen (als normaler Benutzer, nicht als `root`):

```bash
curl -fsSL https://raw.githubusercontent.com/cles93/mylinux/main/post-install.sh -o /tmp/post-install.sh && bash /tmp/post-install.sh && rm /tmp/post-install.sh
```

## Enthaltene Anpassungen

* **Paketquellen:** Aktiviert `multilib` in der `pacman.conf` und richtet `Flathub` ein
* **Pacman-Pakete:** `alacritty`, `fish`, `fastfetch`, `htop`, `nano`, `veracrypt`, `steam`, `discord`, `zram-generator`, `flatpak`
* **Flatpak:** `Brave Browser`
* **System & Configs:** Richtet `ZRAM` ein, setzt `fish` als Standard-Shell und übernimmt eigene Einstellungen für `Alacritty` und `KDE Plasma`
