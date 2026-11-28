{ pkgs, ... }:

let
  customPlugins = import ../_pkgs.nix { inherit pkgs; };
in
{
  extraPlugins = [
    customPlugins.remote-ssh-nvim
    customPlugins.telescope-remote-buffer
  ];

  extraConfigLua = ''
    require("remote-ssh").setup({})
  '';

  keymaps = [
    {
      mode = "n";
      key = "<leader>uR";
      action = "<cmd>RemoteOpen<cr>";
      options.desc = "Remote open (SSH)";
    }
  ];
}
