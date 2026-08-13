# ST2612 Secure Microsoft Windows — EST Answering System

Private study harness for an **open-book, AI-permitted End Semester Test** (2h30m, MCQ + short answer,
plus one preconfigured Windows Server VM to enumerate).

**If you are Claude:** `CLAUDE.md` auto-loads. Read **`HANDOVER.md`** next — it does not auto-load and
carries the current state. Then stop reading and start answering; the rest is looked up on demand.

---

## What this is

A knowledge base built from the actual lecture slides, practicals and the lecturer's own model answers,
plus an agent pipeline that drafts, adversarially audits, and delivers exam answers in a form that can
be **hand-copied under time pressure**.

**The governing constitution** (top of `CLAUDE.md`):

> Balance **Quality**, **Efficiency**, and **handwritability**, containing all reliable and required
> information, **maximising marks given**.

Operationalised as **35–40 words per mark**, verbatim-only answer output, and a mandatory adversarial
audit before any answer is delivered.

## Layout

| Path | What it holds |
|---|---|
| **`ANSWERS.md`** | The live answer sheet — the only file to copy from. Section B first, MCQs last. |
| `CLAUDE.md` | Constitution, operating rules, agent policy. Auto-loads. |
| `HANDOVER.md` | Current state, VM facts and credentials, the answer pipeline, hard-won lessons. |
| `kb/00`–`kb/17` | The knowledge base. `14` = lecturer's model answers · `15` = revision list answered · `16` = exam-VM faults · **`17` = 298 captioned lab screenshots**. |
| `exam/` | `RUNBOOK.md` (exam day) · `qa-bank.md` · `enumeration-playbook.md` · `session-notes.md` · past papers with marking. |
| `labs/README.md` | Condensed practical walkthroughs with the exact lab values. |
| `tools/` | `SmwVM.psm1` (vmrun harness) · `Extract-LabImages.ps1` (pull settings out of lab screenshots). |
| `.claude/` | `est-answer` skill (the pipeline) · `smw-answer-audit` (pre-delivery checker), `smw-theory` (lookups) and `smw-examiner` (Phase 2 marking) agents. |
| `tools/Test-Harness.ps1` | One-command integrity check. Run it first after cloning. |
| `_source/` | Original practicals and the lecturer's suggested answers. Text is already extracted into `kb/`; the **images are not**. |

## Running from the web (no VM)

Claude web can clone this repo and answer everything except live VM state. Theory, GUI paths, lab
settings and the screenshot workflow all work unchanged. Say plainly when a question needs the VM and
cannot be checked from this environment.

## Not in the repo

Virtual machines (~46 GB), archives (~8 GB) and the lecture `.pptx` decks (~400 MB) are gitignored.
The decks are fully extracted into `kb/`, and every indexed screenshot comes from a practical or
tutorial `.docx`, which **are** committed. See `.gitignore` for the reasoning.

## Track record

- **25/25** on a graded AI-permitted quiz.
- A full mock paper (2026-08-12) answered, audited and externally marked: **60/60** on Section B
  under the marking schemes the answers assume — **58/60** if Q3 is marked under the stricter
  alternative scheme, which is why that answer is now hedged to score under both. All 20 MCQs
  independently confirmed. The audit pass caught a fabricated command, an inverted conclusion on a
  15-mark question, and three errors inside the knowledge base itself.
