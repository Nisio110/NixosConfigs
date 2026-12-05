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
    };

    theme.flavor = {
      light = "catppuccin-mocha";
      dark = "catppuccin-mocha";
    };

    settings.yazi = {
    };
  }; 
}
