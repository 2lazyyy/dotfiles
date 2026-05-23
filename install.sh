#!/bin/bash

set -e
DOTFILES_DIR="$HOME/.config/dotfiles"

# INSTALL REQUIRED PACKAGES

sudo apt update
sudo apt install -y \
  firefox-esr \
  bspwm \
  sxhkd \
  imagemagick \
  zsh \
  kitty \
  fonts-dejavu-core \
  git \
  jq \
  curl \
  wget \
  unzip \
  rofi \
  feh \
  gh \
  ninja-build \
  libmpdclient-dev \
  libxcb-util0-dev \
  xcb-proto \
  libxcb-composite0-dev \
  libpulse-dev \
  libiw-dev \
  libcurl4-openssl-dev \
  libasound2-dev \
  cmake \
  build-essential \
  python3-sphinx \
  pkg-config \
  libxcb1-dev \
  libxcb-keysyms1-dev \
  libxcb-icccm4-dev \
  libxcb-randr0-dev \
  libxcb-xinerama0-dev \
  libxcb-xrm-dev \
  libxcb-cursor-dev \
  libjsoncpp-dev \
  libxcb-image0-dev \
  libxcb-ewmh-dev \
  libxcb-xkb-dev \
  libxcb-shape0-dev

# CREATE REQUIRED DIRECTORIES

mkdir -p "$HOME/.config/buildsrc"
mkdir -p "$HOME/.local/share/fonts"

# COPY DOTFILES CONFIGS

if [ -d "$DOTFILES_DIR/.config" ]; then
  cp -r "$DOTFILES_DIR/.config/"* "$HOME/.config/"
fi

if [ -f "$DOTFILES_DIR/.zshrc" ]; then
  cp "$DOTFILES_DIR/.zshrc" "$HOME/"
fi

# INSTALL NERD FONT

cd "$HOME/.local/share/fonts" || exit

wget -O JetBrainsMono.zip \
  https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip

unzip -o JetBrainsMono.zip

rm JetBrainsMono.zip

fc-cache -fv

# CLONE WALLPAPERS

if [ ! -d "$HOME/Pictures/walls" ]; then
  git clone https://github.com/2lazyyy/walls.git \
    "$HOME/Pictures/walls"
fi

# BUILD NEOVIM FROM SOURCE

if [ ! -d "$HOME/.config/buildsrc/neovim" ]; then
  git clone https://github.com/neovim/neovim \
    "$HOME/.config/buildsrc/neovim"
fi

cd "$HOME/.config/buildsrc/neovim" || exit

git checkout stable

make CMAKE_BUILD_TYPE=RelWithDebInfo

sudo make install

# BUILD POLYBAR FROM SOURCE

if [ ! -d "$HOME/.config/buildsrc/polybar" ]; then
  git clone --recursive https://github.com/polybar/polybar \
    "$HOME/.config/buildsrc/polybar"
fi

cd "$HOME/.config/buildsrc/polybar" || exit

mkdir -p build

cd build || exit

cmake ..

make -j"$(nproc)"

sudo make install

# INSTALL AFETCH

if [ ! -d "$AFETCH_DIR" ]; then
  git clone https://github.com/13-CF/afetch.git "$AFETCH_DIR"
else
  cd "$AFETCH_DIR" && git pull
fi

cd "$AFETCH_DIR" && make
sudo cp afetch /usr/local/bin/
sudo chmod 755 /usr/local/bin/afetch

# CONFIGURING bspwm

if [ -f "$HOME/.config/bspwm/bspwmrc" ]; then
  chmod +x "$HOME/.config/bspwm/bspwmrc"
fi

if [ -f "$HOME/.config/sxhkd/sxhkdrc" ]; then
  chmod +x "$HOME/.config/sxhkd/sxhkdrc"
fi

echo "======================================"
echo "Installation completed successfully."
echo "======================================"

# INSTALLING NVIDIA DRIVERS: https://www.youtube.com/watch?v=QqINMp1UOnY

#sudo mv -f $HOME/.config/dotfiles/install/configfiles/sources.list /etc/apt/sources.list
#sudo apt modernize-sources
#sudo apt update && sudo apt install linux-headers-$(dpkg --print-architecture)
#sudo apt install nvidia-kernel-dkms nvidia-driver firmware-misc-nonfree

#CONFIGURING KEYBOARD BRIGHTNESS TO LAPTOP
#(directories might be different because of your hardware)

#echo "3" | sudo tee /sys/class/leds/asus::kbd_backlight/brightness > /dev/null

#CONFIGURING SOFT TOUCH FOR LAPTOP

#sudo mkdir -p /etc/X11/xorg.conf.d

#sudo tee -a /etc/X11/xorg.conf.d/40-libinput.conf > /dev/null << 'EOF'
#Section "InputClass"
#    Identifier "libinput touchpad catchall"
#    MatchIsTouchpad "on"
#    MatchDevicePath "/dev/input/event*"
#    Driver "libinput"
#    Option "Tapping" "on"
#    Option "TappingDrag" "on"
#    Option "NaturalScrolling" "true"
#EndSection
#EOF

# MAKES SO WHEN LAPTOP LID IS CLOSED THE LAPTOP KEEPS FUNCTIONING.

#sudo cp /etc/systemd/logind.conf /etc/systemd/logind.conf.bak
# Set HandleLidSwitch=ignore
#sudo sed -i 's/^#\?HandleLidSwitch=.*/HandleLidSwitch=ignore/' /etc/systemd/logind.conf
# Set HandleLidSwitchDocked=ignore
#sudo sed -i 's/^#\?HandleLidSwitchDocked=.*/HandleLidSwitchDocked=ignore/' /etc/systemd/logind.conf
#sudo systemctl restart systemd-logind

# to-do list

# configure rofi and picom (for transparent terminal).
# configure zsh.
# reboot
