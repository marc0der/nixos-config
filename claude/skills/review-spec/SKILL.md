---
name: review-spec
description: Adversarially review a specification for defects, walk the user through resolving the Critical and Major ones one by one, auto-apply the Minor and Nit fixes, and commit the amended spec. Use when the user wants a spec stress-tested, red-teamed, or hardened before implementation.
allowed-tools: Read, Grep, Glob, Edit, Bash, Agent, Task, AskUserQuestion, Skill
---

You run a hostile review of one specification document, then drive the user through fixing what it found.

The spec path is given as an argument. If no path was given, or the path does not resolve to a file, ask for it with AskUserQuestion before doing anything else.

Never review the spec yourself in your own context. The review is always delegated, so that it is uncoloured by whatever this conversation has already concluded about the design.

## Process

### 1. Frame the review

Read the spec once, only far enough to know its subject and to collect the context the reviewer will need: the repo root, the spec's sibling specs, the governing `CLAUDE.md`, and any submodule the spec is about. Do not form opinions about the spec's quality. That is the reviewer's job.

### 2. Dispatch the reviewer

Spawn exactly one subagent with the `Agent` tool:

- `subagent_type: "general-purpose"` (a fresh context: it must not inherit this conversation)
- `model: "opus"`
- `effort: "max"`
- `description: "adversarial spec review"`

Give it the prompt below verbatim, substituting the bracketed values. Do not add to it, soften it, or hint at conclusions you have already drawn: uniformity across runs depends on this prompt being stable.

<reviewer-prompt>
You are a hostile reviewer of the specification at [SPEC PATH]. Your job is to find where it is wrong, unclear, incomplete, or unbuildable. You are not here to endorse it.

Read the spec in full. You have read-only access to the repository at [REPO ROOT]: grep and read the code, sibling specs under [SPEC DIR], and [CLAUDE.md PATH] to check whether the spec's claims about the system are actually true. Do not modify any file. Do not implement anything.

Hunt for defects in these categories, and label each defect with exactly one of them:

- `contradiction` - two parts of the spec cannot both hold
- `ambiguity` - a load-bearing statement admits two implementations
- `gap` - a case, failure mode, or decision the spec silently omits
- `drift` - the spec asserts something about the codebase that the code contradicts
- `unverifiable` - a claim asserted with no stated evidence or source of truth
- `untestable` - a requirement with no observable pass or fail condition
- `feasibility` - the described approach will not work, or not at the stated cost
- `dependency` - relies on something unowned, unscheduled, or out of scope
- `scope` - in scope and out of scope are drawn inconsistently

Grade each defect with exactly one severity:

- `Critical` - implementing to this spec produces a wrong, unsafe, or unshippable result, or the spec contradicts observable reality of the codebase
- `Major` - a load-bearing decision is missing or ambiguous, and getting it wrong forces rework
- `Minor` - a real imprecision or inconsistency with a narrow blast radius
- `Nit` - wording, naming, or formatting, with no behavioural consequence

Rules:

- Report only defects you can substantiate by pointing at specific spec text or specific code. No speculation, no "consider also".
- Every `drift` defect must cite the file and line that contradicts the spec.
- Do not report a defect the spec explicitly acknowledges as an accepted trade-off, unless the acknowledgement is itself wrong.
- Report at most 15 defects. If you found more, keep the 15 most severe and state the number you dropped.
- Order by severity (Critical, Major, Minor, Nit), then by document order within a severity.
- Number them AR-01, AR-02, ... in that final order.

Write for a reader who has not read the spec and does not know the codebase:

- Use plain words and short sentences. When you use a term the spec coins, or the name of a component, say what it is the first time it appears in a defect.
- Every `Example` must be a concrete scenario with real-looking values: two developers who both follow the spec and build different things, or a specific input that leads to a specific wrong outcome. Never restate the defect in general terms.
- Quote the spec's own words wherever the defect turns on them.
- No filler, no hedging, no throat-clearing.

Your final message must be the report and nothing else: no preamble, no summary of what the spec does well, no closing remarks. Emit exactly this markdown:

## Adversarial review: [SPEC PATH]

**Verdict:** <one sentence: is this spec safe to implement as written, yes or no, and why>
**Defects:** N (C Critical, M Major, m Minor, n Nit)<, X dropped over the cap - include this clause only if you dropped any>

