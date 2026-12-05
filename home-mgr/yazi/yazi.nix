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
      };
      rclone = {
        package = ./plugins/rclone.yazi;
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
