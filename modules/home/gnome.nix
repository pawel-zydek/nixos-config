{ lib, pkgs, ... }:
let
  wallpaper = "file://${../../assets/wallpapers/Inne/Beskidy_1.JPG}";
  ptyxisProfile = "5b3f0c6e9d2a4e718c4f1a7be02d6935";   # dowolny, stały identyfikator profilu

  # Menu aplikacji: foldery i ich zawartość (w kolejności wyświetlania)
  appFolders = {
    akcesoria = {
      name = "Akcesoria";
      apps = [
        "bitwarden.desktop"
        "org.keepassxc.KeePassXC.desktop"
        "drawio.desktop"
        "org.gnome.FileRoller.desktop"
      ];
    };
    biuro = {
      name = "Biuro";
      apps = [
        "calc.desktop"
        "writer.desktop"
        "impress.desktop"
        "org.gnome.TextEditor.desktop"
      ];
    };
    multimedia = {
      name = "Dźwięk i obraz";
      apps = [
        "app.drey.EarTag.desktop"
        "com.github.neithern.g4music.desktop"
        "org.gnome.SoundJuicer.desktop"
        "vlc.desktop"
      ];
    };
    # Wbudowane foldery GNOME - nazwy tłumaczy system
    Utilities = {
      name = "X-GNOME-Shell-Utilities.directory";
      translate = true;
      apps = [
        "org.gnome.Papers.desktop"
        "org.gnome.Loupe.desktop"
        "org.gnome.seahorse.Application.desktop"
        "org.gnome.Calculator.desktop"
        "io.gitlab.adhami3310.Impression.desktop"
      ];
    };
    System = {
      name = "X-GNOME-Shell-System.directory";
      translate = true;
      apps = [
        "org.gnome.baobab.desktop"
        "org.gnome.DiskUtility.desktop"
        "org.gnome.SystemMonitor.desktop"
        "org.gnome.Settings.desktop"
        "org.gnome.Extensions.desktop"
        "org.gnome.SimpleScan.desktop"
        "cups.desktop"
      ];
    };
  };

  # Menu aplikacji: kolejność na każdej stronie (foldery i programy).
  # Programy, których tu nie ma, GNOME dokłada na końcu.
  appPages = [
    [
      "akcesoria"
      "biuro"
      "multimedia"
      "Utilities"
      "System"
      "anki.desktop"
      "gns3.desktop"
      "org.wireshark.Wireshark.desktop"
      "org.remmina.Remmina.desktop"
      "steam.desktop"
    ]
  ];

  # Zamiana listy na format, w którym GNOME zapisuje układ strony
  mkPage = with lib.hm.gvariant; lib.imap0 (position: id:
    mkDictionaryEntry [ id (mkVariant [ (mkDictionaryEntry [ "position" (mkVariant position) ]) ]) ]
  );
