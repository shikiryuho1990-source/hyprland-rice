#!/usr/bin/env bash
# ============================================================
# HYPRLAND FULL INSTALLER  —  ArchLinux / ChacyOS
# One-command setup: packages → fonts → themes → configs
# ============================================================
set -euo pipefail

# ---- Colors ----
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color
BOLD='\033[1m'

CONFIG_SRC="$(cd "$(dirname "$0")" && pwd)"
CONFIG_DST="$HOME/.config"

# ============================================================
# FUNCTIONS
# ============================================================

info()  { echo -e "${CYAN}  INFO${NC}  $1"; }
ok()    { echo -e "${GREEN}   OK${NC}  $1"; }
warn()  { echo -e "${YELLOW}  WARN${NC}  $1"; }
fail()  { echo -e "${RED}  FAIL${NC}  $1"; }
header(){ echo -e "\n${BOLD}${MAGENTA}━━━ $1 ━━━${NC}\n"; }
ask()   { echo -e -n "${BLUE}  ?${NC}  $1 "; }

# Check if command exists
has_cmd() { command -v "$1" &>/dev/null; }

# Check if package is installed (pacman)
has_pkg() { pacman -Q "$1" &>/dev/null 2>&1; }

# Install core (pacman) package
pkg_install() {
    local pkg="$1"
    if has_pkg "$pkg"; then
        ok "$pkg already installed"
    else
        info "Installing $pkg..."
        sudo pacman -S --noconfirm --needed "$pkg" 2>&1 | tail -1
        ok "$pkg installed"
    fi
}

# Install AUR package
aur_install() {
    local pkg="$1"
    if has_pkg "$pkg"; then
        ok "$pkg already installed"
    else
        info "Installing $pkg from AUR..."
        $AUR_HELPER -S --noconfirm "$pkg" 2>&1 | tail -1
        ok "$pkg installed"
    fi
}

# ============================================================
# WELCOME
# ============================================================
clear
echo -e "${BOLD}${MAGENTA}"
echo "  ╔═══════════════════════════════════════════════╗"
echo "  ║     H Y P R L A N D   F U L L   S E T U P    ║"
echo "  ║        ArchLinux / ChacyOS — One Shot         ║"
echo "  ╚═══════════════════════════════════════════════╝"
echo -e "${NC}"
echo "  This script will install and configure:"
echo "  • Hyprland + core utils (Wayland compositor)"
echo "  • Waybar, Rofi, Dunst, Kitty (UI stack)"
echo "  • Screenshot, clipboard, audio, media tools"
echo "  • Fonts (Nerd Fonts), cursors, icons"
echo "  • Hyprlock, Hypridle, Hyprpaper (lockscreen/idle/wallpaper)"
echo "  • Wlogout (power menu)"
echo "  • Theme switcher scripts"
echo "  • Symlink all configs to ~/.config"
echo ""

# ============================================================
# 1. CHECK SYSTEM
# ============================================================
header "System Check"

if ! has_cmd pacman; then
    fail "This script is for ArchLinux-based systems only (pacman not found)."
    exit 1
fi

if [[ "$(id -u)" -eq 0 ]]; then
    fail "Do NOT run this script as root! Run it as a normal user."
    exit 1
fi

ok "ArchLinux detected"
ok "Running as $(whoami)"

# ============================================================
# 2. PARSE ARGUMENTS
# ============================================================
AUR_HELPER=""
SKIP_PACKAGES=false
SKIP_AUR=false
SKIP_CONFIG=false
AUTO=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        --auto|-y) AUTO=true ;;
        --no-packages) SKIP_PACKAGES=true ;;
        --no-aur) SKIP_AUR=true ;;
        --no-config) SKIP_CONFIG=true ;;
        --aur) AUR_HELPER="$2"; shift ;;
        --help|-h)
            echo "Usage: install.sh [options]"
            echo ""
            echo "Options:"
            echo "  --auto, -y          Non-interactive (auto-confirm everything)"
            echo "  --no-packages       Skip core package installation"
            echo "  --no-aur            Skip AUR package installation"
            echo "  --no-config         Skip config symlink"
            echo "  --aur <helper>      Use specific AUR helper (yay/paru)"
            echo "  --help, -h          Show this help"
            echo ""
            echo "Examples:"
            echo "  install.sh --auto               Full auto install"
            echo "  install.sh --no-aur              Only core packages + config"
            echo "  install.sh --no-packages         Only config symlink"
            exit 0
            ;;
        *) warn "Unknown arg: $1"; shift ;;
    esac
