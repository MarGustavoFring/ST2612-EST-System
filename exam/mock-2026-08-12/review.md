# Mock EST 2026-08-12 — harness review

Answer-level flaws are in [answers.md](answers.md) Part 2. This file is about **the system**.

---
## Gaps the paper exposed, and what was done about them

| # | Gap | Impact | Fix applied |
|---|---|---|---|
| 1 | **`_source` images were treated as off-limits along with the text.** `CLAUDE.md` said "do not read `_source`". But the practical **screenshots** contain settings that exist nowhere in `kb/`. | **MCQ 20 was unanswerable from the KB.** The natural guess (EAP-MSCHAPv2 **+ PEAP**) was **wrong** — PEAP is not configured. Q3(b)/(c) depended on the same screenshots. | New tool **`tools/Extract-LabImages.ps1`** pulls embedded images out of a `.docx` with the caption text that precedes each one, filterable by regex. `CLAUDE.md` rule amended: text is extracted, **images are not — go get them**. Verified working. |
| 2 | **`kb/10` had no entry on which VPN protocols actually work in the lab**, or the per-protocol certificate/PSK requirement. | Q3(b) and (c) — 15 marks — had to be reasoned from scratch under time pressure. | `kb/10` now carries the **verified NPS + client authentication settings** and a **works / does-not-work table** for all four protocols with the reason for each. |
| 3 | **`kb/05` never stated that Account Policies in an OU-linked GPO configure the LOCAL SAM**, not domain accounts. | This single distinction carried most of Q1(b) — 12 marks. | New section in `kb/05`: *Account Policies: domain accounts vs LOCAL (SAM) accounts*, including the "never link the local-account policy at the domain root" trap and the `CN=Computers` container trap. |
| 4 | **`kb/05` never stated that a PSO REPLACES the domain policy rather than merging with it.** | This is the whole of Q1(a)(ii), and it is a silent-damage trap in Q1(a)(i) — a PSO created to change one setting changes five others. | New subsection added to the FGPP part of `kb/05`. |
| 5 | **`kb/11` had no DCSync entry.** | MCQ 18 had no correct answer available from the KB. | DCSync added to `kb/11` with the recognition tell (*"hashes of many users including Domain Admins and krbtgt"*) and its relationship to Golden Ticket. |
| 6 | **The paper's practical numbering does not match the lab documents.** It called the IPsec lab "Practical 4"; the documents call it Practical 5 Part 1. | Momentary doubt about which lab was meant. | Mapping table added to `CLAUDE.md`: **match by content, never by number.** |
| 7 | **Answer formatting was too verbose** for hand-copying — commentary interleaved with the text to write. | Wasted Ethan's writing time. | Saved to persistent memory as `answer-format-verbatim`. Chat output is now the answer text only; reasoning lives in the answers file. |

---
## Process problems (no file fixes — behaviour changes)

**Too slow at the start.** Four large `kb/` files were read end-to-end before a single answer was
produced. The `smw-theory` agent exists precisely to do that lookup off the main thread, and was not
used. **Next time: fire `smw-theory` agents in parallel per topic while transcribing the paper**, and
answer from their returns.

**Answers should stream, not batch.** Ethan is hand-writing; a wall of ten answers is unusable. One
question per message, delivered as soon as it is settled.

**One un-resolvable uncertainty, correctly flagged rather than hidden.** Q3(b)/(c) has two defensible
readings (3-protocols-work vs IKEv2-only). The mark allocation favours the reading taken, but it is a
judgement call, and it is marked **medium confidence** in `answers.md` rather than presented as certain.

---
## Verified-not-guessed evidence used in this paper
- `_source/smw_pract5_part2.docx` → `image44.png` — NPS → Constraints → Authentication Methods.
  EAP Types: **only** `Microsoft: Secured password (EAP-MSCHAP v2)`. MS-CHAP-v2 ✓, MS-CHAP ✓,
  **CHAP unticked**, PAP/SPAP unticked, "connect without negotiating" unticked.
- `_source/smw_pract5_part2.docx` → `image56.png` — client VPN Properties → Security tab.
  Type of VPN = **IKEv2**; Data encryption = **Optional encryption**; Authentication = **EAP →
  Microsoft: Secured password (EAP-MSCHAP v2)**.
- `_source/smw_pract4_part1 (2).docx` — Lab 4-4 confirms the WSUS group flow: *All Computers →
  Add Computer Group → `WinTestGroup` → Unassigned Computers → Change Membership*, and the
  *right-click Computers → Search* fallback when nothing is listed.