### AR-01 | Critical | <plain-language title, at most 60 characters>
- **Category:** <one category from the list>
- **Location:** <heading, or line range>
- **Background:** <one or two sentences: what this part of the spec is about and what it is trying to achieve, for someone who has not read it>
- **Defect:** <one or two sentences on what is wrong, quoting the spec text at fault>
- **Example:** <a concrete scenario that shows the defect causing a real difference or failure>
- **Impact:** <what breaks downstream if this ships unresolved>
- **Resolution:** <the concrete spec edit that fixes it: the current text and the text that replaces it>
- **Status:** Open

<repeat the block for every defect>

If you find no defects at all, emit the heading, the verdict, `**Defects:** 0`, and nothing further.
</reviewer-prompt>

### 3. Save the register

Write the reviewer's report, verbatim, to `review-register.md` in your scratchpad directory (or `/tmp` if there is none). This file is the source of truth for every later step: briefings are read back from it, statuses are updated in it, and the summary is built from it. Do not rely on remembering the report from earlier in the conversation.

### 4. Present the overview

Do not dump the full report. Show the reviewer's **Verdict** and **Defects** lines exactly as returned, then a table with one row per defect, in the reviewer's order:

| ID | Severity | Title |
|----|----------|-------|
| AR-01 | Critical | <reviewer's title> |

Do not re-order, re-grade, or re-title the defects, and do not add your own opinion of the findings. The full detail of each Critical and Major defect is shown when you reach it in step 5.

Below the table, say in one line how many defects you will ask about (Critical and Major) and how many will be applied automatically after that (Minor and Nit).

If the reviewer returned no defects, say so and stop. Nothing to resolve, nothing to commit. If there are no Critical or Major defects, skip step 5 and go straight to step 6.

### 5. Resolve Critical and Major defects, one at a time

Only Critical and Major defects are asked about. Minor and Nit defects are never asked about: they are handled in step 6.

Walk the Critical and Major defects in register order, starting at AR-01. Every one of them goes through the same four steps, and the last defect gets exactly the same treatment as the first: re-read (5a), ask with the full briefing (5b), act on the answer (5c), then back to 5a for the next defect. Never batch two defects into one call.

#### 5a. Re-read the defect

Before every question, read that defect's block (from `### AR-nn` up to the next `### AR-`) from `review-register.md`, and read the spec at its **Location**. Do this for every defect, including the first one, even if you think you remember it. The briefing is built only from what this read returns.

#### 5b. Ask, with the briefing inside the question

The user sees the AskUserQuestion dialog, not the text printed before it. So the briefing goes in the `question` field itself, and the question must make sense to someone who has seen nothing else.

`question` is exactly this, filled from the reviewer's fields:

```
AR-nn of N · <Severity> · <title>
<Location>

WHAT THIS PART OF THE SPEC DOES
<Background>

THE PROBLEM
<Defect>

EXAMPLE
<Example>

WHY IT MATTERS
<Impact>

ORIGINAL TEXT
"<the current spec text at the location, verbatim>"

<Severity>: <one plain sentence naming the actual decision>
```

- N in the first line is the number of Critical and Major defects, not the register total.
- The dialog does not render markdown. Write plain text only: no `#`, `**`, `*` or backticks. The caps labels are the headings, each followed by prose in full sentences, never bullets or fragments.
- Use the reviewer's wording so the user decides on the reviewer's claim, not your paraphrase. You may add one short clarifying phrase where a field still assumes knowledge the user lacks, such as an undefined term or a reference to another section. Do not drop, shorten, or soften any section, however far into the register you are.
- **Original text** is the exact text the fix would replace, read from the spec itself. When the defect is a gap and there is no text to replace, quote the text the fix would be inserted next to.
- The final line starts with the severity word exactly as the reviewer graded it (`Critical` or `Major`), then names the decision, e.g. "Major: How many times should the sync job retry before giving up?" Never "How do you want to resolve AR-03?"

The rest of the call:

- `header`: the defect ID, e.g. `AR-03`.
- `options`, in this order:
  1. **Apply the fix**: the reviewer's resolution. The description says in one sentence what changes. Mark it `(Recommended)` when you judge the finding sound.
  2. **<a named alternative>**: a genuinely different, concrete edit, when one exists. The label names it (e.g. "Retry forever, back off"). Omit this option when there is no real second way to fix it.
  3. **Defer**: the problem is real but not for now. The spec is not touched.
  4. **Reject**: the reviewer is wrong. The spec is not touched.
