{
  programs.yazi = {
    enable = true;
    shellWrapperName = "y";

    flavors = {
      catppuccin-latte = ./flavors/catppuccin-mocha.yazi;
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
