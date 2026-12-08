# mylinux

## Post-Install-Skript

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

## USB-Stick vorbereiten

### 1. Aktuelles Arch Linux herunterladen
* **Offizielle Seite:** [archlinux.org/download](https://archlinux.org/download/)
* Ganz nach unten zu **HTTP Direct Downloads** $\rightarrow$ **Germany** scrollen, einen deutschen Spiegelserver wählen (z. B. *RWTH Aachen* oder *Selfnet*) und die Datei `archlinux-2026.xx.xx-x86_64.iso` herunterladen (ca. 1,2 GB).

### 2. USB-Stick unter Linux erstellen (`dd`)
*(Alle vorhandenen Daten auf dem USB-Stick werden dabei gelöscht.)*

1. **USB-Stick einstecken und Gerätenamen prüfen:**
   ```bash
   lsblk
   ```
   Den Stick anhand seiner Speichergröße identifizieren (z. B. `sdb` oder `sdc` – **nicht** die interne SSD wie `nvme0n1` oder `sda` auswählen).
2. **Stick aushängen (falls automatisch eingebunden):**
   ```bash
   sudo umount /dev/sdX*
   ```
   *(Ersetze `sdX` durch den Buchstaben des Sticks, z. B. `sdb`.)*
3. **ISO auf den Stick schreiben:**
   ```bash
   sudo dd bs=4M if="$HOME/Schreibtisch/archlinux-.iso*" of=/dev/sdX conv=fsync oflag=direct status=progress
   ```
   *(Wichtig: Bei `of=/dev/sdX` das gesamte Laufwerk angeben, **ohne** Partitionsnummer wie `sdb1`. Sobald der Befehl durchgelaufen ist und der Prompt wieder erscheint, ist der Stick fertig.)*

### 3. Alternative Optionen
* **Ventoy (Empfehlung für Dual-Boot):** Den Stick einmalig mit [Ventoy](https://www.ventoy.net/) einrichten. Danach lassen sich die `archlinux.iso` **und** die `Windows.iso` einfach per Dateimanager auf den Stick kopieren und beim Booten über ein Menü auswählen.
* **Unter Windows:** Falls kein Linux-System verfügbar ist, das Image mit [Rufus](https://rufus.ie/) oder [balenaEtcher](https://etcher.balena.io/) auf den Stick schreiben.

### 4. Einstellungen vor dem Booten
* **Secure Boot deaktivieren:** Das offizielle Arch-ISO ist nicht für Secure Boot signiert – **Secure Boot** im UEFI/BIOS ausschalten.
* **Im UEFI-Modus starten:** Beim Einschalten des PCs das Boot-Menü öffnen (je nach Mainboard meist `F11`, `F12`, `F8` oder `Esc`) und den USB-Stick explizit mit dem Zusatz **UEFI** auswählen.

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

### 2. Partitionierung (ca. 700 GiB Arch + ~200 GiB frei für Windows)
Unter **Disk configuration** $\rightarrow$ **Partitioning** $\rightarrow$ **Manual Partitioning** die 1-TB-Festplatte auswählen und wie folgt aufteilen:

1. **EFI-Boot-Partition:**
   * **Größe:** `1GiB`
   * **Dateisystem:** `fat32`
   * **Mountpoint:** `/boot`
2. **Arch-Systempartition (alles in einer Partition, ohne separates `/home`):**
   * **Größe:** `700GiB`
   * **Dateisystem:** `ext4`
   * **Mountpoint:** `/`
3. **Windows-Platz:** Den restlichen Speicherplatz einfach **unzugeordnet (free space)** lassen.

### 3. Empfohlene Einstellungen im `archinstall`-Menü
* **Bootloader:** `Grub` *(ideal für späteres Dual-Boot mit Windows)*
* **Swap:** `True` *(aktiviert ZRAM)*
* **Hostname:** z. B. `PC-Main`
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
