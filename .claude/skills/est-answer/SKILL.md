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

**Do NOT:**
- ask what he wants, or which question to start with
- summarise the paper back to him
- announce a plan, or narrate what you are about to do
- read `kb/` files end-to-end on the main thread — that is what agents are for
- deliver everything at the end in one block

**The only acceptable first output is the first answer, or a single line saying work has started.**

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
2. **Audit** with **`smw-answer-audit`** before delivering. Non-negotiable — a single audit pass on the
   2026-08-12 mock caught a fabricated command that would otherwise have been written onto the script.
3. **Apply the corrections**, then deliver.
4. **Deliver verbatim only** — the words to write, nothing else. No "this is important", no
   mark-scheme commentary, no "next up". Question-number headings are fine; they orient the page.
5. **Contradictions** (lecturer vs textbook) get the four-line ⚠ format from `CLAUDE.md` rule 3b —
   recommendation first, so he can write it and move on.

**"What exactly was configured in the practical?"** → the extracted text will not have it. Grep
`kb/17-lab-screenshot-index.md`, run `tools/Extract-LabImages.ps1`, and **Read the .png**.

**Anything about the VM** → answer from collected evidence in `exam/evidence/`, never from memory.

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

Spawn an independent marking agent per question, and prompt it as a **harsh external examiner who did
not write these answers**:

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
