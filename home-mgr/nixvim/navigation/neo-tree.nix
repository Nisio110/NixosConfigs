{
  plugins.neo-tree = {
    enable = true;
    settings = {
      window.width = 30;

      default_component_configs = {
        git_status.symbols = {
          #ignored   = "◌";
          added     = "✚";
          deleted   = "✖";
          modified  = "";
          renamed   = "󰁕";
          untracked = "";
          ignored   = "";
          unstaged  = "󰄱";
          staged    = "";
          conflict  = "";
        }; 
        indent = {
          with_expanders = true;
          expander_collapsed = "";
          expander_expanded = "";
          expander_highlight = "NeoTreeExpander";
        };
      };

      filesystem = {
        filtered_items = {
          visible = true;
          hide_dotfiles = false;
          hide_gitignored = false;
        };
        async_directory_scan = "always";
      };

      source_selector.statusline = true;
    };
  };

  # The original config relinks a few highlight groups so dotfiles/ignored
  # files don't render dimmed when filtered_items.visible = true. Done via
  # autoCmd because it has to re-run on every :colorscheme change.
  extraConfigLua = ''
    do
      local function relink()
        vim.api.nvim_set_hl(0, "NeoTreeGitIgnored",   { link = "NeoTreeFileName" })
        vim.api.nvim_set_hl(0, "NeoTreeDotfile",      { link = "NeoTreeFileName" })
        vim.api.nvim_set_hl(0, "NeoTreeHiddenByName", { link = "NeoTreeFileName" })
      end
      relink()
      vim.api.nvim_create_autocmd("ColorScheme", { callback = relink })
    end
  '';

  keymaps = [
    {
      mode = "n";
      key = "<C-n>";
      action = ":Neotree filesystem toggle reveal left<CR>";
    }
    {
      mode = "n";
      key = "/";
      action = ":Neotree toggle current reveal_force_cwd<cr>";
    }
    {
      mode = "n";
      key = "|";
      action = ":Neotree reveal<cr>";
    }
    {
      mode = "n";
      key = "gd";
      action = ":Neotree float reveal_file=<cfile> reveal_force_cwd<cr>";
    }
    {
      mode = "n";
      key = "<leader>b";
      action = ":Neotree toggle show buffers right<cr>";
    }
    {
      mode = "n";
      key = "<leader>s";
      action = ":Neotree float git_status<cr>";
    }
  ];
}
