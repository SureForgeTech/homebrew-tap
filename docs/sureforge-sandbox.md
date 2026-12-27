# SureForge Sandbox

SureForge Sandbox 0.7.3 is for Apple silicon Macs.

To see what Sandbox promises and check it on your own Mac, read [What SureForge Sandbox promises](sandbox-safety.md) and run `oss-lane safety`. To try to break out yourself, with harmless decoys, run `oss-lane attack-test`.

## What Sandbox separates, and what it does not

Sandbox keeps AI agents away from your Mac, your files and your own GitHub sign-in. It does not keep your admitted repositories apart from each other.

- Ordinary OpenCode and Cursor chats, for all admitted repositories, run as one user in one VM and share one workspace folder.
- One GitHub token covers every admitted repository. It can change code on any branch, including the main branch, merge pull requests and publish releases, unless your GitHub rules prevent it. It cannot edit workflow files, but it can change scripts that your workflows run. It cannot write to repositories you did not admit.
- Anything that runs in the VM can read the model provider sign-ins and keys stored there, except the keys saved for `oss-lane ask`, and could send them to almost any public website. Public HTTPS sites are reachable by default. Sandbox normally refuses only sites on threat blocklists, blocklists you add, and your own networks. If a blocklist you added cannot be loaded, it allows only a built-in list of sites until the blocklist loads again. `oss-lane websites only-listed` limits Sandbox to that list and the sites you allow. That reduces where data can go; it does not stop data from leaving.
- Programs and files left by one session stay. `oss-lane close-programs` ends the programs, but files left behind can start programs again, even after a restart.

Before you admit a repository, protect its main branch and require review on GitHub. Admit only repositories you would trust together.

`oss-lane ask` gives an answer without using the GitHub token. It runs as its own user in the VM, and the coding agent cannot read its provider keys. Rebuild the VM before you rely on its answers after an untrusted session.

**If you ran something you do not trust:**

1. From the account that ran setup, run `oss-lane stop`, and wait until `oss-lane status` lists the VM as Stopped. Running `start` straight away can cancel the stop.
2. Run `oss-lane repository-refresh --apply --json` to replace the GitHub token.
3. At each model provider, revoke the keys you stored in the VM and sign out its sessions, including Cursor. Do not put new keys or sign-ins into this VM.
4. Check recent changes in every admitted repository.
5. Treat the VM's files as unsafe. Run `oss-lane rebuild` to erase the VM, with all chats, unpushed work, sign-ins and keys in it, then `oss-lane start` to build a new one. A restart alone is not a clean start.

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
2. Create your own GitHub App with no webhooks. Give it Contents, Pull requests and Issues write, Actions and Metadata read, and organization Self-hosted runners read-only. Give it no Workflows or Administration permission.
3. Install the app only on the public repositories you choose.
4. Run `mkdir -p -m 700 ~/.config/sureforge-sandbox`, then save the app's private key there as `app.pem` with mode 600.
5. Edit the three settings files that `oss-lane setup` names:
   - `public-repositories.json`: list your repositories in place of the example.
   - `oss-lane.json`: enter the app's owner, its App ID and installation ID as plain numbers without quotes, and the name of one private repository. Sandbox uses that repository to prove the app cannot read it.
   - `sandbox-host.json`: keep the defaults unless your key is stored somewhere else.
6. Wait until `oss-lane check` says WORKING, then run `oss-lane upgrade`. The first start builds the VM and can take a while.
7. Wait a minute, then run `oss-lane admitted-repositories --json` to see which repositories were accepted. Run it again if the status is `unknown`.
   - For the reason a repository was refused, look under `not_admitted` in `/Users/Shared/oss-lane/admitted-repositories.json`.
   - After you fix something on GitHub, run `oss-lane repository-refresh --apply --json` to check again at once.
8. Connect a model provider inside OpenCode and choose a model before the first chat. The built-in default belongs to a provider plan you may not have. If Sandbox has fallen back to its built-in site list and your provider is not on it, allow it with `oss-lane allow HOST`. This does not override the threat blocklists.

Sandbox refuses a repository that is archived, renamed or not public. It also refuses one that has any of these:

- an Actions secret, or an organization secret it can see
- its own self-hosted runners, or an organization runner group open to public repositories
- an environment that holds secrets without both a required reviewer and a branch policy

