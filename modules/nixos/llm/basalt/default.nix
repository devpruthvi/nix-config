{
  config,
  lib,
  pkgs,
  userConfig,
  ...
}: let
  basalt = pkgs.callPackage ./package.nix {};

  # Fetch: hf download jesdga/Qwen4-35B-A3B-Basalt Qwen4-35B-A3B-NVFP4.basalt --local-dir ~/.local/share/basalt
  model = "${config.users.users.${userConfig.name}.home}/.local/share/basalt/Qwen4-35B-A3B-NVFP4.basalt";
in {
  environment.systemPackages = [basalt];

  systemd.services.basalt = {
    description = "Basalt LLM server";
    wantedBy = ["multi-user.target"];
    after = ["network.target"];
    unitConfig.ConditionPathExists = model;
    path = [config.hardware.nvidia.package.bin]; # nvidia-smi

    serviceConfig = {
      User = userConfig.name; # model and engine cache live in $HOME
      ExecStart = lib.escapeShellArgs [
        (lib.getExe basalt)
        "serve"
        model
        "--python"
        "${basalt.python}/bin/python3"
        "--alias"
        "local-qwen" # stable model id for clients
        "--host"
        "127.0.0.1"
        "--port"
        "8080"
        "--kv"
        "int8"
        "--max-context"
        "262144"
        "--vram-reserve-mib"
        "2048" # loads before the desktop, so this must cover all GUI apps
        "--prefill"
        "16384" # as fast as auto here, with ~5GB more RAM free
      ];
      Restart = "on-failure";
      RestartSec = 10;
      LimitMEMLOCK = "infinity"; # pinned host memory for offloaded experts
    };
  };
}
