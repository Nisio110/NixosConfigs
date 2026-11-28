# if nixvim is causing issues revert this file's commit
{ inputs, pkgs, ... }: {
  programs.nixvim = {
    imports = [ ((inputs.import-tree.filter (path: path != "/nixvim.nix")) ./.) ];
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
  };

  # Tools used by the editor remain available on the user's PATH.
  home.packages = with pkgs; [
    lldb
    stylua prettierd ruff shfmt rustfmt nixpkgs-fmt
    cppcheck eslint_d shellcheck markdownlint-cli
    nodejs typescript
    clang-tools gcc cmake
    yazi
  ];
}
