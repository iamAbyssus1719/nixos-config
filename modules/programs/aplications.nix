{ pkgs, ... }:

{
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
    wf-recorder
    libnotify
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
