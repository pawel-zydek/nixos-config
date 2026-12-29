{ config, lib, ... }:
let
  cfg = config.my.btrfs;
in
{
  options.my.btrfs.enable = lib.mkEnableOption "btrfs (scrub, snapshoty /home przez snapper)";

  config = lib.mkIf cfg.enable {
    # Comiesięczna kontrola sum kontrolnych. Wystarczy "/", bo scrub obejmuje
    # całą partycję ze wszystkimi podwoluminami. (TRIM robi samo btrfs: discard=async)
    services.btrfs.autoScrub = {
      enable = true;
      interval = "monthly";
      fileSystems = [ "/" ];
    };

    # Snapshoty /home w /home/.snapshots (podwolumin tworzy disko)
    services.snapper = {
      persistentTimer = true;            # nadrabia snapshot po włączeniu laptopa
      configs.home = {
        SUBVOLUME = "/home";
        ALLOW_USERS = [ config.my.user ];   # `snapper -c home list` bez sudo
        TIMELINE_CREATE = true;
        TIMELINE_CLEANUP = true;
        TIMELINE_LIMIT_HOURLY = 24;
        TIMELINE_LIMIT_DAILY = 7;
        TIMELINE_LIMIT_WEEKLY = 0;
        TIMELINE_LIMIT_MONTHLY = 3;
        TIMELINE_LIMIT_YEARLY = 0;
      };
    };
  };
}