in
{
  # Rozszerzenia: instalacja i włączenie w jednym miejscu
  programs.gnome-shell = {
    enable = true;
    extensions = map (package: { inherit package; }) (with pkgs.gnomeExtensions; [
      advanced-media-controller   # zamiast Media Controls (porzucone, bez obsługi nowych wersji GNOME)
      appindicator                # to samo co "Ubuntu AppIndicators"
      bluetooth-quick-connect
      caffeine
      clipboard-indicator
      dash-to-dock
      lock-keys-2                 # lockkeys@vaina.lt; wersja febueldo obsługuje tylko GNOME 48
      removable-drive-menu
      runcat
      top-bar-organizer-plus      # kolejność ikon na górnym pasku (następca Top Bar Organizer)
      vitals
    ]);
  };

  # Ikony Papirus (warianty: Papirus, Papirus-Light, Papirus-Dark)
  home.packages = [ pkgs.papirus-icon-theme ];

  # Paleta GNOME w wersji z Ptyxis 48. Od wersji 49 ciemny wariant ma znacznie jaśniejszy
  # niebieski, przez co mc jest blady (kontrast tekstu 2,4:1 zamiast 5,8:1).
  xdg.dataFile."org.gnome.Ptyxis/palettes/gnome48.palette".source = ../../assets/ptyxis/gnome48.palette;

  # Ustawienia GNOME (dconf). Wymienione tu klucze wracają do podanych wartości przy każdym
  # `rebuild`; wszystko inne można swobodnie zmieniać w Ustawieniach i w menadżerze rozszerzeń.
  dconf.settings = {
    # Menu aplikacji (listy są na górze pliku)
    "org/gnome/shell".app-picker-layout = map mkPage appPages;
    "org/gnome/desktop/app-folders".folder-children = builtins.attrNames appFolders;

    # Ikony w docku
    "org/gnome/shell".favorite-apps = [
      "firefox.desktop"
      "thunderbird.desktop"
      "org.gnome.Nautilus.desktop"
      "org.gnome.Ptyxis.desktop"
      "virt-manager.desktop"
      "md.obsidian.Obsidian.desktop"
      "spotify.desktop"
      "io.gitlab.news_flash.NewsFlash.desktop"
    ];

    # Motyw ikon
    "org/gnome/desktop/interface".icon-theme = "Papirus";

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

    # Ptyxis: jeden profil z powyższą paletą
    "org/gnome/Ptyxis" = {
      default-profile-uuid = ptyxisProfile;
      profile-uuids = [ ptyxisProfile ];
    };
    "org/gnome/Ptyxis/Profiles/${ptyxisProfile}".palette = "gnome48";
    "org/gnome/Ptyxis/Shortcuts".primary-menu = "";   # F10 wolne dla mc, htop itp. (domyślnie otwiera menu)

    # Dash to Dock: po lewej, na całą wysokość, zawsze widoczny
    "org/gnome/shell/extensions/dash-to-dock" = {
      dock-position = "LEFT";
      extend-height = true;
      dock-fixed = true;            # bez autoukrywania
      autohide = false;
      intellihide = false;
      dash-max-icon-size = 40;      # rozmiar ikon w px; sam dok jest szerszy o marginesy
    };

    # Top Bar Organizer Plus: kolejność elementów górnego paska (od lewej do prawej).
    # Nowe elementy, których tu nie ma, rozszerzenie dopisuje samo.
    # Podgląd: dconf dump /org/gnome/shell/extensions/top-bar-organizer-plus/
    "org/gnome/shell/extensions/top-bar-organizer-plus" = {
      left-box-order = [
        "activities"
        "media-controls-advanced-media-controller@sanjai.com"
      ];
      center-box-order = [ "dateMenu" ];
      right-box-order = [
        "runcat-indicator"
        "drive-menu"
        "vitalsMenu"
        "item-role-group-appindicator"      # ikony aplikacji (kolejność niżej)
        "clipboardIndicator"
        "lockkeys"
        "screenRecording"
        "screenSharing"
        "dwellClick"
        "a11y"
        "keyboard"
        "quickSettings"
      ];

      # Ikony aplikacji w zasobniku. "full" = stała kolejność; gdyby GNOME Shell
      # się zawieszał lub wylogowywał, zmienić na "safe".
      appindicator-order-mode = "full";
      family-order-appindicator = [
        "appindicator-kstatusnotifieritem-Thunderbird"
        "appindicator-kstatusnotifieritem-vlc"
      ];
    };

    # Vitals: procesor, pamięć i sieć na górnym pasku
    "org/gnome/shell/extensions/vitals".hot-sensors = [
      "_processor_usage_"
      "_memory_usage_"
      "__network-rx_max__"
      "__network-tx_max__"
    ];
  } // lib.mapAttrs' (id: folder:
    lib.nameValuePair "org/gnome/desktop/app-folders/folders/${id}" folder
  ) appFolders;
}
