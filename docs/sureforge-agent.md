# SureForge Agent setup

Say what you want changed. SureForge Agent (command: `sureforge`) asks the Claude Code or Codex you already have to write it in a separate copy of your project, runs your check, has a second AI session review it, and opens a pull request. The AI first reads your project to write a plan. Nothing is changed or published until you say yes to that plan, and you decide what gets merged.

This is a preview. Commands and file formats can change between versions.

## Before you start

- You need a Mac with Apple silicon and macOS 13.5 or later, Git, and [Claude Code](https://code.claude.com/docs/en/setup) or [Codex](https://developers.openai.com/codex/cli), signed in. With both, one writes and the other reviews.
- For a pull request, your project must be on GitHub, and the [GitHub CLI](https://cli.github.com) signed in (`gh auth login`).
- **There is no sandbox.** The AI tools and your check run as you, with your access to files and the network. A change to other files inside the work folder is noticed afterwards and stops the run; it is not prevented. The exception is folders that Git ignores for installed packages, build output and caches, such as `node_modules`: changes there are not noticed or reviewed, even though your check may use them. In a contract you write yourself, the same goes for everything under `mutable_paths`. Changes anywhere else on your Mac are not noticed at all.
- **The package is unsigned.** Homebrew checks that the download is the file this tap names. That does not prove who built it.
- **Your request is published in your project.** The GitHub issue holds it as you wrote it, with the plan, and the pull request holds it with the check command. Everyone who can read the project can read them. Put no passwords in either.
- **Claude Code settings managed by an organization** are not supported for writing. Use Codex: `--coder codex`.
- **It uses your AI plan:** at least one planning, one writing and one review session for each change.
- **Records stay on your Mac** under `~/.local/state/sureforge`. Everything the AI tools and your check print is kept there, without hiding secrets. `brew uninstall` does not remove this folder. If you set `XDG_STATE_HOME`, it goes there instead; `SUREFORGE_STATE_HOME` does the same and takes priority.

## Install

```sh
brew tap sureforgetech/tap
brew trust --tap sureforgetech/tap
brew install sureforgetech/tap/sureforge-agent
```

To upgrade later: `brew update && brew upgrade sureforge-agent`.

## Practice

This makes a small project and asks for a real change in it. It is not on GitHub, so no issue or pull request is opened:

```sh
mkdir sureforge-practice && cd sureforge-practice && git init -b main
echo 'export const greet = () => "Hello";' > greet.mjs
git add . && git -c user.name=Practice -c user.email=practice@example.com commit -m "Start"
sureforge start "Make greet take a name and return Hello, NAME" --check "grep -q name greet.mjs"
sureforge trace
```

`start` shows a plan and asks. `trace` shows what happened. To clean up, delete the folder. Its records stay in the state folder named above.

## Your own project

In your project's folder:

```sh
sureforge start "WHAT YOU WANT"
```

1. Your AI tool reads the project and writes a plan. This starts as soon as you run the command, before you say yes, and sends your request and what it reads to that tool's provider. The writing and review sessions do the same. You then see the plan: the files that may change, the check that must pass, who writes and who reviews. Nothing has changed yet.
2. You say yes. It opens a GitHub issue with your request and the plan, which everyone who can read the project's issues can read.
3. The AI writes the change, the check runs, and a second session reviews it. If it is not accepted, it tries to correct it at most twice.
4. It opens the pull request. Read it, and merge it when you are happy with it.

`sureforge trace` shows the whole story at any time, and says "unknown" for anything it cannot know.

| Option | Effect |
| --- | --- |
| `--check "npm test"` | The command that must pass, instead of the one it finds |
| `--ticket ABC-12` | Use your own ticket instead of a new GitHub issue |
| `--no-pr` | Keep the change in a separate folder on your Mac |
| `--coder`, `--reviewer` | `claude` or `codex` |
| `--yes` | Go ahead without the question. It still stops if the AI had to invent the check |

A pull request also needs a `git push` that works, and every commit in your current version must already be on GitHub's main branch. The plan says beforehand when no pull request can be opened, and why. Every message ends with what to do next. When you ask again after an issue was opened, add `--ticket LINK` with its link.

### Without a pull request

The change waits in the folder and on the branch that SureForge names, and is not committed yet. To keep it:

```sh
cd FOLDER && git add -A && git commit -m "What changed"
cd YOUR_PROJECT && git merge BRANCH
```

### When a project has many runs

SureForge keeps at most 64 run records for a project, and one change can use up to three. After that, new runs are refused, and the message gives the two commands that archive older ones: `sureforge reports export`, which copies the records you name into a new folder, and `sureforge reports reclaim`, which then takes the originals out of the active list (`sureforge reports restore` brings them back). One export takes at most 32 records, and `--destination` must be the full path of a folder that does not exist yet. The records are under `~/.local/state/sureforge/repositories`, one folder for each project. For `--state`, give the project's `supervised` folder. Each file in its `runs` folder is one record, and its name without `.json` is the ID.

## More control: your own contract and scripts

`sureforge start` writes a work contract and uses the scripts in the package. You can write both yourself, for example to use another AI tool. SureForge then stops after the review, and you commit and merge.

### Practice run without an AI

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

### Your own commands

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

### After a run

Read the change and the report before you commit. `sureforge reports explain REPORT_PATH` explains a report; the run prints its path. An approval is only the reviewer's opinion.

## Help

Open an issue in [this tap](https://github.com/SureForgeTech/homebrew-tap/issues). Report a security problem privately: open this tap's Security tab and choose **Report a vulnerability**.
