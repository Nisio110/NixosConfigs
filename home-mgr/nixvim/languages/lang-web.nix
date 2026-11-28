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

}
