# SureForge Sandbox

SureForge Sandbox 0.4.0 is for Apple silicon Macs.

## What Sandbox separates, and what it does not

Sandbox keeps AI agents away from your Mac, your files and your own GitHub sign-in. It does not keep your admitted repositories apart from each other.

- All chats, for all admitted repositories, run as one user in one VM and share one workspace folder.
- One GitHub token covers every admitted repository. It can push branches and write pull requests and issues on all of them. It cannot change workflows or reach repositories you did not admit.
- Anything that runs in the VM can read the model provider sign-ins and keys stored there, and could send them out through a site you allow.
- Programs and files left by one session stay. `oss-lane stop` followed by `oss-lane start` ends leftover programs; it does not remove files.

Admit only repositories you would trust together. A repository you do not trust could affect the others.

`oss-lane ask` gives an answer without using the GitHub token. In 0.4.0 it runs as the same user as the workspace, so do not rely on its answers in a VM that has run an untrusted session. Restarting the VM lowers this risk but does not remove it.

## Install

```sh
brew tap sureforgetech/tap
brew trust --tap sureforgetech/tap
brew install sureforgetech/tap/sureforge-sandbox
oss-lane setup
```

Homebrew only unpacks files. `oss-lane setup` shows its plan, asks for your password once, and then:

- installs root-owned programs in `/Library/SureForge/Sandbox`
- adds background services, firewall rules and one sudo rule
- creates a hidden `oss-lane` account and a proxy account
- makes your home folder private to you
- adds one update job

## New installs

You need a Mac administrator account, and a GitHub account that administers the repositories you choose.

1. Sign in to GitHub on the Mac with `gh auth login`, using that account. Sandbox uses this sign-in to check each repository before it lets agents use it. Without it, no repository is accepted.
2. Create your own GitHub App with no webhooks. Give it Contents, Pull requests and Issues write, Metadata read, and organization Self-hosted runners read-only. Give it no Workflows or Administration permission.
3. Install the app only on the public repositories you choose.
4. Run `mkdir -p -m 700 ~/.config/sureforge-sandbox`, then save the app's private key there as `app.pem` with mode 600.
5. Edit the three settings files that `oss-lane setup` names:
   - `public-repositories.json`: list your repositories in place of the example.
   - `oss-lane.json`: enter the app's owner, its App ID and installation ID as plain numbers without quotes, and the name of one private repository. Sandbox uses that repository to prove the app cannot read it.
   - `sandbox-host.json`: keep the defaults unless your key is stored somewhere else.
6. Run `oss-lane upgrade`.
7. Wait a minute, then run `oss-lane admitted-repositories --json` to see which repositories were accepted. Run it again if the status is `unknown`.
   - For the reason a repository was refused, look under `not_admitted` in `/Users/Shared/oss-lane/admitted-repositories.json`.
   - After you fix something on GitHub, run `oss-lane repository-refresh --apply --json` to check again at once.
8. Connect a model provider inside OpenCode and choose a model before the first chat. The built-in default belongs to a provider plan you may not have. If your provider's site is blocked, allow it with `oss-lane allow HOST`.

Sandbox refuses a repository that is archived, renamed or not public. It also refuses one that has any of these:

- an Actions secret, or an organization secret it can see
- its own self-hosted runners, or an organization runner group open to public repositories
- an environment that holds secrets without both a required reviewer and a branch policy

## Existing private installs

Run `/opt/homebrew/opt/sureforge-sandbox/bin/oss-lane upgrade`. Your VM, its disk and workspaces, your GitHub settings and your key are kept. The VM restarts once, and one update job remains. `oss-lane rollback` returns to the earlier release.

## What was tested

Tested on clean macOS test machines with no GitHub sign-in: clean install, upgrade from 0.3.26, an interrupted upgrade, rollback and a repeat upgrade.

**Not yet tested: starting a real VM on this build.** The test machines cannot run a VM inside a VM, so the VM was represented by its files, which were confirmed unchanged. If the workspace does not start after an upgrade, run `oss-lane rollback`.

## Known limits

- The proxy checks the site name in the connection request and in the TLS greeting. It cannot see an encrypted site name, a second TLS greeting, or requests inside the connection.
- A new VM downloads Ubuntu from Ubuntu's current release address without a fixed checksum. While it is built, it also installs Node.js from NodeSource, Claude Code and the OpenCode CLI from npm, uv, and aider at their current versions. The OpenCode, GitHub CLI and Cursor agent programs that Sandbox itself uses are pinned by checksum.
- Sandbox uses a pinned earlier version of SureForge AirGap. VMs made by it are not accepted by the current AirGap version.
- An existing VM whose settings file was edited by hand may not receive the rule that keeps guest ports off the Mac, and setup does not report this.
- `oss-lane remove` leaves the VM, settings, the `oss-lane` account, the shared folders and `/Library/SureForge/Sandbox` in place, and your home folder stays private to you. Run it before `brew uninstall`.
- After any `brew upgrade` of Sandbox, Lima, uv or gh, run `oss-lane upgrade`.
- The agent instructions in the VM are defaults. Edit them to suit your own way of working.

## Licence

Apache-2.0. The package contains compiled programs; the source is not published. It includes CPython and parts of SureForge AirGap, with their licence texts.
