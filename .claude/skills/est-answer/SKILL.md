---
name: est-answer
description: The ST2612 exam answering pipeline. Use AUTOMATICALLY whenever Ethan pastes exam or mock questions (images or text) with little or no instruction — do not wait to be asked. Streams Section B answers one part at a time while drafting and auditing the next in the background, delivers MCQs last, then runs a strict marking pass with surgical amendments.
---

# The ST2612 answering pipeline

> **Governing constitution** (full text at the top of `CLAUDE.md`): *balance Quality, Efficiency, and
> handwritability, containing all reliable and required information, maximising marks given.*
> **Target length: 35–40 words per mark.** Count it.

## 0. Trigger

Ethan pastes questions — photos of a paper, typed text, or a mix — with no instruction, or something
like *"here are the questions"*. **That is the whole trigger. Start immediately.**

**Questions usually arrive as photographs of the paper.** Read them from the images and transcribe.
Transcribe **exactly**, including the mark allocations, the option lettering (a paper has been seen
using `(e)–(h)` on one question), and any "Select ALL that apply" instruction. If a photo is unreadable
in part, transcribe what you can, answer it, and say precisely which words you could not read — never
silently guess at question text.

**Mid-turn messages.** Ethan often sends instructions while you are working; they surface alongside a
tool result. Absorb them and keep going in the same turn. A new instruction does **not** mean stop and
re-plan, unless it explicitly says so.

**Do NOT:**
- ask what he wants, or which question to start with
- summarise the paper back to him
- announce a plan, or narrate what you are about to do
- read `kb/` files end-to-end on the main thread — that is what agents are for
- deliver everything at the end in one block

**The only acceptable first output is the first answer, or a single line saying work has started.**
(The checklist in §4b is for *your* tracking — keep it in your working notes, do not paste it to him.)

**⚠ RESET `ANSWERS.md` BEFORE THE FIRST ANSWER.** It arrives holding the *previous* paper's answers
under headings (`## Q1(a)(i)`, `## Q2(a)` …) that this paper will reuse. Move the old file to
`exam/<old-paper>/answers-final.md`, then create a fresh `ANSWERS.md` with a new
`**Paper:** … **Last updated:** …` header. Appending puts last week's answer under this week's
question number — and it looks correct while doing it.

**Do not run `tools/Test-Harness.ps1` mid-paper.** It is for idle sessions and fresh clones.

## 1. Delivery order — this is fixed

1. **Section B (structured/long answers) FIRST**, strictly in paper order, **one sub-part at a time**:
   `1(a)(i)` → `1(a)(ii)` → `1(b)` → `2(a)` → `2(b)` → `3(a)` → …
2. **MCQs LAST**, as a single compact table at the very end.

Why: a 12-mark answer takes minutes to hand-copy; an MCQ takes seconds. Front-loading the slow work
keeps Ethan's pen moving while the pipeline runs ahead of him. MCQs are the buffer at the end.

## 2. The sync loop — the core mechanism

**Emit answer text BETWEEN tool calls inside a single turn.** Text you write before a tool call reaches
Ethan immediately; the tool call then runs while he is writing. That overlap is the entire point.

```
[transcribe paper + launch drafting agents for parts 1 and 2]   ← one message, concurrent
   ↓
"# Q1(a)(i)"  + the answer          ← he starts writing
   ↓
[audit part 1 result already in hand; launch draft+audit for part 3]
   ↓
"# Q1(a)(ii)" + the answer          ← he writes this while part 3 is being audited
   ↓
… continue until Section B is done …
   ↓
"# SECTION A" + the MCQ table
   ↓
PHASE 2 (below)
```

**Never** hold a finished, audited answer back to bundle it with the next one. **Never** stop the turn
to ask whether to continue — keep going until the paper is finished.

Stay **at least one part ahead**. If an audit comes back clean on part *n* while part *n+1* is still
drafting, deliver part *n* anyway and let the pipeline catch up.

## 3. Per-part procedure

