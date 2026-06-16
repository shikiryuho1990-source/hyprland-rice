# Hyprland Config — ChacyOS / ArchLinux

Modern, clean, minimal, full-featured Hyprland configuration with Catppuccin Mocha theme.

## ✨ Features

| Feature | Description |
|---|---|
| 🎨 **Catppuccin Mocha** | Dark, warm purple-toned theme across all apps |
| 🖼️ **Blur & Shadows** | Smooth 3-pass blur, drop shadows, rounded corners |
| 🎬 **Animations** | Fluid bezier-curved animations for windows, workspaces, borders |
| 📊 **Waybar (upgraded)** | 13 modules: menu, workspaces, window, now-playing, notifications, CPU, RAM, disk, updates, network, bluetooth, audio, clock, weather, power — grouped & interactive |
| 🔍 **Rofi Launcher** | Beautiful app/run/window/emoji launcher |
| 🔔 **Dunst** | Modern notification daemon with urgency levels |
| 💻 **Kitty (upgraded)** | GPU-accelerated terminal, 50+ keybindings, splits, tabs, URL hints, marks, Nerd Font full coverage |
| 🔒 **Hyprlock** | Blurred lockscreen with clock & date |
| 💤 **Hypridle** | Auto-dim, lock, DPMS off, suspend |
| 🖼️ **Hyprpaper** | Wallpaper management |
| 📸 **Screenshots** | Grimblast: PrtSc=copy, Shift+PrtSc=area copy, Super+PrtSc=output, Super+Shift+PrtSc=save (via grim+slurp) |
| ⌨️ **Keybindings** | VIM-style navigation, workspaces, media keys |
| 🖱️ **Touchpad** | Natural scroll, tap-to-click, 3-finger swipe workspaces |
| 🎮 | **Gaming** | Fullscreen rules for games |
| 🖌️ | **Unified Theme Switcher** | 1 switch changes everything: borders, waybar, kitty, dunst, wlogout, rofi, icons, cursor, wallpaper. `Super+Ctrl+H` |

## 📁 Structure

```
D:\Hyprland/
├── hypr/
│   ├── hyprland.conf        # Main entry (sources all below)
│   ├── env.conf              # Environment variables
│   ├── monitors.conf         # Display configuration
│   ├── keybinds.conf         # All key bindings
│   ├── animations.conf       # Animations, decorations, layout
│   ├── rules.conf            # Window rules (float, workspace assign)
│   ├── exec.conf             # Autostart programs
│   ├── workspaces.conf       # Workspace names & assignments
│   └── decorations.conf      # Blur, shadow, rounding
├── hypr/themes/               # 5 switchable themes
│   ├── theme.conf             # Active theme (auto-managed)
│   ├── catppuccin-mocha.conf  # Warm purple (default)
│   ├── tokyo-night.conf       # Dark blue
│   ├── gruvbox.conf           # Warm retro
│   ├── dracula.conf           # Purple/green
│   └── nord.conf              # Arctic blue
├── hypr/scripts/
│   └── hypr-theme.sh          # Theme switcher
├── waybar/
│   ├── config.jsonc          # 13 modules: menu, workspaces, window, player, notif, cpu, mem, disk, updates, network, bt, audio, clock, weather, power
│   └── style.css             # Catppuccin Mocha, glassmorphism, grouped
├── rofi/
│   ├── config.rasi           # Launcher config
│   └── themes/
│       └── minimal.rasi      # Catppuccin Mocha theme
├── dunst/
│   └── dunstrc               # Notification config
├── kitty/
│   └── kitty.conf            # Terminal config
├── gtk/
│   └── settings.ini          # GTK3 theme settings
├── scripts/
│   └── screenshot.sh         # Screenshot utility
├── hyprlock.conf             # Lock screen
├── hypridle.conf             # Idle daemon
├── hyprpaper.conf            # Wallpaper daemon
├── install.sh                # Symlink installer
└── README.md                 # You are here
```

## 🚀 Installation

> **No `chmod +x` needed!** Just use `bash install.sh` or the one-liner below.

