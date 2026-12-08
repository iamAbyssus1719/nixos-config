{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # Discord
    discord

    # Esp32
    esptool
    mpremote

    # Laravel
    laravel
  ];

  # Onlyoffice
  programs.onlyoffice = {
    enable = true;
    package = pkgs.onlyoffice-desktopeditors;
  };
}
