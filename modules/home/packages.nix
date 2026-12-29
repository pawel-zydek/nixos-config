{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # --- Multimedia ---
    vlc                           # Odtwarzacz filmów
    gapless                       # Odtwarzacz muzyki
    spotify                       # Klient Spotify
    gnome-podcasts                # Podcasty
    eartag                        # Edytor tagów MP3/FLAC
    kdePackages.kdenlive          # Program do edycji filmów
    lame flac vorbis-tools opus-tools   # kodery MP3, FLAC, Ogg

    # --- Biuro i nauka ---
    libreoffice                   # Pakiet biurowy
    hunspell                      # Silnik sprawdzania pisowni
    hunspellDicts.pl_PL           # Polski słownik (pl_PL)
    obsidian                      # Aplikacja do notatek w MD
    anki-bin                      # Program do fiszek
    dialect                       # Tłumacz
    newsflash                     # Czytnik RSS
    drawio                        # Tworzenie diagramów i schematów

    # --- Narzędzia ---
    remmina                       # Klient VNC i RDP
    impression                    # Impresja - zapisywanie obrazów ISO na USB
    keepassxc                     # Menadżer haseł (Bitwarden jest w pakietach systemowych)
  ];
}
