{ ... }:

let
  # Personal instructions for every agent on every machine.
  instructions = ../agents/instructions.md;
in
{
  home.file = {
    ".codex/AGENTS.md".source = instructions;
    ".claude/CLAUDE.md".source = instructions;
    # T3's LedgiFi Claude provider runs with its own config directory.
    ".claude-t3/ledgifi/CLAUDE.md".source = instructions;
  };
}
