# Development tooling: editors, git, language runtimes, containers and cloud CLIs
{ pkgs, pkgs-stable, ... }:

{
  programs.git = {
    enable = true;
    # A list keeps the section order: the work includeIf must come after the default user to override it
    config = [
      {
        user = {
          name = "Julius Hell";
          email = "mail@jhell.dev";
        };
      }
      {
        advice.defaultBranchName = false;
        core.pager = "delta";
        interactive.diffFilter = "delta --color-only";
        delta = {
          navigate = true;
          dark = true;
          line-numbers = true;
        };
        merge.conflictstyle = "zdiff3";
      }
      # Work repos commit with the work address
      {
        includeIf."gitdir:/home/julius/projects/slenderiser/".path =
          "${pkgs.writeText "gitconfig-slenderiser" ''
            [user]
            	email = j.hell@slenderiser.de
          ''}";
      }
      # Git Credential Manager, storing credentials in the Secret Service keyring (see security/keyring.nix)
      {
        credential = {
          helper = "${pkgs.git-credential-manager}/bin/git-credential-manager";
          credentialStore = "secretservice";
          # Azure Repos: use Entra ID OAuth tokens (silently refreshed via the MSAL cache) instead of
          # GCM-generated PATs, which get erased on the first 401 and then force a browser re-login
          azreposCredentialType = "oauth";
          # Pass the repo path to GCM so it can tell the Azure DevOps org on `store` as well as `get`
          # (normally set by `git-credential-manager configure`, which never runs on NixOS)
          "https://dev.azure.com".useHttpPath = true;
        };
      }
    ];
  };

  # Fallback Node LTS (pkgs.nodejs, currently 24); projects pin their own via dev shells.
  # Global npm installs go to ~/.local (bins in ~/.local/bin, which is added to PATH).
  programs.npm = {
    enable = true;
    npmrc = ''
      prefix = ''${HOME}/.local
    '';
  };
  environment.localBinInPath = true;

  # fnm: switch Node versions per project (.nvmrc / .node-version) on cd
  programs.zsh.interactiveShellInit = ''
    eval "$(${pkgs.fnm}/bin/fnm env --use-on-cd --shell zsh)"
  '';

  # Run unpatched prebuilt binaries (npm deps like esbuild/playwright, nvm-style downloads)
  programs.nix-ld.enable = true;

  # Per-project dev shells: auto-load `use flake` from .envrc (nix-direnv included)
  programs.direnv.enable = true;

  # Java on PATH plus JAVA_HOME; the Firebase emulators are JVM-based and need JDK 21+
  programs.java = {
    enable = true;
    package = pkgs.jdk21_headless;
  };

  # Docker daemon (incl. compose plugin); the "docker" group allows use without sudo
  virtualisation.docker.enable = true;

  environment.systemPackages = with pkgs; [
    # Editors and AI agents
    claude-code
    opencode
    opencode-desktop
    zed-editor

    delta # git-delta diff viewer
    lazygit
    gh # GitHub CLI

    fnm # Node version manager (use-on-cd hook above)
    pnpm
    gnumake
    gcc

    python3 # also needed by the herdr-lazygit plugin
    dotnet-sdk_10

    # Kubernetes and cloud
    kubectl
    kubelogin # Azure AKS auth plugin for kubectl
    freelens-bin
    awscli2
    firebase-tools
    # Package the Azure DevOps extension into the CLI instead of installing it imperatively.
    (pkgs-stable.azure-cli.withExtensions [ pkgs-stable.azure-cli.extensions.azure-devops ])
    terraform # unfree (BSL), allowed in core/nix.nix

    bruno # API client

    # Databases
    datagrip # unfree, allowed in core/nix.nix
    # PostgreSQL client tools only (no server binaries like postgres/initdb/pg_ctl on PATH)
    (runCommand "postgresql-client-${postgresql.version}" { } ''
      mkdir -p $out/bin
      for b in psql pg_dump pg_dumpall pg_restore pg_isready; do
        ln -s ${postgresql}/bin/$b $out/bin/$b
      done
    '')
  ];
}
