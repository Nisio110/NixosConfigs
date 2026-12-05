{
  programs.yazi = {
    enable = true;
    shellWrapperName = "y";

    flavors = {
      catppuccin-mocha = ./flavors/catppuccin-mocha.yazi;
    };

    plugins = {

    };

    settings.yazi = {
    };
  }; 
}
