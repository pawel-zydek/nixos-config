{ config, lib, ... }:
let
  cfg = config.my.hardware.fingerprint;
in
{
  options.my.hardware.fingerprint.enable = lib.mkEnableOption "czytnik linii papilarnych (fprintd)";

  config = lib.mkIf cfg.enable {
    services.fprintd.enable = true;

    # Ekran logowania GDM tylko hasłem: odcisk nie odblokowuje pęku kluczy GNOME,
    # więc zaraz po zalogowaniu i tak pojawiałoby się pytanie o hasło.
    # Ekran blokady i sudo nadal przyjmują odcisk palca.
    # (Logowanie w konsoli bez odcisku ustawia już sam moduł GDM.)
    programs.dconf.profiles.gdm.databases = lib.mkIf config.services.displayManager.gdm.enable (
      lib.mkBefore [
        { settings."org/gnome/login-screen".enable-fingerprint-authentication = false; }
      ]
    );
  };
}
