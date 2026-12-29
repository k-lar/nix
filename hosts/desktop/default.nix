{ lib, inputs, pkgs, ... }:

let
  # The 4.x Maxwell implementation fixes battery query timing on the dongle.
  maxwellControl = inputs.unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.headsetcontrol;
in
{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
    ./other-disks.nix

    ../../modules/shared/fonts.nix
    ../../modules/shared/gtk.nix

    ../../modules/linux/audio.nix
    ../../modules/linux/bluetooth.nix
    ../../modules/linux/locale.nix
    ../../modules/linux/shell.nix
    ../../modules/linux/hyprland.nix
    ../../modules/linux/flatpak.nix
    ../../modules/linux/keyd.nix
    ../../modules/linux/nix-ld.nix
    ../../modules/linux/networking.nix
    ../../modules/linux/nix-settings.nix
    ../../modules/linux/steam.nix
    ../../modules/linux/zram.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelParams = [
    "amdgpu.user_queue=0"
    "amdgpu.vm_update_mode=3"
  ];

  networking.hostName = "klar-pc";

  users.users.klar = {
    isNormalUser = true;
    extraGroups = [ "networkmanager" "wheel" "docker" "keyd" "input" ];
  };

  security.polkit.enable = true;
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    STEAM_EXTRA_COMPAT_TOOLS_PATHS = "/home/klar/.steam/compatibilitytools.d";
  };

  hardware.i2c.enable = true;
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    };

  services.xserver.videoDrivers = [ "amdgpu" ];

  security.wrappers.gsr-kms-server = {
    owner = "root";
    group = "root";
    capabilities = "cap_sys_admin+ep";
    source = "${pkgs.gpu-screen-recorder}/bin/gsr-kms-server";
  };

  virtualisation.docker.enable = true;

  # Logitech G29 wheel support
  hardware.new-lg4ff.enable = true;
  services.udev.packages = [
    pkgs.oversteer
    maxwellControl
    # Keychron V1: allow the active user to configure VIA on USB interface 01.
    # Match the USB device and interface separately, since they are different parents.
    (pkgs.writeTextDir "lib/udev/rules.d/70-keychron-via.rules" ''
      SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3434", ATTRS{idProduct}=="0313", ENV{.KEYCHRON_V1}="1"
      ENV{.KEYCHRON_V1}=="1", ATTRS{bInterfaceNumber}=="01", TAG+="uaccess"
    '')
    (pkgs.writeTextDir "lib/udev/rules.d/70-superlight.rules" ''
      SUBSYSTEM=="hidraw", ATTRS{idVendor}=="046d", ATTRS{idProduct}=="c54d|c09b", ENV{.SUPERLIGHT}="1"
      ENV{.SUPERLIGHT}=="1", ATTRS{bInterfaceClass}=="03", ATTRS{bInterfaceProtocol}=="00", TAG+="uaccess"
    '')
  ];
  environment.systemPackages = with pkgs; [
    via
    maxwellControl
    oversteer
    gpu-screen-recorder
  ];

  home-manager = {
    extraSpecialArgs = { inherit inputs; };
    # Keep each displaced file beside the original, including across rebuilds.
    backupCommand = toString (pkgs.writeShellScript "home-manager-numbered-backup" ''
      set -eu
      file=$1
      n=1
      while [[ -e "$file.bak$n" || -L "$file.bak$n" ]]; do
        n=$((n + 1))
      done
      exec ${pkgs.coreutils}/bin/mv -T --update=none-fail -- "$file" "$file.bak$n"
    '');
    useGlobalPkgs = true;
    useUserPackages = true;
    users.klar = {
      imports = [ ../../home/linux.nix ];
    };
  };

  system.stateVersion = "26.05";
}
