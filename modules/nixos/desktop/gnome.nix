{ config, lib, pkgs, ... }:
let
  cfg = config.my.desktop.gnome;
in
{
  options.my.desktop.gnome.enable = lib.mkEnableOption "GNOME z GDM (minimalna instalacja)";

  config = lib.mkIf cfg.enable {
    services.desktopManager.gnome.enable = true;
    services.displayManager.gdm.enable = true;

    # Bez domyślnego zestawu aplikacji GNOME - potrzebne są wypisane niżej
    services.gnome.core-apps.enable = false;

    # Usługi, które GNOME włącza domyślnie, a tu są zbędne
    services.gnome = {
      gnome-initial-setup.enable = false;       # kreator pierwszego uruchomienia
      gnome-remote-desktop.enable = false;      # udostępnianie własnego pulpitu
      gnome-user-share.enable = false;          # udostępnianie plików (WebDAV)
      rygel.enable = false;                     # serwer DLNA
      gnome-browser-connector.enable = false;   # rozszerzenia są w konfiguracji, nie z przeglądarki
      localsearch.enable = false;               # indeksowanie plików w tle
      gcr-ssh-agent.enable = false;             # agenta SSH uruchamia modules/home/ssh.nix
    };
    services.dleyna.enable = false;             # klient DLNA

    environment.gnome.excludePackages = with pkgs; [
      gnome-tour
      gnome-user-docs
      gnome-backgrounds
      gnome-color-manager
      orca                    # czytnik ekranu
    ];

    environment.systemPackages = with pkgs; [
      nautilus                # pliki
      ptyxis                  # terminal
      gnome-text-editor       # edytor tekstu
      gnome-calculator        # kalkulator
      gnome-system-monitor    # monitor systemu (otwierają go też Vitals i RunCat)
      loupe                   # przeglądarka obrazów
      papers                  # przeglądarka PDF
      baobab                  # zużycie dysku
      file-roller             # archiwa: podgląd, pakowanie, rozpakowywanie
    ];

    programs.gnome-disks.enable = true;         # dyski i partycje
    programs.seahorse.enable = true;            # hasła i klucze (pęk kluczy GNOME, GPG, SSH)
    services.gnome.sushi.enable = true;         # podgląd pliku spacją w Nautilusie

    # Nowa karta terminala otwiera się w bieżącym katalogu
    programs.bash.vteIntegration = true;

    # Terminal dla programów konsolowych uruchamianych z menu (btop, htop, vim, mc...).
    # GNOME nie zna Ptyxis, więc bez tego zgłasza, że nie może znaleźć terminala.
    xdg.terminal-exec = {
      enable = true;
      settings.default = [ "org.gnome.Ptyxis.desktop" ];
    };

    # Domyślne programy (przy core-apps = false trzeba je wskazać samemu)
    xdg.mime.defaultApplications = {
      "inode/directory" = "org.gnome.Nautilus.desktop";
      "application/pdf" = "org.gnome.Papers.desktop";
      "text/plain" = "org.gnome.TextEditor.desktop";
      "image/jpeg" = "org.gnome.Loupe.desktop";
      "image/png" = "org.gnome.Loupe.desktop";
      "image/webp" = "org.gnome.Loupe.desktop";
    };
  };
}
