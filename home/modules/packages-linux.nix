{ pkgs, inputs, ... }:

let
  unstable = inputs.unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  waves = pkgs.appimageTools.wrapType2 rec {
    pname = "waves";
    version = "0.2.13";
    src = pkgs.fetchurl {
      url = "https://github.com/iamprivacy/Waves/releases/download/v${version}/waves_linux-x64.AppImage";
      hash = "sha256-0IDWPCoxc+7oiDKWOWqXCJcloMujwu4mlMKjNmNXZ2g=";
    };
    extraPkgs = p: [ p.icu p.libunwind p.ffmpeg ];
  };
in
{
  xdg.desktopEntries.waves = {
    name = "Waves";
    exec = "${waves}/bin/waves";
    icon = "multimedia-player";
    categories = [ "AudioVideo" "Audio" "Music" ];
  };

  home.packages = with pkgs; [
    waves
    awww
    btop
    gdu
    rofi
    foot
    kitty
    thunar
    ddcutil
    chromium
    dconf-editor
    nicotine-plus
    unstable.orca-slicer
    onlyoffice-desktopeditors
    pwvucontrol
    kid3-qt
    flac
    ffmpeg
    gapless
    crosspipe
    qemu
    virt-viewer
    virt-manager
    file-roller
    docker
    docker-compose
    docker-buildx
    lazydocker
    easyeffects
    feishin
    unstable.codex

    hyprlock
    hypridle
    hyprpicker

    wl-clipboard
    cliphist

    gopls
    rustup
    grim
    slurp
    thunar
    satty
    sone
    inkscape

    networkmanagerapplet
    brightnessctl
    qbittorrent
    mpv
    yt-dlp
    loupe
    cloc

    zathura
  ];
}
