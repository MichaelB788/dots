#!/usr/bin/env bash

set -euo pipefail

install_packages() {
  local pacman_pkgs=(
    # system
    pacman-contrib # tools for pacman
    reflector      # ranks arch linux mirrors
    fwupd          # allows updating firmware

    # fonts
    ttf-jetbrains-mono-nerd
    noto-fonts
    noto-fonts-emoji
    ttf-liberation
    otf-font-awesome

    # sway
    sway
    brightnessctl
    kitty
    grim
    waybar
    libpulse
    mako
    playerctl
    polkit
    polkit-gnome
    sway-contrib
    swaybg
    swayidle
    swaylock
    rofi
    xdg-desktop-portal-gtk
    xdg-desktop-portal-wlr
    xorg-xwayland
    greetd-tuigreet
    pavucontrol
    gnome-themes-extra

    # gui
    firefox
    chromium
    wireshark-qt
    azote

    # code
    code
    bash-completion
    x11-ssh-askpass

    # thunar
    thunar
    catfish
    gvfs
    thunar-archive-plugin
    thunar-media-tags-plugin
    thunar-volman
    tumbler

    # xarchiver
    xarchiver
    7zip
    arj
    binutils
    bzip2
    gzip
    lhasa
    lrzip
    lz4
    lzip
    lzop
    tar
    arj
    unarj
    unrar
    unzip
    xdg-utils
    xz
    zip
    zstd

    # virt-manager
    virt-manager
    libvirt
    qemu-desktop
    edk2-ovmf
    dnsmasq
    iptables-nft

    # gparted
    gparted
    bcachefs-tools
    btrfs-progs
    dosfstools
    exfatprogs
    f2fs-tools
    gpart
    jfsutils
    mtools
    nilfs-utils
    ntfsprogs
    udftools
    xfsprogs
    xorg-xhost

    # neovim
    neovim
    python-pynvim
    wl-clipboard

    # tui
    vim
    lazygit
    lazydocker
    btop

    # devel packages
    base-devel
    autoconf-archive
    cmake
    ninja
    bear
    ccache
    valgrind
    gdb
    strace
    perf
    rustup

    # terminal utils
    bat
    less
    man-db
    man-pages
    fd
    fzf
    ripgrep
    stow
    curl
    wget
    zip
    unzip
    zoxide
    starship
    git-delta
    wl-clipboard
    fastfetch
    tree-sitter-cli
    bash-completion

    # lsp / formatters / linters
    clang
    cppcheck
    python-lsp-server
    ruff
    lua-language-server
    stylua
    shellcheck
    shfmt
    bash-language-server
  )

  local rust_pkgs=(rust-analyzer clippy)

  sudo pacman -S --needed "${pacman_pkgs[@]}"

  rustup default stable
  rustup component add "${rust_pkgs[@]}"
}

install_extra_devel_tools() {
  # install vcpkg
  local vcpkg_path="$HOME/vcpkg"
  if [[ ! -d "$vcpkg_path" ]]; then
    git clone https://github.com/microsoft/vcpkg.git "$vcpkg_path"
  fi
  (cd "$vcpkg_path" && ./bootstrap-vcpkg.sh -disableMetrics)
}

add_user_to_groups() {
  groups=(libvirt wireshark plugdev)
  for group in "${groups[@]}"; do
    sudo groupadd -f "$group"
    sudo usermod -aG "$group" "$USER"
  done
}

enable_daemons() {
  local timers=(fstrim paccache)
  local sockets=(virtlxcd virtqemud virtstoraged virtnetworkd)
  sudo systemctl enable --now "${sockets[@]/%/.socket}"
  sudo systemctl enable --now "${timers[@]/%/.timer}"
}

# Move an existing real file/dir out of the way (symlinks are left alone)
backup_path() {
  local target=$1
  if [[ -e $target && ! -L $target ]]; then
    mv "$target" "$target.bak.$timestamp"
  fi
}

stow_dots() {
  # Make backups
  for dot in bashrc gitconfig; do
    backup_path "$HOME/.$dot"
  done

  for dot in kitty nvim lazygit zed; do
    backup_path "$HOME/.config/$dot"
  done

  stow --target="$HOME" --dir="$cwd" --dotfiles modules
}

download_wallpapers() {
  local wallpapers=(
    "https://w.wallhaven.cc/full/0p/wallhaven-0pv959.jpg"
    "https://w.wallhaven.cc/full/8x/wallhaven-8xzxok.jpg"
  )
  wget -nc -P "$HOME/img" "${wallpapers[@]}"
}

main() {
  if ! command -v pacman >/dev/null; then
    echo "pacman not found"
    exit 1
  fi

  if [[ $EUID -eq 0 ]]; then
    echo "Run this as your normal user, not root (it uses sudo where needed)"
    exit 1
  fi

  local cwd timestamp

  cwd=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" >/dev/null && pwd)
  timestamp=$(date +%s)

  mkdir -p "$HOME/.config/"

  install_packages
  install_extra_devel_tools
  add_user_to_groups
  enable_daemons
  stow_dots
  download_wallpapers
}

main
