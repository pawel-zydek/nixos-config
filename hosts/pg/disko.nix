{ ... }:
let
  # Wspólne opcje montowania. compress obowiązuje całą partycję btrfs (decyduje
  # pierwszy zamontowany podwolumin), dlatego wszędzie jest takie samo.
  options = [ "compress=zstd" "noatime" ];
in
{
  # Układ dysku stacji roboczej: ESP 1G + btrfs z podwoluminami, bez szyfrowania.
  # Używany przy instalacji (disko) i do generowania fileSystems.
  disko.devices.disk.main = {
    type = "disk";
    device = "/dev/disk/by-id/nvme-Samsung_SSD_980_PRO_1TB_S5GXNF0WB12095W";
    content = {
      type = "gpt";
      partitions = {
        ESP = {
          size = "1G";
          type = "EF00";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };
        nixos = {
          size = "100%";
          content = {
            type = "btrfs";
            extraArgs = [ "-f" "-L" "nixos" ];     # -f: nadpisz stary system plików
            subvolumes = {
              "@"     = { mountpoint = "/";     mountOptions = options; };
              "@nix"  = { mountpoint = "/nix";  mountOptions = options; };
              "@var"  = { mountpoint = "/var";  mountOptions = options; };
              "@home" = { mountpoint = "/home"; mountOptions = options; };

              # Snapshoty /home (snapper) - osobny podwolumin, więc nie trafiają same do siebie
              "@home-snapshots" = { mountpoint = "/home/.snapshots"; mountOptions = options; };

              # Obrazy maszyn wirtualnych roboczych (nie homelab)
              "@vm" = { mountpoint = "/var/lib/libvirt/images"; mountOptions = options; };

              # Dyski maszyn laboratoryjnych
              "@vm-lab" = { mountpoint = "/var/lib/libvirt/vm-lab"; mountOptions = options; };
            };
          };
        };
      };
    };
  };

  # Obrazy VM bez copy-on-write (chattr +C) - inaczej pliki qcow2 silnie się fragmentują.
  # Opcja montowania nodatacow nie zadziała, bo dotyczyłaby całej partycji, nie podwoluminu.
  # Atrybut dziedziczą tylko NOWE pliki w katalogu; takie pliki nie mają kompresji ani sum kontrolnych.
  systemd.tmpfiles.rules = [
    "h /var/lib/libvirt/images - - - - +C"
    "h /var/lib/libvirt/vm-lab - - - - +C"
  ];
}
