{ pkgs, ... }:
{
  programs.git = {
    enable = true;
    package = pkgs.gitFull;
    settings = {
      user = {
        name = "Paweł Żydek";
        email = "343913832+pawel-zydek@users.noreply.github.com";
      };
      pull.rebase = true;
      init.defaultBranch = "main";
      # token trzymany w pęku kluczy GNOME zamiast jawnym tekstem w ~/.git-credentials
      credential.helper = "libsecret";
    };
  };
  # GitHub z terminala; `gh auth login` loguje przez przeglądarkę i obsługuje git push
  programs.gh.enable = true;
}
