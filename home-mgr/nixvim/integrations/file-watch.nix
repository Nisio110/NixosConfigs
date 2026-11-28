{ pkgs, ... }:

let
  customPlugins = import ../_pkgs.nix { inherit pkgs; };
in
{
  extraPlugins = [ customPlugins.nvim-file-watch ];

  extraConfigLua = ''
    require("file-watch").setup({ notify = false })
  '';

  # The plugin registers user commands :FileWatchEnable / :FileWatchDisable /
  # :FileWatchToggle / :FileWatchStatus on its own.
}