done

# ============================================================
# 3. PACMAN SETUP
# ============================================================
header "System Update"

if [[ "$SKIP_PACKAGES" == false ]]; then
    ask "Update system packages first? [Y/n]"
    if [[ "$AUTO" == true ]]; then
        echo "Y"
        sudo pacman -Syu --noconfirm 2>&1 | tail -1
        ok "System updated"
    else
        read -r REPLY
        if [[ -z "$REPLY" || "$REPLY" =~ ^[Yy]$ ]]; then
            sudo pacman -Syu --noconfirm 2>&1 | tail -1
            ok "System updated"
        else
            info "Skipping system update"
        fi
    fi
else
    info "Skipping package installation"
fi

# ============================================================
# 4. AUR HELPER
# ============================================================
if [[ "$SKIP_AUR" == false && "$SKIP_PACKAGES" == false ]]; then
    header "AUR Helper"

    if [[ -n "$AUR_HELPER" ]]; then
        if has_cmd "$AUR_HELPER"; then
            ok "Using $AUR_HELPER (specified)"
        else
            fail "$AUR_HELPER not found. Install it first or omit --aur"
            exit 1
        fi
    elif has_cmd yay; then
        AUR_HELPER="yay"
        ok "Using yay (already installed)"
    elif has_cmd paru; then
        AUR_HELPER="paru"
        ok "Using paru (already installed)"
    else
        echo "  No AUR helper found. Choose one to install:"
        echo "    1) yay  (recommended — simple, fast)"
        echo "    2) paru (Rust, feature-rich)"
        echo "    3) Skip AUR packages"
        ask "[1/2/3]:"
        if [[ "$AUTO" == true ]]; then
            echo "1"
            AUR_CHOICE=1
        else
            read -r AUR_CHOICE
        fi

        case "$AUR_CHOICE" in
            1)
                info "Installing yay..."
                sudo pacman -S --noconfirm --needed base-devel git
                cd /tmp
                git clone https://aur.archlinux.org/yay-bin.git
                cd yay-bin
                makepkg -si --noconfirm
                cd ~
                rm -rf /tmp/yay-bin
                AUR_HELPER="yay"
                ok "yay installed"
                ;;
            2)
                info "Installing paru..."
                sudo pacman -S --noconfirm --needed base-devel git
                cd /tmp
                git clone https://aur.archlinux.org/paru-bin.git
                cd paru-bin
                makepkg -si --noconfirm
                cd ~
                rm -rf /tmp/paru-bin
                AUR_HELPER="paru"
                ok "paru installed"
                ;;
            *)
                warn "Skipping AUR packages"
                SKIP_AUR=true
                ;;
        esac
    fi
else
    info "AUR helper not needed (packages skipped)"
fi

# ============================================================
# 5. INSTALL CORE PACKAGES
# ============================================================
if [[ "$SKIP_PACKAGES" == false ]]; then
    header "Core Packages (pacman)"

    CORE_PACKAGES=(
        # --- Hyprland stack ---
        hyprland
        waybar
        rofi-wayland
        dunst
        kitty
        grim
        slurp
        hyprlock
        hypridle
        hyprpaper

        # --- Audio ---
        pipewire
        pipewire-pulse
        wireplumber
        playerctl

        # --- System ---
        brightnessctl
        wl-clipboard
        cliphist
        polkit-gnome
        xdg-desktop-portal-hyprland

        # --- Apps ---
        thunar
        firefox
        sddm

        # --- Fonts ---
        ttf-meslo-nerd
        ttf-jetbrains-mono-nerd
        ttf-firacode-nerd
        noto-fonts-emoji

        # --- Utils ---
        networkmanager
        blueman
        bluez
        bluez-utils
        nm-connection-editor
        jq
    )

    echo "  The following packages will be installed:"
    for pkg in "${CORE_PACKAGES[@]}"; do
        echo "    • $pkg"
    done
    echo ""

    ask "Install core packages? [Y/n]"
    if [[ "$AUTO" == true ]]; then
        echo "Y"
        INSTALL_CORE=true
    else
        read -r REPLY
        INSTALL_CORE=false
        if [[ -z "$REPLY" || "$REPLY" =~ ^[Yy]$ ]]; then
            INSTALL_CORE=true
        fi
    fi

    if [[ "$INSTALL_CORE" == true ]]; then
        for pkg in "${CORE_PACKAGES[@]}"; do
            pkg_install "$pkg"
        done
        ok "Core packages installed"
    else
        info "Skipping core packages"
    fi
