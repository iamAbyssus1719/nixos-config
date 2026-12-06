{ pkgs, ... }:

{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    withRuby = true;
    withPython3 = true;
  };

  home.packages = with pkgs; [
    git
    curl
    wget
    ripgrep
    fd
    gcc
    nodejs
    unzip
    lua-language-server
    typescript-language-server
    vue-language-server
  ];

  xdg.configFile."nvim/init.lua".source = ./init.lua;
  xdg.configFile."nvim/lua".source = ./lua;
}
