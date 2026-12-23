# What SureForge Sandbox promises

Sandbox lets AI agents work on your code inside a separate virtual machine, so they are not working inside your Mac. Check it yourself at any time:

```sh
oss-lane safety
```

Each line says **PASS**, **FAIL** or **NOT CHECKED**. Sandbox runs these checks at every start and at least every 10 minutes. If one fails, it stops the workspace until the check passes.

| Promise | How it is checked |
|---|---|
| **Your files and documents are not inside.** | The VM has no shared folders and no copy of the Mac's `/Users` folder. |
| **The agent has an ordinary account inside the VM.** | It has no administrator rights and cannot read the VM's first-boot files. |
| **The agent has no direct way onto the internet.** | Direct connections are tried and must fail. Everything goes through Sandbox's proxy. |
| **Programs listening on your Mac cannot be reached.** | SSH, database, local model and remote desktop ports are tried, directly and through the proxy, and must be refused. |
| **Your home or office network cannot be reached.** | The router and your Mac's own addresses are tried and must be refused. |
| **The Mac limits Sandbox's own account too.** | Its firewall rules and program limits must be in force. |

Passwords, keys and tokens that stay on your Mac are covered by the first and fourth promises: the agent has no folder to read them from and no service to ask for them.

## What it does not promise

- **What you put inside is readable inside.** Any agent or program in the VM can read AI provider keys and sign-ins you store there. Public websites are reachable, so it could also send them out.
- **Approved repositories are not kept apart.** They share one workspace and one GitHub token. That token can change code in every repository you approved. It cannot reach repositories you did not approve.
- **Your Mac still has to be healthy.** A program already running as you on the Mac is outside what Sandbox protects against.
- **No software is unbreakable.** A flaw in macOS, the virtual machine software or Sandbox could break these promises.

## What has and has not been proven

These are Sandbox's own checks, run on your Mac. **No outside security tester has tried to break in yet**, so do not read this page as an independent security certificate. The source code is not published.

## For IT teams

- `oss-lane safety --json` gives the same answer to other tools. Exit code 0 means every promise passed in the last 15 minutes, 1 means a check failed, and 3 means it could not be checked.
- There is no central management, audit export or per-repository separation today.
- Before you approve a repository, protect its main branch and require review.
- The [setup guide](sureforge-sandbox.md) says what to do if you ran something you do not trust.
