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
  ];
}
