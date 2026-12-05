{ inputs, lib, hostname, ... }:
{
  nixpkgs.overlays = lib.optionals (hostname == "olaptop") [
    (final: prev: {
      freerdp = prev.freerdp.overrideAttrs (finalAttrs: oldAttrs: {
        version = "3.34.1";
        src = oldAttrs.src.override {
          hash = "sha256-wqZu5QHVFi6phjPyTP+ZmW7YtqoKDZgw2Xh5yEHC6ZY=";
        };
      });
      winapps = inputs.winapps.packages.${prev.stdenv.hostPlatform.system}.winapps.override {
        freerdp = final.freerdp;
      };
      winapps-launcher = inputs.winapps.packages.${prev.stdenv.hostPlatform.system}.winapps-launcher.override {
        winapps = final.winapps;
      };
    })
  ];
}
