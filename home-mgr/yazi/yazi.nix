{
  programs.yazi = {
    enable = true;
    shellWrapperName = "y";

    flavors = {
      catppuccin-mocha = ./flavors/catppuccin-latte.yazi;
    };

    plugins = {

    };

    settings.yazi = {
    };
  }; 
}