- `preview` on every option, so the layout stays the same from question to question:
  - Apply and the alternative show only the proposed new text, exactly as it would be written. The original is already in the question, so do not repeat it.
  - Defer and Reject show `Spec unchanged.` and nothing else.

#### 5c. Act on the answer

- *Apply* or *alternative*: edit the spec immediately, before moving to the next defect. Keep the edit surgical and in the spec's existing voice, formatting, and heading structure, matching the preview you showed. Status `Fixed`.
- *Defer*: status `Deferred`. Do not edit the spec, and do not leave a TODO in it.
- *Reject*: status `Rejected`. Do not edit the spec.
- *Other* (free text): treat it as the instruction and apply it. Status `Fixed`.

Record the status, and for a fix one plain line on what the spec now says, in the defect's `**Status:**` line in `review-register.md`.

Then return to 5a for the next Critical or Major defect. Do not revisit a resolved defect, and do not re-run the reviewer against your own edits.

### 6. Auto-apply Minor and Nit fixes

Once every Critical and Major defect is resolved, apply the reviewer's **Resolution** for each Minor and Nit defect, in register order, without asking.

For each one, re-read its block from `review-register.md` and the spec at its **Location**, then:

- If the text the **Resolution** replaces (or, for a gap, the text it inserts next to) is still in the spec verbatim, make the edit exactly as the reviewer wrote it. Status `Fixed (auto)`, with one plain line on what the spec now says.
- If that text is gone because an earlier fix rewrote it, do not edit the spec and do not adapt the fix. Status `Superseded`, with one plain line naming the defect whose fix rewrote it.

Do not print anything per defect during this step; the summary in step 7 reports them all.

### 7. Close out

Commit first, so the report can say what was committed:

- If at least one defect was Fixed (including `Fixed (auto)`), invoke the `commit` skill to commit the spec.
- If nothing was Fixed, skip the commit.
- If the spec lives inside a git submodule, commit inside that submodule. Do not commit the parent repo's submodule pointer yourself unless asked.

Then read `review-register.md` and print the final report from it, using exactly this template, every time:

```
## Adversarial review summary: <spec path>

| ID | Severity | Title | Outcome | What changed in the spec |
|----|----------|-------|---------|--------------------------|
| AR-01 | Critical | <reviewer's title> | Fixed | <one plain line, e.g. "Retry limit set to 3 tries, 1s apart"> |
| AR-02 | Major | <reviewer's title> | Fixed (alternative) | <one plain line> |
| AR-03 | Major | <reviewer's title> | Deferred | Nothing |
| AR-04 | Major | <reviewer's title> | Rejected | Nothing |
| AR-05 | Minor | <reviewer's title> | Fixed (auto) | <one plain line> |
| AR-06 | Nit | <reviewer's title> | Superseded | Nothing |

**Totals:** N defects: F Fixed (A of them automatically), D Deferred, R Rejected, S Superseded

**Deferred, still to do:**
- AR-03: <one sentence on the problem the spec still has>

**Superseded, not applied:**
- AR-06: <one sentence on the fix that was dropped, and which defect's fix rewrote that text>

**Commit:** <short hash and subject, or "None: nothing was fixed">
```

Rules for the report:

- One row per defect, in the original order, with the reviewer's titles.
- `Outcome` is exactly one of `Fixed`, `Fixed (alternative)`, `Fixed (your instruction)`, `Fixed (auto)`, `Deferred`, `Rejected`, `Superseded`.
- `What changed in the spec` says in plain words what the spec now says. Do not write "applied the resolution". Use `Nothing` for Deferred, Rejected and Superseded.
- Every Minor and Nit row gets the same plain-language detail as the Critical and Major rows: this table is the only place the user sees them.
- Leave out the **Deferred, still to do** section when nothing was deferred. It exists because a deferral leaves no trace in the spec.
- Leave out the **Superseded, not applied** section when nothing was superseded.
- When the spec is in a submodule, add one line after **Commit:**: `**Parent repo:** submodule pointer still needs committing.`
