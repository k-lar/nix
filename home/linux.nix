{ lib, pkgs, inputs, ... }:

{
  imports = [
    ./common.nix
    inputs.noctalia.homeModules.default
    ./modules/cursor.nix
    ./modules/python-user-venv.nix
    ./modules/packages-linux.nix
    ./modules/packages-gaming.nix
    ./modules/dotfiles-linux.nix
    ./modules/wallpapers.nix
  ];

  home.homeDirectory = "/home/klar";

  xdg.userDirs.enable = true;
  xdg.userDirs.createDirectories = true;

  xdg.terminal-exec = {
    enable = true;
    settings = {
      default = [ "foot.desktop" ];
    };
  };

  home.packages =
    [ pkgs.kdePackages.breeze-icons ]
    ++ lib.optionals (pkgs ? kvantum) [ pkgs.kvantum ]
    ++ lib.optionals (pkgs ? kdePackages && pkgs.kdePackages ? qtstyleplugin-kvantum) [
      pkgs.kdePackages.qtstyleplugin-kvantum
    ]
    ++ lib.optionals (pkgs ? libsForQt5 && pkgs.libsForQt5 ? qtstyleplugin-kvantum) [
      pkgs.libsForQt5.qtstyleplugin-kvantum
    ]
    ++ lib.optionals (pkgs ? qt6Packages && pkgs.qt6Packages ? qtstyleplugin-kvantum) [
      pkgs.qt6Packages.qtstyleplugin-kvantum
    ];

  gtk = {
    enable = true;
    theme = {
      name = "gruvbox-dark-gtk";
      package = pkgs.gruvbox-gtk-theme;
    };
    iconTheme = {
      name = "gruvbox-dark-icons-gtk";
      package = pkgs.gruvbox-dark-icons-gtk;
    };
    gtk2.extraConfig = ''
      gtk-theme-name = "gruvbox-dark-gtk";
      gtk-application-prefer-dark-theme = 1
    '';
    gtk3.extraConfig = {
      gtk-theme-name = "gruvbox-dark-gtk";
      gtk-application-prefer-dark-theme = 1;
    };
    gtk4.extraConfig = {
      gtk-theme-name = "gruvbox-dark-gtk";
      gtk-application-prefer-dark-theme = 1;
    };
  };

  qt = {
    enable = true;
    platformTheme.name = "qtct";
    qt6ctSettings.Appearance.icon_theme = "breeze";
    style.name = "kvantum";
  };

  xdg.configFile."Kvantum/kvantum.kvconfig".text = ''
    [General]
    theme=Gruvbox-Dark
  '';

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      gtk-theme = "gruvbox-dark-gtk";
      icon-theme = "gruvbox-dark-icons-gtk";
      color-scheme = "prefer-dark";
    };
  };

  home.sessionVariables = {
    XDG_TERMINAL_EMULATOR = "foot";
    CHROMIUM_FLAGS = "--enable-features=Vulkan --enable-unsafe-webgpu --ozone-platform-hint=auto";
  };

  programs.noctalia = {
    enable = true;
    package = let
      noctalia = inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default;
    in pkgs.symlinkJoin {
      name = "${noctalia.name}-wrapped";
      paths = [ noctalia ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram "$out/bin/noctalia" --unset LD_LIBRARY_PATH
      '';
      inherit (noctalia) meta;
    };
    settings = {
      plugins.auto_update = "all";
      plugins.source = [
        {
          name = "official";
          kind = "git";
          location = "https://github.com/noctalia-dev/official-plugins";
          enabled = true;
        }
        {
          name = "community";
          kind = "git";
          location = "https://github.com/noctalia-dev/community-plugins";
          enabled = true;
        }
        {
          name = "klar-maxwell";
          kind = "git";
          location = "https://git.k-lar.net/klar/audeze-noctalia-status.git";
          enabled = true;
        }
        {
          name = "klar-superlight";
          kind = "git";
          location = "https://git.k-lar.net/klar/logitech-noctalia-status.git";
          enabled = true;
        }
      ];
      plugins.enabled = [
        "noctalia/screen_recorder"
        "yuuto/calculator"
        "klar/maxwell"
        "klar/superlight"
      ];
    };
  };

  services.udiskie.enable = true;
}
