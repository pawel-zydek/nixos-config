# Konsolowe narzędzia sieciowe. wavemon i tcpdump dostają tylko potrzebne
# uprawnienia (capabilities), więc działają bez sudo.
{ config, lib, pkgs, ... }:
let
  cfg = config.my.programs.networkTools;
in
{
  options.my.programs.networkTools.enable = lib.mkEnableOption "narzędzia sieciowe: wavemon, bmon, tcpdump";

  config = lib.mkIf cfg.enable {
    programs.wavemon.enable = true;                 # monitor połączenia Wi-Fi
    programs.tcpdump.enable = true;                 # sniffer pakietów
    environment.systemPackages = [ pkgs.bmon ];     # monitor ruchu na interfejsach

    # członkowie tej grupy mogą uruchamiać tcpdump bez sudo
    users.users.${config.my.user}.extraGroups = [ "pcap" ];
  };
}
