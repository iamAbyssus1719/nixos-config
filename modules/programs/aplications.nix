{ pkgs, ... }:

{
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    firefox
    loupe
    pavucontrol
    nautilus
    dbeaver-bin
    hyprpicker
    distrobox
    podman
    arduino-ide
    cava
    inter
    papirus-folders
    osu-lazer-bin
  ];

  programs.nix-ld = {
    enable = true;

    libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
      openssl
      curl
      icu
      libgcc
    ];
  };
}
