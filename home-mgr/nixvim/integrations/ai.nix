{ pkgs, ... }:

{
  # codecompanion is in nixpkgs.vimPlugins. We could use plugins.codecompanion
  # but the custom adapter extension is a function — easier to write the whole
  # setup() call in raw lua.
  extraPlugins = with pkgs.vimPlugins; [
    codecompanion-nvim
  ];

  extraConfigLua = ''
    require("codecompanion").setup({
      interactions = {
        chat   = { adapter = "openai" },
        inline = { adapter = "openai" },
        cmd    = { adapter = "openai" },
      },
      adapters = {
        http = {
          openai = function()
            return require("codecompanion.adapters").extend("openai", {
              env = { api_key = "file:/home/oisin/.local/secrets/openai_api_key" },
            })
          end,
        },
      },
    })
  '';

  keymaps = [
    { mode = [ "n" "v" ]; key = "<leader>aa"; action = "<cmd>CodeCompanionActions<cr>";     options.desc = "AI actions"; }
    { mode = [ "n" "v" ]; key = "<leader>ac"; action = "<cmd>CodeCompanionChat Toggle<cr>"; options.desc = "AI chat toggle"; }
    { mode = "v";          key = "<leader>aA"; action = "<cmd>CodeCompanionChat Add<cr>";   options.desc = "Add selection to chat"; }
    { mode = [ "n" "v" ]; key = "<leader>ai"; action = ":CodeCompanion ";                    options.desc = "AI inline (cmd)"; }
  ];
}
