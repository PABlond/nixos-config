# Packages installed into the system profile, plus nixpkgs settings.
#
# Grouped by purpose. Desktop-specific tooling does not live here: the Sway
# session's pieces are in desktop-sway.nix and the i3 rescue session's in
# desktop-i3.nix, each next to the option that enables them.

{ pkgs, ... }:

{
  nixpkgs.config.allowUnfree = true;

  programs.firefox.enable = true;

  # Lets non-Nix binaries (AppImages, downloaded tools) run by providing them
  # a dynamic loader.
  programs.nix-ld.enable = true;

  environment.systemPackages = with pkgs; [
    # Core shell tooling
    vim
    wget
    curl
    git
    htop
    killall
    zip
    unzip
    fuse
    nmap

    # Terminal and editors
    alacritty
    vscode
    claude-code

    # Development toolchain
    # python312 without its docs: saves several hundred MB.
    (builtins.removeAttrs python312 [ "doc" ])
    uv
    gnumake
    gcc

    # Containers
    docker
    docker-compose

    # Browsers -- firefox comes from programs.firefox above.
    # brave is provided by overlays/brave.nix until nixpkgs 26.05 ships it
    # again.
    brave
    tor-browser

    # Media and creative
    ffmpeg
    vlc
    yt-dlp
    sox
    audacity
    inkscape
    gimp

    # Audio control
    pavucontrol
    alsa-utils

    # Keyring management. Needed when an app prompts to unlock the keyring:
    # that means the keyring's own password has diverged from the login
    # password, so PAM's automatic unlock cannot succeed. Open the "Login"
    # keyring here and set its password to the login one -- or to empty, which
    # removes the prompt at the cost of encryption at rest.
    seahorse

    # Office
    libreoffice

    # Desktop, theming and launcher
    # albert is kept, but Sway binds fuzzel to $mod+d: albert registers its
    # global hotkey through X11, so under Wayland it has to be triggered from
    # the compositor anyway (`albert toggle`).
    albert

    # WhiteSur icons are still the icon set, and apple-cursor the pointer;
    # both are applied from modules/home.nix. The GTK theme itself is now
    # Catppuccin Mocha there, so whitesur-gtk-theme is deliberately not
    # installed.
    whitesur-icon-theme
    apple-cursor

    # Gaming
    lutris

    # Network
    tailscale

    # Wi-Fi diagnostics. Added 2026-12-04 while tracking down VM lag that
    # turned out to be the adapter's power saving: `iw dev <if> get power_save`
    # and `iw dev <if> link` are what showed an excellent -32 dBm link with
    # zero retries sitting at 62 ms average latency. nmcli does not report
    # either of those.
    iw

    # Misc
    qbittorrent
    rpi-imager
  ];
}