## Work with exact OpenCode conversations

- `oss-lane session --json` with `{"operation":"list"}` lists recent conversations with the folder, repository and branch each one reports. Anything the VM cannot confirm is `null`.
- The same command with `{"operation":"waiting"}` names the conversations that wait for a permission or an answer. The question itself stays in the VM.
- `oss-lane open-session SESSION_ID DIRECTORY` reopens one exact conversation. It refuses when the conversation is gone or is in another folder.

## OpenCode Build chat

Run `oss-lane chat` and name a GitHub repository in the prompt. The prompt stays on the Mac until Sandbox has chosen where the work runs. Homebrew installs the pinned OpenCode 2.5.1 client that this chat uses.

Chat can start work on any repository that GitHub confirms is public, not only the ones you admitted. That gives no extra GitHub permissions. A private repository needs a separate offline worker and your approval first.

## Upgrade

**First, when you come from a version before 0.6.0:**

1. In your GitHub App's settings, set the repository permission Actions to read-only. Then accept the change on the App's installation page. If you upgrade first, Sandbox loses all its GitHub access until you accept.
2. If you ran something you do not trust, revoke the provider keys you had saved for `oss-lane ask`. Before 0.6.0 the coding agent could read them. After the upgrade, follow [the steps for something you do not trust](#what-sandbox-separates-and-what-it-does-not), and save new keys only in the rebuilt VM.
3. Finish your work in Sandbox and close its chats. The upgrade below then needs `--close-chats` while the workspace runs, because earlier versions cannot say whether a chat is working. It ends open chats.

**When you come from 0.6.0:** if the upgrade says that a prompt is waiting and none is, make sure that no chat or `!` command is still working, close your chats and Cursor, and run `oss-lane upgrade --close-chats`. This skips the check for running work. Version 0.6.0 counts the output of a command you ran with `!` in a chat as a waiting prompt.

**Then upgrade:**

- Version 0.7.2 or later: run `oss-lane upgrade` to download and apply the update. With 0.7.3 or later, an update that restarts Sandbox waits for you to stop the workspace first. Let your work finish, run `oss-lane stop`, wait for it to report stopped, and run the upgrade again. Run `oss-lane start` after the upgrade finishes.
- Earlier version, installed with Homebrew: run `brew upgrade sureforge-sandbox`, then `oss-lane upgrade`.
- Older private install: do the first three commands under [Install](#install), but not `oss-lane setup`. Then run `/opt/homebrew/opt/sureforge-sandbox/bin/oss-lane upgrade`.

Your VM, its disk and workspaces, your GitHub settings and your key are kept. The upgrade asks for your password only when the protected programs change. One update job remains. After starting the workspace, run `oss-lane check` to verify it is working.

Versions before public websites were opened, such as 0.3.26, reached only the listed websites. From 0.7.2 on, an upgrade keeps that setting. Upgrading with a package from 0.4.1 to 0.7.1 opened all public websites. `oss-lane websites` shows the setting, and `oss-lane websites only-listed` limits it again.

From 0.7.1 on, Sandbox keeps 1 GiB of the VM's disk for its own upkeep, so your chats have that much less space. It does not free space on a disk that is already full: free well over 1 GiB first. Going back to an earlier release does not undo this.

From 0.7.3 on, the installer checks for working chats, waiting prompts, OpenCode shell commands in known directories, and open Cursor sessions. OpenCode can leave a shell running in the old directory after a chat moves. Let work finish before stopping the workspace, including any detached commands. The `--close-chats` option remains available when you are prepared to interrupt work.

### Go back to the earlier release

Let work finish, stop the workspace, and run `oss-lane rollback`. Run `oss-lane start` when rollback finishes. If the workspace cannot confirm shutdown, use `--close-chats` only if you accept interrupting work. After you go back to a release before 0.6.0:

- Public websites are open again, even if you had chosen `only-listed`. Releases before 0.4.1 reach only the listed websites.
- `oss-lane ask` needs its provider key saved again, and the coding agent can read that key there. Leave `ask` without a key until you are back on 0.6.0 or later.
- Settings you changed since the upgrade return to their earlier values.

After you go back to 0.6.0, `oss-lane attack-test` is not available, and an upgrade can again say that a prompt is waiting when none is. Here too, settings you changed since the upgrade return to their earlier values.

## What was tested

Version 0.7.2 changes the upgrade command, the reasons that Sandbox gives when it does not start, and the name of the release in its report. The package was built twice with identical contents, and the program's own tests pass. When it was released, it had not run in a real workspace.

Version 0.7.1 changes two program files that look after the VM. The package was built twice with identical contents, the program's own tests pass, and the disk change was tried on a scratch 10 GB disk. When it was released, it had not run in a real workspace. The results below are for earlier versions.

For 0.7.0, the package was built twice with identical contents. On clean macOS test machines, a new install, an upgrade from 0.6.0, a rollback, an upgrade that was cut off and its repeat all worked, and the settings files stayed the same. The packaged attack test was tried on a small test VM: it failed when the VM was unprotected and passed when a firewall was added. That VM used a stand-in for Sandbox's proxy and did not have Sandbox's own setup.

Version 0.4.0 was tested on clean macOS test machines with no GitHub sign-in: clean install, upgrade from 0.3.26, an interrupted upgrade, rollback and a repeat upgrade.

Before 0.6.0 was released, its package was built twice with identical contents. On clean macOS test machines, a new install, an upgrade from 0.5.0, a rollback, an upgrade that was cut off and its repeat all worked, and the settings files stayed the same. Rebuilding the VM, closing leftover programs and the separate `ask` user were tried in a real VM, without the hidden accounts and firewall that setup adds.

Before release, the 0.5.0 package was built twice with identical contents and its commands were started on a clean test machine. Its setup and upgrade were not repeated there. Listing, finding and reopening conversations, Build chat and the safety report were tested with test programs, not in a running VM.

On 24 December 2026, one real Mac was upgraded from 0.4.1 to 0.5.0. Its VM kept running through the upgrade and the safety report passed. See [what has and has not been proven](sandbox-safety.md#what-has-and-has-not-been-proven).

On the same day that Mac was upgraded from 0.5.0 to 0.6.0. Its VM restarted, the workspace came back and the safety report passed. Sandbox's own GitHub sign-in could then read a failed Actions run, and could not read a private repository or the Actions settings.

On 25 December 2026 that Mac was upgraded from 0.6.0 to 0.7.0. Its VM restarted, the workspace came back after about 6 minutes, the settings files stayed the same, the safety report passed and `oss-lane attack-test` gave PASS. An earlier build of 0.7.0, never released, could not start its workspace on that Mac. `oss-lane rollback` returned it to 0.6.0, and the cause was fixed before this release.

**Limits of these tests:** the clean test machines cannot run a VM inside a VM, so only one real Mac has started a VM on 0.7.0. The clean-machine and small test VM tests of 0.7.0 used that earlier build. The released package differs from it in two program files that prepare the VM. The attack test is the same in both. If the workspace does not start after an upgrade, run `oss-lane rollback --close-chats`, and read [what going back changes](#go-back-to-the-earlier-release).

## Known limits

- The proxy checks the site name in the connection request and in the TLS greeting. It cannot see an encrypted site name, a second TLS greeting, or requests inside the connection.
- A new VM downloads Ubuntu from Ubuntu's current release address without a fixed checksum. While it is built, it also installs Node.js from NodeSource, Claude Code and the OpenCode CLI from npm, uv, and aider at their current versions. The OpenCode, GitHub CLI and Cursor agent programs that Sandbox itself uses are pinned by checksum.
- Sandbox uses a pinned earlier version of SureForge AirGap. VMs made by it are not accepted by the current AirGap version.
- An existing VM whose settings file was edited by hand may not receive the rule that keeps guest ports off the Mac, and setup does not report this.
- `oss-lane remove` leaves the VM, settings, the `oss-lane` account, the shared folders and `/Library/SureForge/Sandbox` in place, and your home folder stays private to you. Run it before `brew uninstall`.
- After any `brew upgrade` that includes Sandbox, Lima, uv or gh, run `oss-lane upgrade`.
- The agent instructions in the VM are defaults. Edit them to suit your own way of working.

## Licence

Apache-2.0. The package contains compiled programs; the source is not published. It includes CPython and parts of SureForge AirGap, with their licence texts. Homebrew also installs the OpenCode client, under its MIT licence.
