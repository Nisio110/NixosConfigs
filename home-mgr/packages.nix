{ pkgs, inputs, ... }:
let
  # NOTE
  # might be better to structure these as one list and
  # categorise with comments instead
  apps = with pkgs; [
    prismlauncher
    modrinth
    kando
    libreoffice
    vesktop
    zapzap
    kdePackages.filelight
    jellyfin-desktop
    ente-auth
    spotify
    joplin-desktop
    kicad
    freecad
    orca-slicer
    moonlight-qt
    krita
    ltspice
    cisco-packet-tracer_9
    chromium
    onlyoffice-desktopeditors
    wireshark
  ];

  dev = with pkgs; [
    gcc
    rustc
    cargo
    codex
    (python3.withPackages (ps: [
      ps.pip
      ps.dbus-python
    ]))
    bun
    gh
    avrdude
    forgejo-cli
    nodejs
  ];

  misc = with pkgs; [
    quickemu
    qemu
    omp
    libnotify
    netbird
    claude-code
    kitty-img
    qbittorrent
    weathr
    qbittorrent-cli
    joplin-cli
    bottles
    ethtool
    tree
    tio
    sendme
    arduino-ide
    ripgrep
    htop-vim
    nix-tree
    nh
    nix-output-monitor
    scope-tui
    supertuxkart
    sgdboop
  ];

  # Spawned by the niri session — see niri/niri.nix.
  # waybar, mako and fuzzel come from their home-manager modules.
  niri = with pkgs; [
    swaybg
    xwayland-satellite
  ];

  homePkgs = dev ++ apps ++ misc ++ niri;
in {
  home.packages = homePkgs;
}
