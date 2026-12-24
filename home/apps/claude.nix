{
  config,
  lib,
  pkgs,
  ...
}:

let
  # programs.claude-code manages a single config directory. T3's LedgiFi
  # Claude provider runs with its own, so merge into both here.
  configDirs = [
    ".claude"
    ".claude-t3/ledgifi"
  ];
  settings = (pkgs.formats.json { }).generate "claude-settings.json" {
    # Claude Code deletes session history after 30 days by default.
    cleanupPeriodDays = 190;
  };
in
{
  home.activation.claudeSettings = lib.hm.dag.entryAfter [ "linkGeneration" ] (
    lib.concatMapStringsSep "\n" (
      dir:
      lib.hm.generators.mkImpureConfigMerger {
        inherit pkgs;
        format = "json";
        empty = "{}";
        jqOperation = "$dynamic * $static";
        path = "${config.home.homeDirectory}/${dir}/settings.json";
        staticSettings = settings;
        mode = "600";
      }
    ) configDirs
  );
}