### One-liner (straight from GitHub — no clone needed)

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/shikiryuho1990-source/hyprland-rice/main/install.sh)
```

### After cloning

```bash
git clone https://github.com/shikiryuho1990-source/hyprland-rice
cd hyprland-rice
bash install.sh
```

The installer will guide you through:
- System update
- AUR helper install (yay/paru) if missing
- All 20+ core packages (Hyprland stack)
- All 3 AUR packages (wlogout, Bibata cursor, Tela icons)
- Optional extras (VS Code, Spotify, Discord, etc.)
- System services (PipeWire, Bluetooth, NetworkManager)
- All config symlinks
- Wallpaper directory
- Optional Zsh shell setup

### Advanced usage

```bash
# Full auto install (no prompts)
bash install.sh --auto

# Install packages only, skip config
bash install.sh --no-config

# Skip AUR packages
bash install.sh --no-aur

# Use specific AUR helper
bash install.sh --aur paru

# Config only (for re-linking after updates)
bash install.sh --no-packages --no-aur
```

### Manual steps (if you prefer)

```bash
# 1. Install packages
sudo pacman -S hyprland waybar rofi-wayland dunst kitty grim slurp hyprlock hypridle hyprpaper brightnessctl playerctl wl-clipboard cliphist polkit-gnome xdg-desktop-portal-hyprland pipewire pipewire-pulse wireplumber thunar firefox ttf-meslo-nerd ttf-jetbrains-mono-nerd ttf-firacode-nerd noto-fonts-emoji networkmanager blueman bluez bluez-utils nm-connection-editor jq

# 2. AUR packages
yay -S wlogout grimblast-git bibata-cursor-theme-bin tela-circle-icon-theme-git

# 3. Link config
bash Hyprland/install.sh --no-packages --no-aur

# 4. Set wallpaper
mkdir -p ~/Pictures/Wallpapers
# Copy your wallpaper to ~/Pictures/Wallpapers/default.jpg

# 5. Enable services
systemctl --user enable --now pipewire pipewire-pulse wireplumber
sudo systemctl enable --now bluetooth NetworkManager

# 6. Start Hyprland
exec Hyprland
```

## ⌨️ Keybindings Reference

| Key | Action |
|---|---|
| `Super + Enter` | Open terminal (kitty) |
| `Super + D` / `Super + Space` | App launcher (rofi) |
| `Super + Q` | Floating terminal |
| `Super + B / W` | Browser (Firefox) |
| `Super + E / T` | File manager (Thunar) |
| `Super + C` | Close window |
| `Super + F` | Toggle float |
| `Super + Z` | Fullscreen |
| `Super + H/J/K/L` | Focus VIM direction |
| `Super + Shift + H/J/K/L` | Move window VIM direction |
| `Super + Alt + H/J/K/L` | Resize window |
| `Super + 1-0` | Switch workspace |
| `Super + Shift + 1-0` | Move window to workspace |
| `Super + S` | Toggle scratchpad |
| `Super + Shift + S` | Move to scratchpad |
| `Super + Shift + R` | Reload Hyprland |
| `PrtSc` | Copy full screenshot |
| `Shift + PrtSc` | Copy area screenshot |
| `Super + Ctrl + L` | Lock screen (hyprlock) |
| `Super + Shift + P` | Color picker (hyprpicker -a) |
| `Super + Ctrl + H` | Unified theme switcher (all components) |
| `Super + Ctrl + Shift + H` | Cycle to next unified theme |
| `Super + Shift + PrtSc` | Save area screenshot to file |
| `XF86Audio*` | Volume & media keys |

## 🎨 Theme

This config uses **Catppuccin Mocha** (https://github.com/catppuccin/catppuccin) with the mauve accent.

**Switchable themes:** `Super+Ctrl+H` (all components) or `~/.config/hypr/scripts/switch-theme.sh`

Recommended GTK theme: `Catppuccin-Mocha-Standard-Mauve-Dark`
Recommended icon pack: `Tela-circle-dark`
Recommended cursor: `Bibata-Modern-Classic`

## ⚙️ Customization Tips

- **Animations**: Edit `hypr/animations.conf` — adjust bezier curves, speeds
- **Workspace per monitor**: Uncomment workspace assignments in `hypr/workspaces.conf`
- **Keybindings**: Edit `hypr/keybinds.conf` — change $mainMod to ALT if preferred
- **Waybar modules**: Edit `waybar/config.jsonc` — add/remove modules
- **Colors**: All files use Catppuccin Mocha hex values. Change accent by replacing `#cba6f7` (mauve)