else
    info "Skipping package installation"
fi

# ============================================================
# 6. INSTALL AUR PACKAGES
# ============================================================
if [[ "$SKIP_AUR" == false && "$SKIP_PACKAGES" == false ]]; then
    header "AUR Packages"

    AUR_PACKAGES=(
        wlogout
        grimblast-git
        bibata-cursor-theme-bin
        tela-circle-icon-theme-git
        catppuccin-sddm-theme
    )

    echo "  The following AUR packages will be installed:"
    for pkg in "${AUR_PACKAGES[@]}"; do
        echo "    • $pkg"
    done
    echo ""

    ask "Install AUR packages? [Y/n]"
    if [[ "$AUTO" == true ]]; then
        echo "Y"
        INSTALL_AUR=true
    else
        read -r REPLY
        INSTALL_AUR=false
        if [[ -z "$REPLY" || "$REPLY" =~ ^[Yy]$ ]]; then
            INSTALL_AUR=true
        fi
    fi

    if [[ "$INSTALL_AUR" == true ]]; then
        for pkg in "${AUR_PACKAGES[@]}"; do
            aur_install "$pkg"
        done

        # Set cursor theme system-wide
        info "Setting Bibata cursor theme..."
        sudo mkdir -p /usr/share/icons/default
        echo "[Icon Theme]" | sudo tee /usr/share/icons/default/index.theme >/dev/null
        echo "Inherits=Bibata-Modern-Classic" | sudo tee -a /usr/share/icons/default/index.theme >/dev/null
        ok "Cursor theme configured"

        ok "AUR packages installed"
    else
        info "Skipping AUR packages"
    fi
else
    info "Skipping AUR packages"
fi

# ============================================================
# 7. OPTIONAL COMPONENTS
# ============================================================
header "Optional Components"

OPTIONAL_PACKAGES=(
    "visual-studio-code-bin:Code editor (AUR)"
    "spotify:Music streaming (AUR)"
    "discord:Voice & chat (AUR)"
    "telegram-desktop:Messaging"
    "obs-studio:Screen recording"
    "mpv:Video player"
    "imv:Image viewer"
    "pavucontrol:Audio settings"
    "btop:System monitor (terminal)"
    "fastfetch:System info"
)

echo "  Optional extras you may want:"
for entry in "${OPTIONAL_PACKAGES[@]}"; do
    IFS=":" read -r pkg desc <<< "$entry"
    echo "    • $pkg  — $desc"
done
echo ""

ask "Install any optional packages? [y/N]"
if [[ "$AUTO" == true ]]; then
    echo "N"
elif read -r REPLY && [[ "$REPLY" =~ ^[Yy]$ ]]; then
    ask "Enter space-separated package names (or 'all'): "
    read -r OPT_CHOICE
    if [[ "$OPT_CHOICE" == "all" ]]; then
        for entry in "${OPTIONAL_PACKAGES[@]}"; do
            IFS=":" read -r pkg desc <<< "$entry"
            if has_pkg "$pkg" 2>/dev/null; then
                ok "$pkg already installed"
            elif [[ "$pkg" == *"/"* ]] || echo "$pkg" | grep -qE '-(bin|git)$'; then
                aur_install "$pkg"
            else
                pkg_install "$pkg"
            fi
        done
    else
        for pkg in $OPT_CHOICE; do
            if has_pkg "$pkg" 2>/dev/null; then
                ok "$pkg already installed"
            elif [[ "$pkg" == *"/"* ]] || echo "$pkg" | grep -qE '-(bin|git)$'; then
                aur_install "$pkg"
            else
                pkg_install "$pkg"
            fi
        done
    fi
fi

# ============================================================
# 8. ENABLE SERVICES
# ============================================================
header "System Services"

SERVICES=(
    pipewire
    pipewire-pulse
    wireplumber
    bluetooth
    NetworkManager
)

echo "  Enabling required services..."
for svc in "${SERVICES[@]}"; do
    if systemctl --user enable --now "$svc" 2>/dev/null; then
        ok "$svc (user) enabled"
    elif sudo systemctl enable --now "$svc" 2>/dev/null; then
        ok "$svc (system) enabled"
    else
        warn "Could not enable $svc (might not be installed)"
    fi
done


# ============================================================
# 8b. SDDM LOGIN MANAGER
# ============================================================
header "SDDM (Login Screen)"

