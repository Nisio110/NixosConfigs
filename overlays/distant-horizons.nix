{ pkgs, ... }:

let
  installDir = "/var/lib/minecraft";

  distant-horizons = pkgs.stdenvNoCC.mkDerivation {
    pname = "distant-horizons";
    version = "3.5.0-26.4.1";

    src = pkgs.fetchurl {
      url = "https://cdn.modrinth.com/data/uCdwusMi/versions/uKIztHql/DistantHorizons-3.5.0-26.4.1-fabric-neoforge.jar?mr_download_reason=standalone&mr_game_version=26.4.1&mr_loader=fabrichttps://cdn.modrinth.com/data/uCdwusMi/versions/uKIztHql/DistantHorizons-3.5.0-26.4.1-fabric-neoforge.jar?mr_download_reason=standalone&mr_game_version=26.4.1&mr_loader=fabric";
      sha256 = "sha256-f5iseWMWgiP8WLtMxw6rVPbrZqDjY4BpDXMHP++vNL8=";
    };

    dontUnpack = true;

    installPhase = ''
      runHook preInstall
      install -Dm644 $src $out/DistantHorizons-3.5.0-26.4.1-fabric-neoforge.jar
      runHook postInstall
    '';
  };
in
{
  systemd.tmpfiles.rules = [
    "L+ ${installDir}/mods/DistantHorizons-3.5.0-26.4.1-fabric-neoforge.jar - - - - ${distant-horizons}/DistantHorizons-3.5.0-26.4.1-fabric-neoforge.jar"
  ];
}
