# Development tools

Home Manager provides runtimes, shell integration and `dev-doctor`. Install
the following separately so updates follow the tools' release cycles.
Activation does not run their installers.

| Tool | Setup |
| --- | --- |
| [Codex](https://developers.openai.com/codex/cli/) | Use the standalone installer from `https://chatgpt.com/codex/install.sh`. |
| [Claude Code](https://code.claude.com/docs/en/setup) | Use the native installer. Keep client profiles separate. |
| [Sentry](https://cli.sentry.dev/) | Use the standalone installer. Open a new interactive Zsh for completions. |
| [agent-browser](https://agent-browser.dev/) | Run `bun add --global agent-browser`. Install the managed browser with `agent-browser install` on WSL and macOS. |

For the headless lab profile, install Google Chrome Stable through Google's
official Ubuntu package. Its system path matches Ubuntu's Chrome AppArmor
profile. The profile sets `AGENT_BROWSER_EXECUTABLE_PATH` for new shells.
Keep sandboxing enabled. A desktop application that does not inherit the
shell environment may need the same path in its own browser settings.

Check `which -a codex` before migrating. Verify the standalone executable
by absolute path and check the desktop client's launch configuration
before removing a superseded Bun install with `bun remove --global @openai/codex`.
Verify the selected binary again in a fresh shell and desktop session.

## Verification and recovery

Run `dev-doctor` from a fresh shell. It checks local tools, configuration syntax
and shared skill links. It does not authenticate or launch a browser. Verify
a real launch separately in a disposable agent-browser session by opening
`chrome://sandbox/` and checking for active namespaces and Seccomp on Linux.
Close the test session. Recording additionally needs FFmpeg.

Before switching, note the previous generation in `home-manager generations`
and back up writable Codex and Claude Code settings privately. Stop active writers first.
Home Manager merges the declared preferences on each switch. Other values
survive, but TOML formatting and comments can change. To undo a switch,
activate the previous generation and restore the affected settings separately.
Removing a declaration alone leaves its last value in the writable file.
