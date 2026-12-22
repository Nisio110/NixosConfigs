{ pkgs, ... }:

let
  customPlugins = import ../_pkgs.nix { inherit pkgs; };
in
{
  plugins.typescript-tools = {
    enable = true;

    settings = {
      # capabilities are injected globally via VimEnter in completion.nix.

      settings = {
        tsserver_file_preferences = {
          includeInlayParameterNameHints = "all";
          includeInlayEnumMemberValueHints = true;
          includeInlayFunctionLikeReturnTypeHints = true;
          includeInlayFunctionParameterTypeHints = true;
          includeInlayPropertyDeclarationTypeHints = true;
          includeInlayVariableTypeHints = true;
        };
      };
    };
  };

  extraPlugins = [ customPlugins.web-tools-nvim ];
  extraPackages = with pkgs; [ browser-sync hurl ];

  extraConfigLua = ''
    require("web-tools").setup({
      keymaps = { repeat_rename = false },
      hurl = { floating = false },
    })
  '';

  keymaps = [
    { mode = "n"; key = "<leader>Wp"; action = "<cmd>BrowserPreview<cr>"; options.desc = "Preview current file"; }
    { mode = "n"; key = "<leader>Wo"; action = "<cmd>BrowserOpen<cr>";    options.desc = "Open browser preview root"; }
    { mode = "n"; key = "<leader>Ws"; action = "<cmd>BrowserStop<cr>";    options.desc = "Stop browser preview"; }
    { mode = "n"; key = "<leader>Wh"; action = "<cmd>HurlRun<cr>";        options.desc = "Run Hurl file"; }
    { mode = "x"; key = "<leader>Wh"; action = ":HurlRun<cr>";            options.desc = "Run Hurl selection"; }
    { mode = "n"; key = "<leader>Wn"; action = ":Npm ";                   options.desc = "Enter npm command"; }
  ];
}
