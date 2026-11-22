{
  programs = {
    git = {
      enable = true;
      settings = {
        user.email = "vermeulen.mp@gmail.com";
        user.name = "Marco Vermeulen";
        init.defaultBranch = "main";
        commit.gpgSign = true;
        core.autocrlf = "input";
        # Global hooks: no push to main or master during a Ralph run. Each
        # repo's own .git/hooks still run, chained from here.
        core.hooksPath = "~/.config/git/hooks";
        tag.gpgSign = true;
        pull.rebase = true;
      };
      signing.key = "E1C2A16A9D3C07D3E75FA13847F7ABD6F9FBD428";
    };
  };

  xdg.configFile."git/hooks".source = ./git-hooks;
}
