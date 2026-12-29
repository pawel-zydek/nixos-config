{ lib, pkgs, ... }:
let
  wallpaper = "file://${../../assets/wallpapers/Inne/Beskidy_1.JPG}";
in
{
  # Rozszerzenia: instalacja i włączenie w jednym miejscu
  programs.gnome-shell = {
    enable = true;
    extensions = map (package: { inherit package; }) (with pkgs.gnomeExtensions; [
      advanced-media-controller   # zamiast Media Controls (porzucone, bez obsługi GNOME 50)
      appindicator                # to samo co "Ubuntu AppIndicators"
      bluetooth-quick-connect
      caffeine
      clipboard-indicator
      dash-to-dock
      lock-keys-2                 # lockkeys@vaina.lt; wersja febueldo obsługuje tylko GNOME 48
      removable-drive-menu
      runcat
      top-bar-organizer
      vitals
    ]);
  };

  # Ustawienia GNOME (dconf). Wymienione tu klucze wracają do podanych wartości przy każdym
  # `rebuild`; wszystko inne można swobodnie zmieniać w Ustawieniach i w menadżerze rozszerzeń.
  dconf.settings = {
    # Ikony w docku
    "org/gnome/shell".favorite-apps = [
      "org.gnome.Nautilus.desktop"
      "firefox.desktop"
      "thunderbird.desktop"
      "obsidian.desktop"
      "spotify.desktop"
      "virt-manager.desktop"
      "org.gnome.Ptyxis.desktop"
    ];

    # Tapeta (ekran blokady używa jej rozmytej wersji)
    "org/gnome/desktop/background" = {
      picture-uri = wallpaper;
      picture-uri-dark = wallpaper;
      picture-options = "zoom";
    };

    # Numery tygodni w kalendarzu
    "org/gnome/desktop/calendar".show-weekdate = true;

    # Przyciski minimalizacji i maksymalizacji okien
    "org/gnome/desktop/wm/preferences".button-layout = "appmenu:minimize,maximize,close";

    # Polska klawiatura i załączony NumLock
    "org/gnome/desktop/input-sources".sources = [
      (lib.hm.gvariant.mkTuple [ "xkb" "pl" ])
    ];
    "org/gnome/desktop/peripherals/keyboard".numlock-state = true;

    # Vitals: procesor, pamięć i sieć na górnym pasku
    "org/gnome/shell/extensions/vitals".hot-sensors = [
      "_processor_usage_"
      "_memory_usage_"
      "__network-rx_max__"
      "__network-tx_max__"
    ];
  };
}
