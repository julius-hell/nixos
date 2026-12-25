{
  description = "My NixOS config";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # Stable channel for individual packages that are broken on unstable
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-26.05";
    # Encrypted secrets (secrets/secrets.yaml), decrypted at activation
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # CurseForge AppImage, exposed as pkgs.curseforge via its overlay
    curseforge = {
      url = "github:spitfire05/curseforge-appimage-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # OpenCode CLI and desktop from the upstream development branch
    opencode = {
      url = "github:anomalyco/opencode";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Local voice dictation app and its NixOS module
    hex = {
      url = "github:anomalyco/hex";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Hermes Agent and its NixOS module (used on hermix). Keeps its own nixpkgs pin,
    # since upstream supports the flake only best-effort against that pin.
    hermes-agent.url = "github:NousResearch/hermes-agent";
    # Declarative Flatpak installs (services.flatpak.packages)
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
    # macOS system configuration (julius-mbp). Gets its own Nixpkgs: nix-darwin master must match the
    # Nixpkgs release, and nixpkgs-unstable only advances once the darwin binaries are cached.
    nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-stable,
      sops-nix,
      curseforge,
      opencode,
      hex,
      hermes-agent,
      nix-flatpak,
      nix-darwin,
      ...
    }:
    let
      system = "x86_64-linux";

      # Build a NixOS system from ./hosts/<name>, the modules shared by every host and host-specific extras
      mkHost =
        name: extraModules:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit hermes-agent;
            pkgs-stable = nixpkgs-stable.legacyPackages.${system};
          };
          modules = [ ./hosts/${name} ] ++ sharedModules ++ extraModules;
        };

      sharedModules = [
        sops-nix.nixosModules.sops
        hex.nixosModules.hex
        {
          nixpkgs.overlays = [
            curseforge.overlays.default
            opencode.overlays.default
            # Upstream bumped the rune crate in packages/desktop/Cargo.lock without adding its
            # hash to nix/hashes.json, so the desktop build falls back to a fake hash.
            # Drop this once upstream's hashes.json covers rune#d2d41c9.
            (final: prev: {
              opencode-desktop = prev.opencode-desktop.override {
                desktopHashes =
                  nixpkgs.lib.recursiveUpdate (nixpkgs.lib.importJSON "${opencode}/nix/hashes.json").desktop
                    {
                      cargoGit."https://github.com/anomalyco/rune#d2d41c9504aca070b004753e93b6da496c8ed155" =
                        "sha256-yMB8o+bAoelgTWytzFSAsG1vNpZBGVpPa3CXd9NJByQ=";
                    };
              };
            })
          ];
        }
      ];
    in
    {
      nixosConfigurations = {
        nixos = mkHost "nixos" [ nix-flatpak.nixosModules.nix-flatpak ];
        hermix = mkHost "hermix" [ hermes-agent.nixosModules.default ];
      };

      darwinConfigurations = {
        julius-mbp = nix-darwin.lib.darwinSystem {
          modules = [ ./hosts/julius-mbp ];
        };
      };
    };
}
