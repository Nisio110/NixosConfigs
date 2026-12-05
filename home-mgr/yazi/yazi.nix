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
      mount = ./plugins/mount.yazi;
      rclone = ./plugins/rclone.yazi;
      zoom = ./plugins/zoom.yazi;
    };

    keymap.mgr.prepend_keymap = [
      { on = "+"; run = "plugin zoom 1"; desc = "Zoom in hovered file"; }
      { on = "-"; run = "plugin zoom -1"; desc = "Zoom out hovered file"; }
    ];

    theme.flavor = {
      light = "catppuccin-mocha";
      dark = "catppuccin-mocha";
    };

    settings.yazi = {
    };
  }; 
}
