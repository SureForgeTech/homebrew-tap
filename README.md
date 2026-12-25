# SureForgeTech Homebrew tap

Install SureForge tools with [Homebrew](https://brew.sh) on macOS. Run
`brew update` first. Homebrew 5.1.11 or newer reads the app requirements
as minimum macOS versions. Older releases may reject compatible Macs.

Once per Mac, tap and trust it (Homebrew asks you to trust any tap that is not one of its own):

```sh
brew tap sureforgetech/tap
brew trust --tap sureforgetech/tap
```

Then install any of the tools below:

```sh
brew install sureforgetech/tap/<name>
```

### Installation Examples

To install the `sureforge-cfr` command-line tool:
```sh
brew install sureforgetech/tap/sureforge-cfr
```
Verify installation:
```sh
brew list --formula --versions sureforge-cfr
```

To install the `sureforge-capture` application:
```sh
brew install --cask sureforgetech/tap/sureforge-capture
```
Verify installation:
```sh
brew list --cask --versions sureforge-capture
```

| Name | What it is | Kind |
| --- | --- | --- |
| `sureforge-capture` | SureForge Capture (BugNarrator): narrate macOS testing sessions and turn them into bug reports | App (Apple silicon, macOS 14+) |
| `sureforge-terminal` | SureForge Terminal: local-first SSH client with sessions, SFTP, snippets and port forwards | App (Apple silicon, macOS 13+) |
| `sureforge-sandbox` | SureForge Sandbox: workspace for AI agents, sealed off from your Mac, with limited GitHub access (command: `oss-lane`). Read the [setup guide](docs/sureforge-sandbox.md) first | Command-line tool (Apple silicon; installs Lima, uv and the GitHub CLI automatically) |
| `sureforge-agent` | SureForge Agent (preview): say what you want changed, and Claude Code or Codex writes it, your check runs and a second AI session reviews it before a pull request opens (command: `sureforge`). Read the [setup guide](docs/sureforge-agent.md) first | Command-line tool (Apple silicon, macOS 13.5+; includes its own copy of Node.js) |
| `sureforge-cfr` | Self-hosted Code of Federal Regulations index (all active titles) with an MCP server and HTTP API (command: `cfr-free`) | Command-line tool (needs Node.js, installed automatically) |

The apps are signed with the ABD Enterprises, Inc. Apple Developer ID and notarized by Apple. Each entry installs the
release pinned in this tap, which can trail a project's newest release until the tap is updated.

## Reporting problems

Open an issue in the project's own repository (linked from `brew info <name>`). If `brew info`
links to this tap instead, open the issue here. For an install problem
with this tap, open an issue here. Security problems: see the
[security policy](https://github.com/SureForgeTech/.github/blob/main/SECURITY.md).

## License

The tap's own files are licensed under Apache-2.0. Each project keeps its own licence.
