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
            # The upstream dependency hash does not match this revision with our nixpkgs.
            # Drop this workaround when updating OpenCode.
            (final: prev: {
              opencode =
                if prev.opencode.version == "2.2.7+3d308ea" then
                  prev.opencode.override {
                    node_modules = prev.opencode.node_modules.override {
                      hash = "sha256-d+WXBzkU1bZnWB+Ws1a2X/PXBZPW/DXQwTAxMWim0jE=";
                    };
                  }
                else
                  prev.opencode;
              opencode-desktop =
                let
                  desktop = prev.opencode-desktop.override { opencode = final.opencode; };
                in
                if prev.opencode.version == "2.2.7+3d308ea" then
                  desktop.overrideAttrs (old: {
                    postPatch = old.postPatch + ''
                      substituteInPlace packages/desktop/script/build.ts \
                        --replace-fail 'const cli = path.resolve(dir, "../cli/dist")' \
                                       'const cli = process.env.OPENCODE_CLI_DIST ?? path.resolve(dir, "../cli/dist")'
                    '';
                  })
                else
                  desktop;
            })
          ];
        }
      ];
    in
    {
      nixosConfigurations = {
        nixos = mkHost "nixos" [ ];
        hermix = mkHost "hermix" [ hermes-agent.nixosModules.default ];
      };
    };
}
