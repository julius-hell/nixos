# Hermes Agent gateway (Telegram), migrated from the pigent install.
# Docs: https://hermes-agent.nousresearch.com/docs/getting-started/nix-setup
#
# Settings live here (config.yaml is managed by Nix; `hermes config set` is blocked).
# Runtime state (memories, skills, cron jobs, sessions) lives in /var/lib/hermes and is not in Nix.
{
  config,
  lib,
  pkgs,
  hermes-agent,
  ...
}:

let
  # Encrypted to the personal age key and hermix's SSH host key only (see .sops.yaml)
  sopsFile = ../../secrets/hermix.yaml;

  # Upstream's flake doesn't set a version (Hermes reports v0.0.0), so supply it from
  # hermes-version.json. Update Hermes with ./update-hermes.sh to keep both in step.
  hermesPackage = hermes-agent.packages.${pkgs.stdenv.hostPlatform.system}.default;
  release = lib.importJSON ./hermes-version.json;
in
{
  sops.secrets = {
    # KEY=value lines: ANTHROPIC_TOKEN, TELEGRAM_*, OP_SERVICE_ACCOUNT_TOKEN, API_SERVER_KEY
    hermes-env = { inherit sopsFile; };
    # auth.json with the OAuth logins (Anthropic, OpenAI Codex)
    hermes-auth = { inherit sopsFile; };
  };

  services.hermes-agent = {
    enable = true;
    package =
      if release.rev == hermes-agent.rev then
        hermesPackage.override { inherit (release) version distance; }
      else
        lib.warn "hermes-version.json is outdated, run hosts/hermix/update-hermes.sh --stamp-only" hermesPackage;
    # CLI on PATH, sharing HERMES_HOME (sessions, skills, cron) with the gateway service
    addToSystemPackages = true;
    environmentFiles = [ config.sops.secrets.hermes-env.path ];
    # Seeds auth.json on first deploy only; afterwards Hermes refreshes its tokens in place
    authFile = config.sops.secrets.hermes-auth.path;

    # 1Password CLI, used to resolve the op:// references below
    extraPackages = [ pkgs._1password-cli ];

    settings = {
      model = {
        provider = "anthropic";
        default = "claude-sonnet-5";
      };
      agent = {
        max_turns = 150;
        reasoning_effort = "medium";
      };
      platform_toolsets = {
        cli = [ "hermes-cli" ];
        telegram = [ "hermes-telegram" ];
      };
      group_sessions_per_user = true;
      terminal.lifetime_seconds = 300;
      code_execution = {
        timeout = 300;
        max_tool_calls = 50;
      };
      skills.creation_nudge_interval = 15;
      display = {
        streaming = true;
        cleanup_progress = false;
      };
      approvals.destructive_slash_confirm = false;
      command_allowlist = [ "script execution via -e/-c flag" ];
      # Secrets fetched from 1Password at runtime (OP_SERVICE_ACCOUNT_TOKEN in hermes-env)
      secrets.onepassword = {
        enabled = true;
        env = {
          HEALTH_API_KEY = "op://Agent/Health-Manager/password";
          HEALTH_URL = "op://Agent/Health-Manager/website";
          PF_USER = "op://Agent/Projectfacts/username";
          PF_PASS = "op://Agent/Projectfacts/password";
        };
      };
    };
  };
}
