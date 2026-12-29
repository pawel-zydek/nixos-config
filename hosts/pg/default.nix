{ ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./network.nix
    ./disko.nix                # układ dysku (disko)
    ../../modules/nixos
  ];

  # --- Tożsamość stacji roboczej ---
  networking.hostName = "nixos-pg";

  # --- Wybór opcji do załączenia ---
  my.btrfs.enable = true;
  my.ntfs.enable = true;
  my.desktop.gnome.enable = true;
  my.audio.enable = true;

  my.hardware.firmware.enable = true;
  my.hardware.intelGraphics.enable = true;
  my.hardware.fingerprint.enable = true;
  my.hardware.bluetooth.enable = true;

  my.services.printing.enable = true;

  my.virtualisation.libvirt.enable = true;
  my.virtualisation.gns3.enable = true;

  my.programs.wireshark.enable = true;
  my.programs.networkTools.enable = true;
  my.programs.optical.enable = true;
  my.programs.gaming.enable = true;

  # Wersja systemu, na której pierwotnie zainstalowano NixOS - nie zmieniać
  system.stateVersion = "26.11";
}
