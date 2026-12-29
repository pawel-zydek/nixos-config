# Gry: Steam.
# Instalowane w systemie (nie HomeManager), ponieważ obsługa wymaga dodatkowych
# ustawień systemowych (grafika 32-bit, firewall, gamemode), a nie samego klienta.
{ config, lib, pkgs, ... }:
let
  cfg = config.my.programs.gaming;
in
{
  options.my.programs.gaming.enable = lib.mkEnableOption "Gry: Steam";

  config = lib.mkIf cfg.enable {
    programs.steam = {
      enable = true;
      remotePlay.openFirewall = true;
      localNetworkGameTransfers.openFirewall = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];
    };
    programs.gamemode.enable = true;
    environment.systemPackages = [ pkgs.mangohud ];
  };
}
