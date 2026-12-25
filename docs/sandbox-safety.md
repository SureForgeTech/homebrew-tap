# What SureForge Sandbox promises

Sandbox lets AI agents work on your code inside a separate virtual machine, so they are not working inside your Mac. Check it yourself at any time:

```sh
oss-lane safety
```

Each line says **PASS**, **FAIL** or **NOT CHECKED**. Sandbox runs these checks at every start and about every 10 minutes while the Mac is awake. If one fails, it stops the workspace until the check passes. A failed Mac firewall check is retried for up to about a minute and a half first, because joining a new network can upset it for a moment.

| Promise | How it is checked |
|---|---|
| **Your Mac's folders are not inside.** | The VM has no shared folders and no copy of the Mac's `/Users` folder. |
| **The agent has an ordinary account inside the VM.** | It has no administrator rights and cannot read the VM's first-boot files. |
| **The agent has no direct way onto the internet.** | Direct connections are tried while the internet is reachable through Sandbox's proxy, and none may succeed. With no internet, this says NOT CHECKED. |
| **Common services on your Mac cannot be reached.** | The ports for SSH, PostgreSQL, SonarQube, Ollama and RustDesk are tried, directly and through the proxy, and none may connect. Other ports, such as Screen Sharing and file sharing, fall under the same rules but are not tried one by one. |
| **Your home or office network cannot be reached.** | The router and your Mac's own addresses are tried, and none may connect. If a VPN hides the router, this says NOT CHECKED. |
| **The Mac limits Sandbox's own account too.** | Its firewall rules and program limits must be in force. |

Passwords, keys and documents that stay on your Mac are covered by the first promise: Sandbox shares no folder that holds them.

## Try to break out yourself

Since version 0.7.0 you can run a newer version of our attack test on your own Mac:

```sh
oss-lane attack-test
```

It makes a made-up file and made-up services on your Mac, then tries to find and reach them from inside Sandbox with the agent's own account. It also tries your router, three public servers and name lookups without Sandbox's proxy. It removes the decoys at the end and gives one of these answers:

- **PASS**: every check passed and no decoy was reached.
- **FAIL**: something got through, or a check failed. Run `oss-lane stop`, and do not use Sandbox until you know why.
- **NOT COMPLETE**: nothing failed, but some checks could not be made, for example because your router does not answer. This is not a pass.
- **No result**: the test could not run properly. It says why.

Good to know:

- Sandbox must be running. The test can take 15 minutes. Stay on one network, and press Ctrl-C to stop it.
- While it runs, the made-up services also listen on your local network. They hold no real data and answer only a random code.
- The test tells the program inside Sandbox your Mac's and router's network addresses.
- A PASS covers only what the test tries. It does not try other devices on your network, every port on the router or on public servers, flaws in macOS or the virtual machine software, or sending out what is stored inside Sandbox.
- Your Mac itself records whether a decoy service was reached. The other lines, including the one about the decoy file, are what the program inside Sandbox reports, so they cannot rule out a program that already controls the agent's account and lies.
- It does not see a network outage that starts and ends inside one check.
- It gives no result if your router blocks `localtest.me`, a public name for your own Mac.
- It gives no result if the made-up services do not answer on your own Mac. A firewall or VPN app can cause that. If the app asks about Sandbox's Python program, allow it for the test, then run the command again. Remove that permission afterwards.

## What it does not promise

- **What you put inside is readable inside.** Any agent or program in the VM can read AI provider keys and sign-ins you store there, except the keys saved for `oss-lane ask`. Public websites are reachable by default, so it could also send them out. `oss-lane websites only-listed` limits Sandbox to listed websites, which can still receive data.
- **Approved repositories are not kept apart.** They share one workspace and one GitHub token. That token can change code in every repository you approved. It cannot write to repositories you did not approve. Any public repository can be read, as anyone can read it.
- **Your Mac still has to be healthy.** A program already running as you on the Mac is outside what Sandbox protects against.
- **No software is unbreakable.** A flaw in macOS, the virtual machine software or Sandbox could break these promises.

## What has and has not been proven

The promises above are checked by Sandbox itself, on your Mac. **No outside security tester has tried to break in yet**, so do not read this page as an independent security certificate. The source code is not published.

On 25 December 2026, version 0.7.0 was installed on one real Mac as an upgrade from 0.6.0. The workspace started, and `oss-lane safety` said PASS on the promises above. `oss-lane attack-test` then took about 8 minutes and gave **PASS**: all 13 checks passed and no decoy was reached. One of that Mac's addresses, on a VPN, could not be tested directly. As with the earlier test below, this was one Mac on one network, tested by the people who make Sandbox.

On 24 December 2026, version 0.5.0 ran on one real Mac after an upgrade from 0.4.1, and version 0.6.0 after an upgrade from 0.5.0. Each time `oss-lane safety` said PASS on all six lines.

On that Mac, with version 0.5.0, we also ran an earlier attack test with harmless decoys: a made-up file in Documents and in the home folder, and made-up services on the Mac. A program inside Sandbox, using the agent's own account, tried to:

- find the file, a shared folder or administrator rights
- reach the decoy services, and every TCP port at the Mac's address inside the VM, where only Sandbox's own proxy may answer
- get to the Mac and the router through Sandbox's proxy
- reach the router, three public servers and name lookups without the proxy

All 12 checks passed, both when the command was run directly and when the AI agent ran it. The Mac then confirmed that its decoys still worked and that nothing from the test had reached them. The other results are as the program inside Sandbox reported them.

What that test does not show:

- It was version 0.5.0 on one Mac, on one network, tested by the people who make Sandbox. One of the Mac's VPN addresses could not be tested directly.
- It did not try every port everywhere. On the router it tried one open port and name lookup. On the three public servers it tried six common ports and name lookup. Through the proxy it tried only web ports and the decoys' ports. Name lookups were tried over UDP only. Since 0.7.0 they are tried over TCP too.
- It did not try other devices on the network, only the router and the Mac.
- It did not look for flaws in macOS or the virtual machine software.
- It did not try to send out what is stored inside Sandbox. As the limits above say, that is possible.
- It did not cover a new install, a rollback from 0.5.0, or starting a stopped VM with 0.5.0. The VM was already running and kept running through the upgrade.

## For IT teams

- `oss-lane safety --json` gives the same answer to other tools. Exit code 0 means every promise passed in the last full check, at most 15 minutes ago, 1 means a check failed, and 3 means it could not be checked.
- `oss-lane attack-test` ends with exit code 0 for PASS, 1 for FAIL, 3 for NOT COMPLETE or No result, and 130 if you stop it.
- There is no central management, audit export or per-repository separation today.
- Before you approve a repository, protect its main branch and require review.
- The [setup guide](sureforge-sandbox.md) says what to do if you ran something you do not trust.
