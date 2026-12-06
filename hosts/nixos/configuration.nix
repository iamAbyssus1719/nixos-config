{ config, pkgs, ... }:

{
  imports = [
    # Hardware
    ./hardware-configuration.nix

    # System
    ../../modules/system/audio.nix
    ../../modules/system/bluetooth.nix

    # Desktop
    ../../modules/desktop/hyprland.nix
    ../../modules/desktop/noctalia.nix
    ../../modules/desktop/sddm/sddm.nix

    # Services
    ../../modules/services/server.nix
    ../../modules/services/postgresql.nix

    # Programs
    ../../modules/programs/development.nix
    ../../modules/programs/terminal.nix
    ../../modules/programs/aplications.nix
    ../../modules/programs/customization.nix
    ../../modules/programs/utilities.nix
    ../../modules/programs/osu-lazer.nix
    ../../modules/programs/obs.nix
    ../../modules/programs/nautilus.nix
    ../../modules/programs/razer.nix
  ]; 

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Networking
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  # Localization
  time.timeZone = "America/Merida";
  i18n.defaultLocale = "es_MX.UTF-8";

  services.xserver.xkb = {
    layout = "es";
    variant = "";
  };

  hardware.opentabletdriver.enable = true;
  hardware.opentabletdriver.blacklistedKernelModules = [ "wacom" "hid-uclogic" ];

  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  nix.settings.experimental-features = [
  "nix-command"
  "flakes"
  ];

  # Virtualbox
  virtualisation.virtualbox.host.enable = true;
  users.extraGroups.vboxusers.members = [ "abyssus1719" ];

  # OpenRazer
  hardware.openrazer.enable = true;
  hardware.openrazer.users = ["abyssus1719"];

  # Audio
  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  # Graphics
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # USB
  services.udisks2.enable = true;
  services.gvfs.enable = true;

  # XDG
  xdg.autostart.enable = true;

  # User
  users.users.abyssus1719 = {
    isNormalUser = true;
    description = "Abyssus1719";
    extraGroups = [
      "networkmanager"
      "wheel"
      "dialout"
    ];
  };

  users.defaultUserShell = pkgs.zsh;
  programs.zsh.enable = true;

  # Packages
  nixpkgs.config.allowUnfree = true;

  # Fonts
  fonts.packages = with pkgs; [
    inconsolata
  ];

  # State version
  system.stateVersion = "26.05";

}
