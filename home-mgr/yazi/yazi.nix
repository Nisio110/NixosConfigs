{
  programs.yazi = {
    enable = true;
    shellWrapperName = "y";

    flavors = {
      catppuccin-mocha = ./flavors/catppuccin-mocha.yazi;
    };

    theme.flavor = {
      light = "catppuccin-mocha";
      dark = "catppuccin-mocha";
    };

    plugins = {

    };

    settings.yazi = {
    };
  }; 
}
