
{ pkgs, inputs, ... }:

{
  imports = [
    # desktop
    ./modules/desktop/hyprland.nix
    ./modules/desktop/noctalia.nix
    ./modules/desktop/quickshell.nix
    ./modules/desktop/google-fonts.nix

    # programs
    ./modules/programs/fastfetch.nix
    ./modules/programs/vscode.nix
    ./modules/programs/vscode-settings.nix
    ./modules/programs/laravel.nix
    ./modules/programs/esp32.nix
    ./modules/programs/discord.nix
    ./modules/programs/onlyoffice.nix
    ./modules/programs/luciole.nix
    ./modules/programs/neovim

    # shell
    ./modules/shell/starship.nix
    ./modules/shell/zsh.nix

    # terminal
    ./modules/terminal/wezterm.nix
  ];

  home.username = "abyssus1719";
  home.homeDirectory = "/home/abyssus1719";

  home.stateVersion = "25.11";

  home.packages = [ pkgs.nerd-fonts.jetbrains-mono ];
  fonts.fontconfig.enable = true;

  gtk = {
    enable = true;

    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme.override {
        color = "green";
      };
    };
  };
}
