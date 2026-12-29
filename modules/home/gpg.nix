{ pkgs, ... }:
{
  # instaluje gnupg i zarządza plikami konfiguracyjnymi w ~/.gnupg
  programs.gpg.enable = true;

  # agent GPG z okienkiem na hasło GNOME
  services.gpg-agent = {
    enable = true;
    pinentry.package = pkgs.pinentry-gnome3;
    defaultCacheTtl = 1800;     # sekundy: jak długo agent pamięta hasło po użyciu
    maxCacheTtl = 7200;         # maksymalny czas pamiętania
  };

  # klucze w okienku: Seahorse (modules/nixos/desktop/gnome.nix)
  home.packages = with pkgs; [
    paperkey                    # wydruk klucza tajnego
  ];
}
