{
  nixpkgs.overlays = [
    (final: prev: {
      minecraft-server = prev.minecraft-server.overrideAttrs (old: {
        version = "26.4";
        src = final.fetchurl {
          url = "https://meta.fabricmc.net/v2/versions/loader/26.4.1/0.20.1/2.0.1/server/jar";
          sha256 = "sha256-SRWlr4rx7mGLen78fYy5+xI/oWdeXMd/rqKHbTYpA+0=";
        };
      });
    })
  ];
}