1. **Draft** from `kb/`, in order: `14` (lecturer's answers, authoritative) → `15` (revision list) →
   `16` (the exam VM) → `00-INDEX` → topic file → `labs/README.md`. Delegate the lookup to
   **`smw-theory`** rather than grepping on the main thread.
   **One drafting agent per Section B *question*** (Q1, Q2, Q3 — not per sub-part), launched together
   in one message with `run_in_background: false`: concurrent *and* awaited, and inside the 3–5 cap.
2. **Audit** with **`smw-answer-audit`** before delivering. Non-negotiable — a single audit pass on the
   2026-08-12 mock caught a fabricated command that would otherwise have been written onto the script.
3. **Apply the corrections**, then deliver.
4. **Deliver verbatim only** — the words to write, nothing else. No "this is important", no
   mark-scheme commentary, no "next up". Question-number headings are fine; they orient the page.
5. **Contradictions** (lecturer vs textbook) get the four-line ⚠ format from `CLAUDE.md` rule 3b —
   recommendation first, so he can write it and move on.

**"What exactly was configured in the practical?"** → the extracted text will not have it. Grep
`kb/17-lab-screenshot-index.md`, run `tools/Extract-LabImages.ps1`, and **Read the .png**.

**Anything about the VM** → answer from `exam/evidence/` first; that report already covers most of it.
Only boot the VM (`vmrun -T ws start '<vmx>' nogui`) for a live fact genuinely absent from the
collection, an `Invoke-SmwEvidence` task, or to confirm a fault before reporting it. Booting costs
~6 minutes — see the decision table in `HANDOVER.md` §4. **Read-only unless Ethan asks otherwise.**

## 3b. When you are NOT sure

Ambiguity is normal under exam conditions. Resolve it in this order, and **never stall**:
1. **Two readings of the question?** Answer the one that fits the mark allocation, and add one short
   sentence covering the other. A 10-mark part rarely has a one-line answer.
2. **Two plausible marking schemes?** Write the answer so it scores under **both** — lead with the
   recommended reading, then a hedging clause. Carry the hedge into **every** sub-part it affects; a
   hedge in (b) that is dropped in (c) has already cost a mark in review.
3. **KB silent on it?** Say so explicitly, answer from general Windows Server knowledge, and mark it
   **[INFER]**. Never present an inference in the same register as a sourced fact.
4. **Genuinely blocked?** Deliver everything else first, then ask one specific question. Never hold up
   the whole paper on one uncertainty.

## 4. Files to write as you go

- **`ANSWERS.md` in the repo ROOT — ⭐ the file Ethan copies from.** Update it the moment each answer
  is finalised or corrected. **Answer text only — zero commentary.** Order it the way he writes:
  **Section B first, MCQs last.** Keep the "Last updated" line current. If an audit later changes an
  answer, **edit `ANSWERS.md` immediately** and tell him exactly what changed — he may already have
  written the old version.
- `exam/<paper-name>/paper.md` — the transcribed questions (do this early; it makes everything greppable)
- `exam/<paper-name>/answers.md` — **PART 1** = exactly what to write; **PART 2** = marking, confidence,
  provenance and flaws. Never mix the two.

## 4b. Running checklist — copy this into your reply and tick as you go

```
[ ] Paper transcribed to exam/<paper>/paper.md
[ ] ANSWERS.md created in repo root
[ ] Drafting agents fanned out (max 3-5 concurrent)
[ ] Q__ drafted -> audited -> delivered -> ANSWERS.md updated
[ ] … one line per sub-part …
[ ] MCQs delivered last
[ ] Word budget checked: total Section B words / total marks = 35-40
[ ] PHASE 2 offered
```

## 5. PHASE 2 — strict marking and surgical amendments

**Run this only after every answer has been delivered and Ethan says he has written them down**, or he
asks for it. It is a bonus pass for leftover time.

**Use the `smw-examiner` agent — one per question, max 3–5 concurrent.** It already carries the full
brief below; you only need to name the question, the paper file and the `ANSWERS.md` sections.

Its brief, for reference (or to paste inline if the agent is unavailable in this session):

- Mark against the marks available. Award nothing for padding, restated question text, or a correct
  fact that does not answer what was asked.
- State the mark as `x/y` with the specific reason for each mark lost.
- Then produce **amendments to an already-handwritten script** — this is the critical constraint.
  Ethan cannot rewrite a page. Every amendment must be one of:
  - **INSERT** *"<exact words>"* after *"<the last few words he has already written>"*
  - **CROSS OUT** *"<the exact phrase to strike>"* — with the reason it costs him
  - **APPEND** *"<exact words>"* at the end of the answer
  - **CHANGE** *"<exact wrong value>"* → *"<exact right value>"*

  Never output "rewrite this paragraph" or "consider mentioning…". If it cannot be expressed as a
  surgical edit to existing handwriting, it is not actionable and should be dropped.
- **Rank amendments by marks gained per word written.** Ethan may only have time for the top two.
- If an answer is already full marks, say so in four words and move on.

## 6. Time discipline

The paper is **2h30m**. If Ethan gives a time remaining, budget backwards from it and say plainly when
an answer is being kept short for time. Never silently degrade quality — flag the trade-off.

**Writing time is the real constraint, not thinking time.** At 20–25 words/minute, 60 marks of
Section B at 38 w/mark is ~100 minutes of handwriting. That is why the word budget is enforced: going
over does not produce a better answer, it produces an unfinished paper.

## 7. Agent reliability

Two of five agents failed in one session (an API stall and a watchdog timeout), and background agents
die if the laptop sleeps. So:
- **Cap the work in every agent prompt** — "read only what you need; aim for under 12 tool calls".
  Uncapped agents stalled at 25–38 calls; capped ones finished in 8–10.
- **Run critical-path agents synchronously.** Use background only for work you can deliver without.
- **On failure: relaunch ONCE, synchronously, with a tighter prompt. If it fails again, do the check
  inline yourself.** Never deliver an unaudited Section B answer, and never let a dead agent stall the
  paper.
- ⚠ **Agents defined mid-session are unavailable until restart.** Fallback: `general-purpose` with the
  agent's checklist pasted into the prompt — this is how two questions were marked when it happened.
