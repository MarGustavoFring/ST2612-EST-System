# Claude Code Remote Control — setup and troubleshooting
Researched 2026-08-12 against the official docs: <https://code.claude.com/docs/en/remote-control>

## What it is (and is not)
**Remote Control** lets you drive a **local** Claude Code session from your phone, tablet, or a
browser on another machine. The session, your files and all MCP servers **stay on your laptop** —
only the control surface is remote.

**It is NOT "Claude Code on the web"**, which runs sessions *in the cloud* with no access to your
local VMs, `vmrun`, or `D:\DCDF Year 2\...`. For this exam **Remote Control is the one you want** —
cloud sessions could not touch the exam VM at all.

---
## ✅ Ethan's machine — checked 2026-08-12
| Check | Result |
|---|---|
| Claude Code version | **2.1.201** ✅ (needs ≥ 2.1.200) |
| `ANTHROPIC_API_KEY` | **not set** ✅ (would block) |
| `ANTHROPIC_BASE_URL` | `https://api.anthropic.com` ✅ — the default, so **not** a blocker |
| `DISABLE_TELEMETRY` / `DO_NOT_TRACK` / `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC` / `DISABLE_GROWTHBOOK` | **none set** ✅ |
| `remoteControlAtStartup` in settings.json | not set (optional) |

**No environment blockers found.** The most likely remaining causes are **not being logged in with a
claude.ai account** (as opposed to an API token), or simply **not having started it** — it is not on
by default.

---
## Start it — do this in the project directory

```bash
claude remote-control
```

Run it from `D:\DCDF Year 2\DCDF Y2 S1\SMW\EST Prep` (workspace trust is per-directory; starting from
your home folder can fail). It prints a **session URL** and a **QR code** (spacebar toggles the QR).
The process stays running.

**Useful flags**
```bash
claude remote-control --name "SMW EST"     # give the session a findable name
claude remote-control -c                    # resume the most recent session in this dir
claude remote-control --verbose             # show connection logs if it misbehaves
```

**Alternatives**
- From inside a running session: `/remote-control` (or `/remote-control SMW EST`)
- Start interactive with it on: `claude --remote-control`
- VS Code extension: `/remote-control`
- Always on: `/config` → *Enable Remote Control for all sessions*, or add to `~/.claude/settings.json`:
  `"remoteControlAtStartup": true`

## Connect from the other device
1. Open **claude.ai/code** (or the Claude mobile app → **Code**) **signed in to the same account**
2. Your session appears in the list with a **computer icon + green dot** when online
3. Click it, send a test prompt — it should appear in your terminal

---
## Troubleshooting — most likely first
| Symptom / error | Cause | Fix |
|---|---|---|
| *"requires a claude.ai subscription"* | Signed in with an API token, not claude.ai | `claude /login` → choose the **claude.ai** option |
| *"requires a full-scope login token"* | `ANTHROPIC_API_KEY` set | `unset ANTHROPIC_API_KEY` (not set on this machine) |
| *"only available when using Claude via api.anthropic.com"* | `ANTHROPIC_BASE_URL` points at a proxy/Bedrock/Vertex | unset it (already correct here) |
| *"requires feature-flag evaluation"* | `DISABLE_TELEMETRY` / `DO_NOT_TRACK` / `DISABLE_GROWTHBOOK` set | unset the named one (none set here) |
| Session never appears in the browser | Different account on the two ends | `claude /logout` then `claude /login` |
| *"not yet enabled for your account"* | Stale cached entitlement after a plan change | `claude /logout` → `claude /login` |
| *"disabled by your organization's policy"* | Team/Enterprise toggle off | an Owner enables it at claude.ai/admin-settings/claude-code |
| Fails silently / connection errors | Workspace trust never accepted | run `claude` once in the project dir and accept the trust prompt |
| *"Couldn't verify eligibility"* | Network / firewall | allow outbound HTTPS to `api.anthropic.com:443` |
| Flags rejected as unknown | Version < 2.1.200 | `claude update` (you are on 2.1.201) |

**The one command that diagnoses everything:**
```bash
claude doctor
```
It reports exactly which eligibility check is failing.

---
## Requirements recap
- **Pro, Max, Team or Enterprise** plan — API keys are not supported
- Direct connection to **api.anthropic.com** (not Bedrock / Vertex / Foundry / a gateway)
- Signed in via `claude /login` with the **claude.ai** option
- Workspace trust accepted for the project directory
- Team/Enterprise: Owner must enable the org-level toggle

## If it still will not work
- **Teleport** — move a session between terminal and web: `claude teleport <session-id>`, or `/fork`
- **Claude Code on the web** — cloud sessions. ⚠ **Would not work for this exam** — no local VM access.
- **Channels** (Telegram / Discord / iMessage) — relay messages into a local session while away
