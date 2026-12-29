# Konfiguracja systemu NixOS

Konfiguracja stacji roboczej (host `nixos-pg`): 
NixOS + GNOME na btrfs,
Home Manager jako moduł NixOS.

## Struktura repozytorium

```
flake.nix                       # Wejścia (nixpkgs, disko, home-manager)
flake.lock                      # Przypięte wersje wejść
hosts/
  pg/
    default.nix                 # Tożsamość hosta + lista włączonych funkcji (my.*.enable)
    hardware-configuration.nix  # Konfiguracja sprzętu
    network.nix                 # Wi-Fi, mostki br100/br200, karty w stacji dokującej
    disko.nix                   # Układ dysku: ESP + btrfs z podwoluminami
modules/
  nixos/                        # Moduły systemowe; default.nix importuje wszystkie
    core/                       # Nix, boot, locale, użytkownik, sieć, pakiety, Home Manager
    storage/                    # Systemy plików: btrfs, ntfs
    desktop/                    # GNOME, Audio
    hardware/                   # Firmware, Intel-graphics, Fingerprint, Bluetooth
    services/                   # Printing (druk, skaner, mDNS)
    virtualisation/             # Obsługa wirtualizacji: libvirt, gns3
    programs/                   # Dodatkowe programy: wireshark, network-tools, optical, gaming
  home/                         # Moduły Home Managera: git, vim, bash, firefox, gnome, ...
users/
  pawel.nix                     # Które moduły z modules/home/ dostaje użytkownik
assets/
  wallpapers/                   # Tapety (pulpit i ekran blokady)
```

Moduły spoza `core/` nic nie robią, dopóki host ich nie włączy w `hosts/pg/default.nix`:

```nix
my.virtualisation.gns3.enable = true;
```
Aby stworzyć nowy moduł:
należy utworzyć plik w odpowiednim katalogu `modules/nixos/`, dopisać go do
`modules/nixos/default.nix` i włączyć w hoście. 

Formatowanie całego repo: `nix fmt`.

## Aplikacje

| Zastosowanie | Program | Gdzie w repo |
|---|---|---|
| Monitory systemu | htop, btop, fastfetch | `core/packages.nix` |
| Sieć w konsoli | wavemon, bmon, tcpdump | `programs/network-tools.nix` |
| Sniffer z GUI | Wireshark | `programs/wireshark.nix` |
| Pliki, tekst w konsoli | mc, vim | `core/packages.nix`, `home/vim.nix` |
| Internet i poczta | Firefox, Thunderbird | `home/firefox.nix`, `home/thunderbird.nix` |
| Biuro, notatki, nauka | LibreOffice, Obsidian, Anki, Dialect, draw.io | `home/packages.nix` |
| Multimedia | VLC, Gapless, Spotify, Podcasty, Ear Tag, Kdenlive | `home/packages.nix` |
| RSS | Newsflash | `home/packages.nix` |
| Zdalny pulpit (VNC/RDP) | Remmina | `home/packages.nix` |
| Hasła i klucze | Bitwarden, KeePassXC, Seahorse | `core/packages.nix`, `home/packages.nix`, `desktop/gnome.nix` |
| ISO na USB | Impresja (Impression) | `home/packages.nix` |
| Płyty CD | Sound Juicer (zgrywanie), Brasero (wypalanie) | `programs/optical.nix` |
| Gry | Steam | `programs/gaming.nix` |
| Wirtualizacja | virt-manager, GNS3 | `virtualisation/` |

Aplikacje samego GNOME (Nautilus, Ptyxis, Papers, Loupe itd.) są w `desktop/gnome.nix`,
a rozszerzenia i ustawienia pulpitu w `modules/home/gnome.nix`.

### GNS3 - terminal

GNS3 na NixOS domyślnie woła `xterm`, którego tu nie ma. W *Edit → Preferences → General →
Console applications* należy ustawić własne polecenie:

```
ptyxis --tab --title="{name}" -- telnet {host} {port}
```

## Układ dysku na stacji roboczej

| Partycja / podwolumin | Punkt montowania | Uwagi |
|---|---|---|
| ESP (1 GB, FAT32) | `/boot` | systemd-boot |
| btrfs `nixos` (reszta dysku) | — | bez szyfrowania, kompresja zstd |
| `@` | `/` | |
| `@nix` | `/nix` | |
| `@var` | `/var` | |
| `@home` | `/home` | snapshoty snapper (24 h / 7 dni / 3 mies.) |
| `@home-snapshots` | `/home/.snapshots` | tu trafiają snapshoty `/home` |
| `@vm` | `/var/lib/libvirt/images` | obrazy VM (Windows 11), bez copy-on-write |
| `@vm-lab` | `/var/lib/libvirt/vm-lab` | dyski maszyn laboratoryjnych, bez copy-on-write |

Brak partycji swap — używany jest zram (hibernacja nie jest dostępna).

Przydatne polecenia:

```bash
sudo btrfs filesystem usage /      # zajętość dysku (zamiast zpool list)
sudo btrfs device stats /          # błędy dysku
sudo btrfs scrub status /          # wynik ostatniego scruba (zamiast zpool status)
snapper -c home list               # lista snapshotów /home
```

Pojedynczy plik ze snapshotu kopiuje się zwyczajnie:
`cp /home/.snapshots/<NUMER>/snapshot/pawel/plik ~/`.

---

# Sposób instalacji

## 0. Przygotowanie

