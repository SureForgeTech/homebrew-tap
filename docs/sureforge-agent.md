# SureForge Agent setup

SureForge Agent (command: `sureforge`) runs one coding task at a time under a written contract. It starts your coder, runs your check, then asks a separate reviewer for a verdict. It stops there: you decide what to commit and merge.

This is a preview. Commands and file formats can change between versions.

## Before you start

- **There is no sandbox.** The coder, check and reviewer run as you, with your access to files and the network. Use only commands you trust. A change to other files inside the worktree is detected afterwards, except under `mutable_paths` (below); it is not prevented or undone. Changes anywhere else on your Mac are not noticed at all.
- **Bring your own coder and reviewer.** The package has no AI model, no sign-in and no example commands. You write two small scripts that call the tools you already use.
- **Reports stay on your Mac.** Everything your commands print is kept under `~/.local/state/sureforge`, without hiding secrets. Do not print passwords, keys or private prompts. `brew uninstall` does not remove this folder. If you set `XDG_STATE_HOME`, reports go there instead; `SUREFORGE_STATE_HOME` does the same and takes priority.
- **At most 64 reports are kept for a repository.** After that, new runs are refused until you archive old ones. `sureforge doctor --contract contract.json` shows how many you have and the commands to use. For `--state`, give the `supervised` folder that contains the report's `runs` folder.
- You need an Apple silicon Mac with macOS 13.5 or later, and Git.

## Install

```sh
brew tap sureforgetech/tap
brew trust --tap sureforgetech/tap
brew install sureforgetech/tap/sureforge-agent
sureforge doctor
```

## Practice run

This run uses stand-in scripts and no AI, so you can see each step. The stand-in reviewer approves everything. Never use it for real work.

```sh
mkdir ~/sureforge-demo && cd ~/sureforge-demo
git init -b main project
git -C project -c user.name=demo -c user.email=demo@example.com commit --allow-empty -m "Start"
git -C project worktree add -b demo ../work

cat > coder.sh <<'EOF'
#!/bin/bash
set -eu
echo hello > greeting.txt
EOF

cat > reviewer.sh <<'EOF'
#!/bin/bash
set -eu
digest=$(shasum -a 256 "$SUREFORGE_REVIEW_INPUT_PATH" | cut -d' ' -f1)
printf '{"schema_version":"sureforge.supervised-review.v2","decision":"approved","reviewer":"reviewer","review_input_sha256":"%s","findings":[]}\n' "$digest"
EOF

chmod +x coder.sh reviewer.sh

sureforge contract --workspace "$PWD/work" --ticket DEMO-1 \
  --objective "Add a greeting file" --scope greeting.txt \
  --coder "$PWD/coder.sh" --reviewer "$PWD/reviewer.sh" \
  --check "test -s greeting.txt" --out "$PWD/contract.json"
```

Read `contract.json`, then try it without running anything, and then for real:

```sh
sureforge run --contract contract.json --dry-run
sureforge run --contract contract.json --yes
```

The run ends with `awaiting human merge`. The new file is in `work`, not committed. To repeat the two `run` commands, first remove the new file (`rm work/greeting.txt`). For real work, commit or remove the changes first: the worktree must be clean.

## Your own commands

The workspace must be a linked Git worktree (`git worktree add`) with no uncommitted changes, on a branch that is not `main` or `master`.

Both scripts receive these variables:

| Variable | Meaning |
| --- | --- |
| `SUREFORGE_TICKET` | The ticket in the contract |
| `SUREFORGE_OBJECTIVE` | The task in the contract |
| `SUREFORGE_SCOPE` | The files that may change, as a JSON list |
| `SUREFORGE_MUTABLE_PATHS` | Paths that are not inspected, as a JSON list |
| `SUREFORGE_BASE_HEAD` | The commit the run started from |

`PATH` and `TMPDIR` are always passed. Most others, including `HOME`, are left out unless you name them. Most AI tools need `HOME` and `USER` to find their sign-in, so add this block at the top level of `contract.json`, with the names each step needs:

```json
"environment": {
  "schema_version": "sureforge.environment-policy.v1",
  "implementation": ["HOME", "USER"],
  "validation": [],
  "review": ["HOME", "USER"]
}
```

Each step is stopped after 10 minutes. To allow more, set `timeout_ms` in `contract.json` (at most 1800000, which is 30 minutes).

**The coder** starts in the worktree. It must change only files in the scope, and must not commit, switch branches or stash. Exit 0 when it finishes.

**The reviewer** starts in an empty folder. It also receives:

- `SUREFORGE_REVIEW_INPUT_PATH`: a JSON file with the exact change to review. Each item in `entries` has the file's `path`, its old content (`base`) and its new content (`candidate`). The contents are base64-encoded, so decode them before you show them to a reviewer.
- `SUREFORGE_WORKSPACE_PATH`: the worktree, if it needs to read more.

It prints one JSON object and nothing else. Send other messages to standard error.

| Field | Value |
| --- | --- |
| `schema_version` | `sureforge.supervised-review.v2` |
| `decision` | `approved`, `changes_requested` or `inconclusive` |
| `reviewer` | The reviewer's `id` in the contract (`reviewer` by default) |
| `review_input_sha256` | SHA-256 of the review input file, in lowercase |
| `findings` | A list of texts; empty when approved |

Use a different tool or a fresh session for the review, so that the coder does not judge its own work.

Changes under `mutable_paths` in the contract are not reviewed. Keep only caches there.

## After a run

Read the change and the report before you commit. `sureforge reports explain REPORT_PATH` explains a report; the run prints its path. An approval is only the reviewer's opinion. `sureforge deliver` can commit, push and open a GitHub pull request, but this guide does not cover it yet.

## Help

Open an issue in [this tap](https://github.com/SureForgeTech/homebrew-tap/issues). Report a security problem privately: open this tap's Security tab and choose **Report a vulnerability**.
