<div align="center">
  <img src="https://icon.icepanel.io/Technology/svg/NixOS.svg" alt="NixOS Logo" width="160"/>

# NixOS Configuration

Modular NixOS 26.05 setup using Flakes and Home Manager.

![NixOS](https://img.shields.io/badge/NixOS-26.05-5277C3?style=for-the-badge&logo=nixos&logoColor=white)
![Flakes](https://img.shields.io/badge/Nix-Flakes-7EBAE4?style=for-the-badge&logo=nixos&logoColor=white)
![Home Manager](https://img.shields.io/badge/Home_Manager-Enabled-5277C3?style=for-the-badge&logo=nixos&logoColor=white)
![Hyprland](https://img.shields.io/badge/Hyprland-Wayland-00A8E8?style=for-the-badge&logo=wayland&logoColor=white)
![Shell](https://img.shields.io/badge/Shell-Zsh_%2B_Starship-89E051?style=for-the-badge&logo=gnu-bash&logoColor=black)

</div>

---

## Structure

```text
.
├── flake.lock
├── flake.nix
├── home-manager
│   ├── configs
│   │   ├── hyprland
│   │   │   ├── hyprland.lua
│   │   │   └── scripts
│   │   │       ├── captura.sh
│   │   │       ├── Flotantes.sh
│   │   │       └── Opacidad.sh
│   │   ├── noctalia
│   │   │   ├── assets
│   │   │   │   ├── Gruvbox.png
│   │   │   │   ├── Gruvbox-vertical.png
│   │   │   │   └── YUKI.jpg
│   │   │   └── settings.nix
│   │   └── quickshell
│   │       ├── desktop
│   │       │   ├── Calendar.qml
│   │       │   ├── Card.qml
│   │       │   ├── Chip.qml
│   │       │   ├── Clock.qml
│   │       │   ├── frases.txt
│   │       │   ├── Github.qml
│   │       │   ├── LayoutCenter.qml
│   │       │   ├── LayoutLaptop.qml
│   │       │   ├── LayoutSingle.qml
│   │       │   ├── LayoutVertical.qml
│   │       │   ├── LEEME.md
│   │       │   ├── Lyrics.qml
│   │       │   ├── MediaBtn.qml
│   │       │   ├── Mundo.qml
│   │       │   ├── NowPlaying.qml
│   │       │   ├── Procesos.qml
│   │       │   ├── qmldir
│   │       │   ├── Quote.qml
│   │       │   ├── shell.qml
│   │       │   ├── Sky.qml
│   │       │   ├── StatRow.qml
│   │       │   ├── SystemStats.qml
│   │       │   ├── Tareas.qml
│   │       │   ├── tareas.txt
│   │       │   ├── Theme.qml
│   │       │   ├── WaveBar.qml
│   │       │   ├── wave.png
│   │       │   ├── wave-vertical-1080x1920.png
│   │       │   └── Weather.qml
│   │       ├── Menu
│   │       │   ├── RadialMenu.qml
│   │       │   └── shell.qml
│   │       └── Menu2
│   │           └── shell.qml
│   ├── home.nix
│   └── modules
│       ├── desktop
│       │   ├── google-fonts.nix
│       │   ├── hyprland.nix
│       │   ├── noctalia.nix
│       │   └── quickshell.nix
│       ├── programs
│       │   ├── config-Programs
│       │   │   ├── fastfetch.nix
│       │   │   ├── luciole.nix
│       │   │   └── vscode-settings.nix
│       │   ├── programs.nix
│       │   └── vscode.nix
│       ├── shell
│       │   ├── starship.nix
│       │   └── zsh.nix
│       └── terminal
│           └── wezterm.nix
├── hosts
│   └── nixos
│       ├── configuration.nix
│       └── hardware-configuration.nix
├── modules
│   ├── desktop
│   │   ├── hyprland.nix
│   │   ├── noctalia.nix
│   │   └── sddm
│   │       ├── profile
│   │       │   └── YUKI.jpg
│   │       └── sddm.nix
│   ├── programs
│   │   ├── aplications.nix
│   │   ├── customization.nix
│   │   ├── development.nix
│   │   ├── hardware.nix
│   │   └── utilities.nix
│   ├── services
│   │   ├── postgresql.nix
│   │   ├── server.nix
│   │   └── services.nix
│   └── system
│       ├── audio.nix
│       └── bluetooth.nix
└── README.md
```

## Main Stack

- **OS:** NixOS 26.05
- **Compositor / Desktop:** Hyprland, SDDM, Noctalia, UWSM, QuickShell
- **Terminal & Shell:** WezTerm, Zsh, Starship, Fastfetch
- **Dev & Tools:** VS Code, Git, Apache, PHP, MariaDB, PostgreSQL, Node.js, Composer
- **Management:** Nix Flakes + Home Manager

## Setup & Usage

1. Enable flakes in your NixOS configuration:

```nix
nix.settings.experimental-features = [ "nix-command" "flakes" ];
```

2. Back up `/etc/nixos` and clone the repo:

```bash
sudo cp -r /etc/nixos /etc/nixos.backup
sudo git clone https://github.com/iamAbyssus1719/nixos-config.git /etc/nixos
```

3. Generate hardware config for the host machine:

```bash
sudo nixos-generate-config
```

4. Stage new files (`git add .`) and apply the configuration:

```bash
nix flake check /etc/nixos
sudo nixos-rebuild switch --flake /etc/nixos#nixos
```

### Maintenance

- **Update flake inputs:** `nix flake update /etc/nixos && sudo nixos-rebuild switch --flake /etc/nixos#nixos`
- **Rollback generation:** `sudo nixos-rebuild switch --rollback`

---

Personal configuration repository.