1. Do instalacji wystarczy **minimalny** obraz NixOS 64-bit Intel/AMD.
2. Obraz zapisać na pendrive w trybie DD.
3. Ustawienia UEFI/BIOS laptopa:
   - **Secure Boot – wyłączony** (systemd-boot nie jest podpisany),
   - **Intel VT-x i VT-d (lub AMD-V / IOMMU) – włączone** (potrzebne do KVM),
   - **Intel VMD / RST – wyłączony**, tryb dysku **AHCI** (inaczej instalator może nie widzieć dysku NVMe),
   - uruchamianie z USB w trybie UEFI.

## 1. Start instalatora

Po uruchomieniu instalatora:

```bash
sudo -i                 # dalej wszystko jako root
loadkeys pl2            # polska klawiatura w konsoli
export NIX_CONFIG="experimental-features = nix-command flakes"
```
`NIX_CONFIG` włącza flakes na czas tej sesji – bez tego polecenia `nix` nie zadziałają z repozytorium.

Jest możliwość pracy przez SSH. Należy nadać hasło użytkownikowi 'nixos'
```bash
passwd nixos            # tymczasowe hasło dla użytkownika instalatora
```
Potem sprawdzić adres IP i połączyć się przez SSH.

## 2. Połączenie z siecią

DHCP po przewodzie działa z automatu. 
W przypadku **WiFi**:
Minimalny instalator ma NetworkManagera, więc działa `nmcli`.
```bash
nmcli radio wifi on                       # na wszelki wypadek
nmcli device wifi list                    # lista dostępnych sieci
nmcli device wifi connect "NAZWA_SIECI" --ask    # zapyta o hasło
ping -c 3 nixos.org                       # test połączenia
```

## 3. Pobranie repozytorium

```bash
git clone https://github.com/pawel-zydek/nixos-config /tmp/nixos-config
cd /tmp/nixos-config
```

## 4. Uzupełnienie danych sprzętowych

### 4a. Dysk

Odnalezienie dysku laptopa:
```bash
ls -l /dev/disk/by-id/ | grep -v part
```
Najlepiej w postaci `nvme-<MODEL>_<NUMER_SERYJNY>` (nie `nvme-eui...`).
Należy go wpisać do `hosts/pg/disko.nix`:

```bash
vim hosts/pg/disko.nix
# device = "/dev/disk/by-id/nvme-Samsung_SSD_980_1TB_XXXXXXXX";
```

### 4b. Nazwy kart sieciowych

```bash
ip -br link # Pokazuje MAC każdej karty sieciowej
```
Należy sprawdzić `hosts/pg/network.nix` i uzupełnić/podmienić nazwy kart sieciowych.

### 4c. Plik hardware-configuration.nix

Generowanie pliku z konfiguracją sprzętową.
`--no-filesystems`, bo systemy plików opisuje disko.

```bash
nixos-generate-config --no-filesystems --show-hardware-config > hosts/pg/hardware-configuration.nix
```

### 4d. Dodanie zmian do gita

Flake widzi **tylko pliki śledzone przez gita** – bez tego kroku zmiany zostaną pominięte.

```bash
git add -A
git status
```

## 5. Partycjonowanie i formatowanie (disko)

> **Uwaga:** krok kasuje **cały** dysk wskazany w `hosts/pg/disko.nix` (`disk.main.device`),
> razem z obecnym systemem, `/home` i obrazami VM. Wcześniej należy zrobić kopię na inny dysk.

```bash
nix run github:nix-community/disko/latest -- --mode destroy,format,mount --flake .#nixos-pg
```

disko poprosi o potwierdzenie usunięcia danych.

Sprawdzenie:

```bash
btrfs subvolume list /mnt
findmnt -R /mnt
```

Powinny być zamontowane `/mnt`, `/mnt/boot`, `/mnt/nix`, `/mnt/var`, `/mnt/var/lib/libvirt/images`,
`/mnt/var/lib/libvirt/vm-lab`, `/mnt/home`, `/mnt/home/.snapshots`.

## 6. Instalacja

```bash
nixos-install --flake .#nixos-pg --no-root-passwd
```

`--no-root-passwd` – root bez hasła logowania, administracja przez `sudo` (grupa `wheel`).

## 7. Czynności po instalacji (jeszcze w instalatorze)

```bash
# hasło użytkownika pawel
nixos-enter --root /mnt -c 'passwd pawel'

# przeniesienie zapisanej sieci Wi-Fi do nowego systemu
mkdir -p /mnt/etc/NetworkManager/system-connections
cp /etc/NetworkManager/system-connections/*.nmconnection /mnt/etc/NetworkManager/system-connections/
chmod 600 /mnt/etc/NetworkManager/system-connections/*

# kopia repozytorium (z hardware-configuration.nix) do katalogu domowego
cp -r /tmp/nixos-config /mnt/home/pawel/
chown -R 1000:100 /mnt/home/pawel      # 1000 = pawel, 100 = grupa users
```

## 8. Odmontowanie i restart

```bash
umount -Rl /mnt
reboot
```

## 9. Pierwsze uruchomienie

Zapisanie zmian w repozytorium na githubie
```bash
cd ~/nixos-config
git status
git add -A
git commit -m "Laptop: hardware-configuration i dysk"
git push
```

Odcisk palca: *Ustawienia → System → Użytkownicy* (działa na ekranie blokady i w `sudo`,
logowanie po starcie jest hasłem).

Przywracane obrazy VM należy **skopiować** (nie przenosić) po pierwszym uruchomieniu systemu,
wtedy przejmą z katalogu wyłączone copy-on-write:

```bash
sudo cp --reflink=never --sparse=always /ścieżka/do/kopii/win11.qcow2 /var/lib/libvirt/images/
sudo lsattr /var/lib/libvirt/images      # przy pliku powinno być widać literę C
```

---
