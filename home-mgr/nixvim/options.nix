{
    # ---- core editor options ----
    opts = {
      # Indentation: 4-space soft tabs everywhere
      expandtab = true;
      tabstop = 2;
      softtabstop = 2;
      shiftwidth = 2;
      wrap = false;
      number = true;

      cmdheight = 0;
      termguicolors = true;
    };

    globals = {
      mapleader = " ";

      loaded_perl_provider = 0;
      loaded_ruby_provider = 0;
    };

    extraConfigLua = ''
      vim.opt.fillchars:append({ eob = " " })
    '';

    # Kitty padding tweak: kitty remote control over the socket configured in
    # kitty.conf. Removes padding while nvim is focused, restores on exit.
    autoCmd = [
      {
        event = [ "VimEnter" ];
        callback = {
          __raw = ''
            function()
              vim.fn.system("kitty @ --to unix:/tmp/mykitty set-spacing padding=0")
            end
          '';
        };
      }
      {
        event = [ "VimLeave" ];
        callback = {
          __raw = ''
            function()
              vim.fn.system("kitty @ --to unix:/tmp/mykitty set-spacing padding=default")
            end
          '';
        };
      }
    ];
}
