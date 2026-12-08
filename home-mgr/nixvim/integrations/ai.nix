{ pkgs, ... }:

{
  extraPlugins = with pkgs.vimPlugins; [
    codecompanion-nvim
  ];
  extraPackages = [ pkgs.codex-acp ];

  extraConfigLua = ''
    require("codecompanion").setup({
      interactions = {
        chat   = { adapter = "codex" },
        inline = { adapter = "codex" },
      },
      adapters = {
        acp = {
          codex = function()
            return require("codecompanion.adapters").extend("codex", {
              defaults = { auth_method = "chat-gpt" },
            })
          end,
        },
      },
      display = {
        chat = {
          window = { layout = "vertical", position = "right", width = 0.35 },
        },
      },
    })
  '';

  keymaps = [
    { mode = [ "n" "v" ]; key = "<leader>aa"; action = "<cmd>CodeCompanionActions<cr>";     options.desc = "AI actions"; }
    { mode = [ "n" "v" ]; key = "<leader>ac"; action = "<cmd>CodeCompanionChat Toggle<cr>"; options.desc = "AI chat toggle"; }
    { mode = "v";          key = "<leader>aA"; action = "<cmd>CodeCompanionChat Add<cr>";   options.desc = "Add selection to chat"; }
    { mode = [ "n" "v" ]; key = "<leader>ai"; action = ":CodeCompanion ";                    options.desc = "AI inline"; }
  ];
}
