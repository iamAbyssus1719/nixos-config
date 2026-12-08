{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    bibata-cursors
    papirus-icon-theme
    papirus-folders
    nwg-look
  ];
}