if has_cmd sddm; then
    echo "  Configuring SDDM with Catppuccin theme..."

    SDDM_THEMES_DIR="/usr/share/sddm/themes"
    CATPPUCCIN_THEME=""
    for t in "$SDDM_THEMES_DIR"/catppuccin-*; do
        if [[ -d "$t" ]]; then
            CATPPUCCIN_THEME="$(basename "$t")"
            break
        fi
    done

    if [[ -n "$CATPPUCCIN_THEME" ]]; then
        sudo mkdir -p /etc/sddm.conf.d
        sudo tee /etc/sddm.conf.d/catppuccin.conf > /dev/null << SDDMEOF
[Theme]
Current=${CATPPUCCIN_THEME}
Font=MesloLGM Nerd Font
CursorTheme=Bibata-Modern-Classic
SDDMEOF
        ok "SDDM theme set to ${CATPPUCCIN_THEME}"
    else
        warn "Catppuccin theme not found in $SDDM_THEMES_DIR"
    fi

    if systemctl is-enabled sddm &>/dev/null; then
        ok "SDDM already enabled"
    else
        echo ""
        ask "Enable SDDM as login manager? [Y/n]"
        if [[ "$AUTO" == true ]]; then
            echo "Y"; sudo systemctl enable sddm --now 2>/dev/null && ok "SDDM enabled" || warn "Could not enable SDDM"
        elif read -r REPLY && { [[ -z "$REPLY" ]] || [[ "$REPLY" =~ ^[Yy]$ ]]; }; then
            sudo systemctl enable sddm --now 2>/dev/null && ok "SDDM enabled" || warn "Could not enable SDDM"
        else
            info "SDDM not enabled. Run later: sudo systemctl enable sddm --now"
        fi
    fi
else
    warn "SDDM not installed"
fi

