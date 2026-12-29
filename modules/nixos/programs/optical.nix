# Programy potrzebne jeśli używam napędu CD
# Wypalanie CD / Rippowanie CD
{ config, lib, pkgs, ... }:
let
  cfg = config.my.programs.optical;
in
{
  options.my.programs.optical.enable = lib.mkEnableOption "napęd optyczny: Sound Juicer (rippowanie CD), Brasero (wypalanie)";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      sound-juicer           # rippowanie CD do FLAC/MP3/Ogg
      brasero                # wypalanie płyt
      cdparanoia             # odczyt płyt audio
    ];

    users.users.${config.my.user}.extraGroups = [ "cdrom" ];
  };
}
