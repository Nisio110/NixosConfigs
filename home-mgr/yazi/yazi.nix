{
  programs.yazi = {
    enable = true;
    shellWrapperName = "y";

    flavors = {
      catppuccin-latte = ./flavors/catppuccin-latte.yazi;
    };

    theme.flavor = {
      light = "catppuccin-latte";
      dark = "catppuccin-latte";
    };

    plugins = {

    };

    settings.yazi = {
    };
  }; 
}
