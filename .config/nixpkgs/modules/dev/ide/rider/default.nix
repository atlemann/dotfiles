{ config, lib, pkgs, ... }:
with lib;

let
  cfg = config.dev.ide.rider;
  user = config.attributes.mainUser.name;
in
  {
    options = {
      dev.ide.rider = {
        enable = mkOption {
          type = types.bool;
          default = false;
          description = "Whether to install Jet-brains Rider";
        };
      };
    };

    config = mkMerge [
      (mkIf cfg.enable {
        # CVE-2026-111497, CVE-2026-114938: https://github.com/NixOS/nixpkgs/issues/590447
        # Pinned to the exact version so a bump makes us look again.
        ext.nix.core.permittedInsecurePackages = [ "rider-2026.2.4" ];

        home-manager.users."${user}" = {
          home.packages = with pkgs; [
            # realpath `which copilot-agent` and symlink in ~/.local/share/JetBrains/Rider2023.1/github-copilot-intellij/copilot-agent/bin
            github-copilot-intellij-agent
            jetbrains.rider
          ];
        };
      })
    ];
  }
