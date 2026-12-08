{ lib, ... }:
let
  banner = [
    ""
    "       ████ ██████           █████      ██"
    "      ███████████             █████"
    "      █████████ ███████████████████ ███   ███████████"
    "     █████████  ███    █████████████ █████ ██████████████"
    "    █████████ ██████████ █████████ █████ █████ ████ █████"
    "  ███████████ ███    ███ █████████ █████ █████ ████ █████"
    " ██████  █████████████████████ ████ █████ █████ ████ ██████"
    ""
  ];
in
{
  plugins.alpha = {
    enable = true;

    # Update the header in place so Startify keeps its recent files and buttons.
    settings = lib.nixvim.mkRaw ''
      (function()
        local startify = require("alpha.themes.startify")
        local header = startify.section.header

        header.val = ${lib.nixvim.toLuaObject banner}
        header.opts.position = "center"

        return startify.config
      end)()
    '';
  };
}
