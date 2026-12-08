-------------------------------------------------------------------------------------------------
## mylinux

Post-Install-Skript für eine **Arch Linux (KDE Plasma)** Installation.

### Installation starten

Nach dem ersten Login im Terminal ausführen (als normaler Benutzer, nicht als `root`):

```bash
curl -fsSL https://raw.githubusercontent.com/cles93/mylinux/main/post-install.sh -o /tmp/post-install.sh && bash /tmp/post-install.sh && rm /tmp/post-install.sh
```

### Enthaltene Anpassungen

* **Paketquellen:** Aktiviert `multilib` in der `pacman.conf` und richtet `Flathub` ein
* **Pacman-Pakete:** `alacritty`, `fish`, `fastfetch`, `htop`, `nano`, `veracrypt`, `steam`, `discord`, `zram-generator`, `flatpak`
* **Flatpak:** `Brave Browser`
* **System & Configs:** Richtet `ZRAM` ein, setzt `fish` als Standard-Shell und übernimmt eigene Einstellungen für `Alacritty` und `KDE Plasma`

-------------------------------------------------------------------------------------------------
## Arch Linux Grundinstallation (`archinstall`)

### 1. Vorbereitung im Live-System
1. Vom Arch-Linux-USB-Stick booten.
2. Deutsches Tastaturlayout laden:
   ```bash
   loadkeys de-latin1
   ```
3. Internetverbindung prüfen (LAN funktioniert automatisch; für WLAN `iwctl` nutzen) und den Installer starten:
   ```bash
   archinstall
   ```

### 2. Partitionierung (ca. 730 GiB Arch + ~200 GiB frei für Windows)
Unter **Disk configuration** $\rightarrow$ **Partitioning** $\rightarrow$ **Manual Partitioning** die 1-TB-Festplatte auswählen und wie folgt aufteilen:

1. **EFI-Boot-Partition:**
   * **Größe:** `1GiB`
   * **Dateisystem:** `fat32`
   * **Mountpoint:** `/boot`
2. **Arch-Systempartition (alles in einer Partition, ohne separates `/home`):**
   * **Größe:** `730GiB`
   * **Dateisystem:** `ext4`
   * **Mountpoint:** `/`
3. **Windows-Platz:** Den restlichen Speicherplatz (**ca. 200 GiB**) einfach **unzugeordnet (free space)** lassen.

### 3. Empfohlene Einstellungen im `archinstall`-Menü
* **Bootloader:** `Grub` *(ideal für späteres Dual-Boot mit Windows)*
* **Swap:** `True` *(aktiviert ZRAM)*
* **Hostname:** z. B. `C-Main`
* **User account:** Eigenen Benutzer anlegen und **Superuser (`sudo`)** aktivieren
* **Profile:**
  * **Type:** `Desktop` $\rightarrow$ `KDE Plasma`
  * **Graphics driver:** `Nvidia (open kernel module for newer GPUs, Turing+)` *(für RTX 4060)*
* **Audio:** `pipewire`
* **Network configuration:** `Use NetworkManager` *(wichtig für die WLAN-/LAN-Verwaltung in KDE)*
* **Timezone:** `Europe/Berlin`

Anschließend **Install** wählen, nach Abschluss den USB-Stick abziehen, neu starten und das Post-Install-Skript von oben ausführen.

### 4. Später Windows nachträglich installieren
1. Vom Windows-Installations-Stick booten und bei der Laufwerksauswahl den **unzugeordneten Speicherplatz (~200 GB)** anklicken (Windows legt dort seine eigenen Partitionen an und nutzt die bestehende 1-GiB-EFI-Partition mit).
2. Falls der PC danach direkt in Windows statt ins GRUB-Menü startet: Im UEFI/BIOS die Boot-Reihenfolge wieder auf **GRUB / Arch Linux** stellen.
3. Unter Arch einmalig `os-prober` installieren und GRUB aktualisieren, damit Windows im Bootmenü erscheint:
   ```bash
   sudo pacman -S --needed os-prober
   sudo sed -i 's/^#GRUB_DISABLE_OS_PROBER=false/GRUB_DISABLE_OS_PROBER=false/' /etc/default/grub
   sudo grub-mkconfig -o /boot/grub/grub.cfg
   ```
