{
  config,
  lib,
  pkgs,
  inputs,
  hostname,
  ...
}: {
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/common
    ../../modules/nixos/desktop/niri
    ../../modules/nixos/llm/basalt
    # ../../modules/nixos/llm/llamacpp.nix # alternative to basalt (same port)
    ../../modules/nixos/llm/llm-agents.nix
    ../../modules/nixos/virtualisation/docker.nix
    # udev rule so adv360-status can read the keyboard without root
    inputs.adv360-zmk-config.nixosModules.default
  ];

  # Networking
  networking.hostName = hostname;

  # Keep RTC in local time for dual-booting with Windows, sync via NTP
  time.hardwareClockInLocalTime = true;
  services.timesyncd.enable = true;
  time.timeZone = lib.mkForce "America/Los_Angeles";

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  services.xserver.videoDrivers = ["nvidia"];
  hardware.graphics.enable = true;
  hardware.nvidia = {
    modesetting.enable = true;
    nvidiaSettings = true;
    open = true;
    package = config.boot.kernelPackages.nvidiaPackages.production;
  };

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "25.05"; # DO NOT CHANGE THIS DURING UPGRADE - Did you read the comment?
}
