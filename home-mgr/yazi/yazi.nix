{
  programs.yazi = {
    enable = true;
    shellWrapperName = "y";

    flavors = {
      catppuccin-mocha = ./flavors/catppuccin-mocha.yazi;
    };

    plugins = {
      full-border = {
        package = ./plugins/full-border.yazi;
        setup = true;
      };
      mount = {
        package = ./plugins/mount.yazi;
        setup = true;
      };
      rclone = {
        package = ./plugins/rclone.yazi;
        setup = true;
      };
      zoom = {
        package = ./plugins/zoom.yazi;
        setup = true;
      };
    };

    theme.flavor = {
      light = "catppuccin-mocha";
      dark = "catppuccin-mocha";
    };

    settings.yazi = {
    };
  }; 
}