# ============================================================
# 9. LINK CONFIGS
# ============================================================
if [[ "$SKIP_CONFIG" == false ]]; then
    header "Config Symlinks"

    echo "  Linking from: ${BOLD}$CONFIG_SRC${NC}"
    echo "  Linking to:   ${BOLD}$CONFIG_DST${NC}"
    echo ""

    mkdir -p "$CONFIG_DST"

    # --- Hyprland ---
    mkdir -p "$CONFIG_DST/hypr"
    for f in "$CONFIG_SRC"/hypr/*.conf; do
        ln -sf "$f" "$CONFIG_DST/hypr/$(basename "$f")"
    done
    ln -sf "$CONFIG_SRC/hyprlock.conf" "$CONFIG_DST/hypr/hyprlock.conf"
    ln -sf "$CONFIG_SRC/hypridle.conf" "$CONFIG_DST/hypr/hypridle.conf"
    ln -sf "$CONFIG_SRC/hyprpaper.conf" "$CONFIG_DST/hypr/hyprpaper.conf"
    ok "hypr/ linked"

    # --- Hyprland themes ---
    mkdir -p "$CONFIG_DST/hypr/themes"
    for f in "$CONFIG_SRC"/hypr/themes/*.conf; do
        ln -sf "$f" "$CONFIG_DST/hypr/themes/$(basename "$f")"
    done
    ok "hypr/themes/ linked"

    # --- Unified theme definitions ---
    mkdir -p "$CONFIG_DST/hypr/themes-unified"
    for f in "$CONFIG_SRC"/hypr/themes-unified/*.theme; do
        ln -sf "$f" "$CONFIG_DST/hypr/themes-unified/$(basename "$f")"
    done
    ok "themes-unified/ linked"

    # --- Hyprland scripts ---
    mkdir -p "$CONFIG_DST/hypr/scripts"
    ln -sf "$CONFIG_SRC/hypr/scripts/switch-theme.sh" "$CONFIG_DST/hypr/scripts/switch-theme.sh"
    chmod +x "$CONFIG_DST/hypr/scripts/switch-theme.sh"
    ok "hypr/scripts/ linked"

    # --- Waybar ---
    mkdir -p "$CONFIG_DST/waybar"
    ln -sf "$CONFIG_SRC/waybar/config.jsonc" "$CONFIG_DST/waybar/config.jsonc"
    ln -sf "$CONFIG_SRC/waybar/style.css" "$CONFIG_DST/waybar/style.css"
    ok "waybar/ linked"

    # --- Rofi ---
    mkdir -p "$CONFIG_DST/rofi/themes"
    ln -sf "$CONFIG_SRC/rofi/config.rasi" "$CONFIG_DST/rofi/config.rasi"
    for theme in "$CONFIG_SRC"/rofi/themes/*.rasi; do
        ln -sf "$theme" "$CONFIG_DST/rofi/themes/$(basename "$theme")"
    done
    ok "rofi/ linked"

    # --- Dunst ---
    mkdir -p "$CONFIG_DST/dunst"
    ln -sf "$CONFIG_SRC/dunst/dunstrc" "$CONFIG_DST/dunst/dunstrc"
    ok "dunst/ linked"

    # --- Kitty ---
    mkdir -p "$CONFIG_DST/kitty"
    ln -sf "$CONFIG_SRC/kitty/kitty.conf" "$CONFIG_DST/kitty/kitty.conf"
    ok "kitty/ linked"

    # --- GTK ---
    mkdir -p "$CONFIG_DST/gtk-3.0"
    ln -sf "$CONFIG_SRC/gtk/settings.ini" "$CONFIG_DST/gtk-3.0/settings.ini"
    ok "gtk/ linked"

    # --- Wlogout ---
    mkdir -p "$CONFIG_DST/wlogout"
    ln -sf "$CONFIG_SRC/wlogout/layout" "$CONFIG_DST/wlogout/layout"
    ln -sf "$CONFIG_SRC/wlogout/style.css" "$CONFIG_DST/wlogout/style.css"
    ok "wlogout/ linked"

    # --- Scripts ---
    mkdir -p "$CONFIG_DST/hypr/scripts"
    ln -sf "$CONFIG_SRC/scripts/screenshot.sh" "$CONFIG_DST/hypr/scripts/screenshot.sh"
    chmod +x "$CONFIG_DST/hypr/scripts/screenshot.sh"
    ok "scripts/ linked"

    ok "All configs linked!"
else
    info "Skipping config symlink"
fi

# ============================================================
# 10. WALLPAPER DIRECTORY
# ============================================================
header "Wallpaper"

WALLPAPER_DIR="$HOME/Pictures/Wallpapers"
mkdir -p "$WALLPAPER_DIR"

if [[ -z "$(ls -A "$WALLPAPER_DIR" 2>/dev/null)" ]]; then
    info "Wallpaper directory created at ~/Pictures/Wallpapers/"
    echo "  You can download a sample wallpaper:"
    ask "Download a sample wallpaper? [Y/n]"
    if [[ "$AUTO" == true ]]; then
        echo "Y"
        DOWNLOAD_WALL=yes
    elif read -r REPLY && { [[ -z "$REPLY" ]] || [[ "$REPLY" =~ ^[Yy]$ ]]; }; then
        DOWNLOAD_WALL=yes
    else
        DOWNLOAD_WALL=no
    fi

    if [[ "$DOWNLOAD_WALL" == "yes" ]]; then
        info "Downloading Catppuccin wallpaper..."
        curl -sL "https://raw.githubusercontent.com/catppuccin/wallpapers/main/backgrounds/mocha/mountain.jpg" \
            -o "$WALLPAPER_DIR/default.jpg" 2>/dev/null && \
        ok "Sample wallpaper downloaded to $WALLPAPER_DIR/default.jpg" || \
        warn "Could not download wallpaper (no internet?)\n  You can add one manually later."
    fi
else
    ok "Wallpapers directory ready"
fi

# ============================================================
# 11. GTK THEME (optional — Catppuccin)
# ============================================================
header "GTK Theme"

echo "  Install Catppuccin GTK theme for native GTK app styling?"
echo "  (Firefox dialogs, Thunar, etc. will match your Hyprland theme)"
echo ""
ask "Install Catppuccin GTK theme? [y/N]"
if [[ "$AUTO" == true ]]; then
    echo "N"
elif read -r REPLY && [[ "$REPLY" =~ ^[Yy]$ ]]; then
    THEME_DIR="$HOME/.local/share/themes"
    ICON_DIR="$HOME/.local/share/icons"
    mkdir -p "$THEME_DIR" "$ICON_DIR"

    info "Downloading Catppuccin-Mocha GTK theme..."
    TEMP_DIR=$(mktemp -d)
    curl -sL "https://github.com/catppuccin/gtk/releases/download/v1.0.3/Catppuccin-Mocha-Standard-Mauve-Dark.zip" \
        -o "$TEMP_DIR/theme.zip" 2>/dev/null && \
    (cd "$TEMP_DIR" && unzip -q theme.zip && \
     cp -r Catppuccin-Mocha-Standard-Mauve-Dark "$THEME_DIR/" 2>/dev/null) && \
    ok "Catppuccin GTK theme installed" || \
    warn "Could not install GTK theme (no internet?)"

    info "Downloading Tela-circle icon theme..."
    if [[ ! -d "$ICON_DIR/Tela-circle-dark" ]]; then
        curl -sL "https://github.com/vinceliuice/Tela-circle-icon-theme/archive/refs/heads/main.zip" \
            -o "$TEMP_DIR/icons.zip" 2>/dev/null && \
        (cd "$TEMP_DIR" && unzip -q icons.zip && \
         cd Tela-circle-icon-theme-main && ./install.sh -d "$ICON_DIR" 2>/dev/null) && \
        ok "Tela-circle icons installed" || \
        warn "Could not install icon theme"
    else
        ok "Tela-circle icons already installed"
    fi

    rm -rf "$TEMP_DIR"

    # Apply themes via gsettings
    if has_cmd gsettings; then
        gsettings set org.gnome.desktop.interface gtk-theme "Catppuccin-Mocha-Standard-Mauve-Dark" 2>/dev/null
        gsettings set org.gnome.desktop.interface icon-theme "Tela-circle-dark" 2>/dev/null
        ok "GTK theme applied via gsettings"
    fi
fi

# ============================================================
# 12. ZSH / SHELL (optional)
# ============================================================
header "Shell Setup"

echo "  Installed shells on system:"
grep -E '^[^#]' /etc/shells 2>/dev/null | sed 's/^/    • /' || echo "    (none)"

if ! has_cmd zsh; then
    echo ""
    ask "Install Zsh + Oh My Zsh for a better shell? [y/N]"
    if [[ "$AUTO" == true ]]; then
        echo "N"
    elif read -r REPLY && [[ "$REPLY" =~ ^[Yy]$ ]]; then
        pkg_install zsh
        chsh -s "$(which zsh)"
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
        ok "Zsh + Oh My Zsh installed"
    fi
fi

# ============================================================
# 13. APPLY DEFAULT THEME
# ============================================================
header "Apply Theme"

if [[ "$SKIP_CONFIG" == false ]]; then
    info "Applying default theme (Catppuccin Mocha)..."
    SWITCH_SCRIPT="$CONFIG_DST/hypr/scripts/switch-theme.sh"
    if [[ -f "$SWITCH_SCRIPT" ]]; then
        bash "$SWITCH_SCRIPT" catppuccin-mocha 2>/dev/null && \
            ok "Default theme applied" || \
            warn "Could not apply theme (will use placeholders)"
    fi
fi

# ============================================================
# 14. FINISH
# ============================================================
header "Setup Complete"

echo -e "${GREEN}"
echo "  ╔═══════════════════════════════════════════════╗"
echo "  ║     ✅  HYPRLAND READY                        ║"
echo "  ╚═══════════════════════════════════════════════╝"
echo -e "${NC}"

if [[ "$SKIP_CONFIG" == false ]]; then
    echo "  Configs linked to: ${BOLD}$CONFIG_DST${NC}"
    echo ""
    echo "  ${BOLD}Keybindings:${NC}"
    echo "    Super + Enter    → Kitty terminal"
    echo "    Super + D        → App launcher (Rofi)"
    echo "    Super + Ctrl + H → Switch theme (all components)"
    echo "    Super + S        → Scratchpad"
    echo ""
    echo "  ${BOLD}Themes loaded:${NC}"
    echo "    • Hyprland: 5 themes (Super+Ctrl+H to switch)"
    echo "    • Rofi:     4 themes (Super+Ctrl+T to switch)"
fi

echo ""
echo "  ${BOLD}${GREEN}Next steps:${NC}"
echo "  1. Set wallpaper:"
echo "     $ hyprctl hyprpaper wallpaper ,~/Pictures/Wallpapers/your-wallpaper.jpg"
echo ""
echo "  2. Reboot to start SDDM (Catppuccin themed login screen)"
echo "     or from TTY: ${BOLD}exec Hyprland${NC}"
echo ""

# Optional reboot prompt
if [[ "$SKIP_PACKAGES" == false ]]; then
    ask "Reboot now? [y/N]"
    if [[ "$AUTO" == true ]]; then
        echo "N"
    elif read -r REPLY && [[ "$REPLY" =~ ^[Yy]$ ]]; then
        info "Rebooting..."
        sudo reboot
    fi
fi

echo -e "${GREEN}  Enjoy your Hyprland setup! 🚀${NC}"
echo ""
