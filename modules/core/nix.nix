{ pkgs, ... }:

{
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Cap local builds at 2 jobs x 8 threads and run them at idle priority,
  # so compiling a big package from source can't freeze the desktop.
  nix.settings.max-jobs = 2;
  nix.settings.cores = 8;
  nix.daemonCPUSchedPolicy = "idle";
  nix.daemonIOSchedClass = "idle";

  nixpkgs.config.allowUnfree = true;

  # Work around missing zstd build dependencies in the pinned nixpkgs fnm package.
  nixpkgs.overlays = [
    (final: prev: {
      fnm = prev.fnm.overrideAttrs (old: {
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ final.pkg-config ];
        buildInputs = (old.buildInputs or [ ]) ++ [ final.zstd ];
      });
    })
  ];

  environment.shellAliases = {
    rebuild = ''find "$HOME/projects/nixos-config" -type f -name '*.nix' -exec ${pkgs.nixfmt}/bin/nixfmt {} + && sudo nixos-rebuild switch --flake "$HOME/projects/nixos-config#$(hostname)"'';
  };
}
