# SureForge Sandbox

SureForge Sandbox 0.4.0 is for Apple silicon Macs.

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

1. Create your own GitHub App with no webhooks. Give it Contents, Pull requests and Issues write, Metadata read, and organization Self-hosted runners read-only. Give it no Workflows or Administration permission.
2. Install the app only on the public repositories you choose.
3. Save its private key at `~/.config/sureforge-sandbox/app.pem` with mode 600.
4. Fill in the three settings files that `setup` names. They need the app's owner, App ID and installation ID, and the name of one private repository that Sandbox uses to prove the app cannot read it. Then run `oss-lane upgrade`.
5. Choose a model before the first chat. The built-in default belongs to a provider plan you may not have.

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
- `oss-lane remove` leaves the VM, settings, the `oss-lane` account, the shared folders and `/Library/SureForge/Sandbox` in place. Run it before `brew uninstall`.
- After any `brew upgrade` of Sandbox, Lima, uv or gh, run `oss-lane upgrade`.
- The agent instructions in the VM are defaults. Edit them to suit your own way of working.

## Licence

Apache-2.0. The package contains compiled programs; the source is not published. It includes CPython and parts of SureForge AirGap, with their licence texts.
