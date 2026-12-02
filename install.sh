#!/bin/bash

set -e
set -u 

DOTFILES_PATH="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

# Other directories needed for installation
CONFIG_DIR="$HOME"/.config
PICTURES_DIR="$(xdg-user-dir PICTURES)"
PICTURES_DIR="${PICTURES_DIR:-$HOME/Pictures}"
WALLPAPER_DIR="$PICTURES_DIR/wallpapers"

mkdir -p "$CONFIG_DIR"
mkdir -p "$WALLPAPER_DIR"

# Install packages
sudo pacman -S --needed - < "$DOTFILES_PATH"/packages/dev-core
sudo pacman -S --needed - < "$DOTFILES_PATH"/packages/apps-core
sudo pacman -S --needed - < "$DOTFILES_PATH"/packages/desktop-core
sudo pacman -S --needed - < "$DOTFILES_PATH"/packages/utils-core
sudo pacman -S --needed - < "$DOTFILES_PATH"/packages/fonts

# Link config directories
ln -sfnT "$DOTFILES_PATH"/config/fuzzel "$CONFIG_DIR"/fuzzel
ln -sfnT "$DOTFILES_PATH"/config/ghostty "$CONFIG_DIR"/ghostty
ln -sfnT "$DOTFILES_PATH"/config/niri "$CONFIG_DIR"/niri
ln -sfnT "$DOTFILES_PATH"/config/quickshell "$CONFIG_DIR"/quickshell

# Set global default rust toolchain
rustup default stable
