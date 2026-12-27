# Brief: a fidelity review of the merged Vox critique

## The task

Review a merged critique against the three critiques it was merged from, and
report whether the merge is faithful to them. You are not asked to criticize
Vox, to judge whether the findings are right, or to improve the prose. You are
asked one question: **did the merge keep everything the three critics said, at
the strength they said it, attributed to the right source, with its evidence
quoted correctly?**

The merge was written by the assistant model `claude-opus-5-5`, in the
conversation in which that same model co-wrote the documents the critiques
attack. It is therefore not independent of its target, and it may — without
meaning to — have softened, demoted, reframed, or dropped objections to
decisions it helped make. Your review is the check on that. You should be a
model other than `claude-opus-5-5`; say in your report which model you are.

**Report only. Do not edit any file.** The steward will make any fixes.

## The documents

All in the Vox repository, `~/src/lisp/vox`. Confirm the files are the ones
reviewed by their SHA-256 digests (`sha256sum`); if a digest differs, say so
and review the files as you find them.

Table: The documents under review and their digests.

| Role | Path | SHA-256 |
|---|---|---|
| The merge under review | `doc/Eval.Critique.Model.md` (`VOX-DRAFT-critique-model`) | `9855811c947ccae84a4c86a0ed0b694243bf083d9af5220f3f976eb3b01ff41b` |
| Source critique 1 (GPT-6.2 Sol) | `xdoc/Eval.Critique.Model.1.md` | `cb8b7fe05d216bf7f9b0ebe7c6bc1778d7088364aebf44b197f556e45c22579f` |
| Source critique 2 (glm-5.3) | `xdoc/Eval.Critique.Model.2.md` | `dfd48222308c1d49dc4d085edefa58bfa326f7470e8d266e336d3eaba1bcde6d` |
| Source critique 3 (claude-opus-5-5) | `xdoc/Eval.Critique.Model.3.md` | `b2e1c6f6ab600ea4e2ce93c47ad080ca29242460b1229c79fb64936429b906ad` |

The three sources were written independently, from one brief, against the Vox
Survey (`doc/Survey.Vox.md`, VOX-0001) and the Foundation Plan
(`doc/Plan.Foundation.md`, VOX-0002) at commit `bcf28af`. You may read the
targets, and the records they and the critiques cite, to check a quotation or
a claim; use `git show bcf28af:<path>` for the targets as the critics read
them. The Compass toolchain is `~/src/lisp/compass/bin/compass` (not on the
`PATH`); `compass show <ID>` prints a record, and `--root ../seed` and the like
reach the federated repositories listed in `compass.sexp`.

The merge's Method states the rules it claims to follow. Hold it to them:

1. Cluster by underlying issue.
2. Drop nothing silently: every source finding and every seed a source lists
   maps to a merged finding or a stated place in the Synthesis, as its
   Appendix claims.
3. Severity is the most severe any critic gave; no finding demoted; the spread
   recorded.
4. The Rationale states the target's case as fairly as the best source.
5. The Objection keeps the strongest arguments of each source, and corrects
   one overreach, named where it occurs.
6. Evidence re-verified.
7. A finding raised by one critic stays, at that critic's severity.
8. The synthesizer's own objections appear only in the Synthesis, marked.

## What to check

Work through every source finding — 12 in critique 1, 9 in critique 2, 15 in
critique 3 — and every seed or unexamined point each source lists, using the
merge's Appendix, "Source Map", as the index. For each, check:

- **Presence.** Is it in the merged finding or Synthesis place the Appendix
  names? Is anything in a source missing from the merge altogether, or from the
  Appendix?
- **Strength.** Is each argument of the source's Objection present in the
  merged Objection, at comparable force? Look especially for hedges, qualifiers,
  or concessions the merge added that the source did not make; for an
  argument reduced to a clause; and for a sharp claim replaced by a vaguer one.
- **Severity.** Does the merged severity equal the most severe the merged
  sources gave? The merge makes three judgment calls it explains in its
  Synthesis — VOX-DRAFT-critique-model-O14 (medium, though critique 1's
  related finding is high), VOX-DRAFT-critique-model-O6 (high, though critique
  2's related finding is low), and the splitting of critique 1's findings 4
  and 7 and critique 3's finding 9 across several merged findings. Judge
  whether each call is consistent with rule 3, and whether any split diluted a
  finding's severity or force.
- **Seeds.** Is each source's Seed — its proposed remedy — carried into the
  merged Seed or the Synthesis, without being narrowed?
- **Attribution.** Are severities, arguments, and seeds attributed to the right
  critique, in the Synthesis's table, the Appendix, and the text ("critique 2's
  phrase", "critique 1's definitions", and so on)?
- **Evidence.** Are quotations from the targets, the cited records, and the
  external sources quoted accurately and in context? Spot-check at least the
  quotations each merged finding relies on most; the merge claims all external
  sources were re-fetched and confirmed on 2026-12-21.
- **The one correction.** The merge corrects critique 2's claim that VOX-D8's
  `retry-submission` contradicts SEED-O16's rule that effecting operations
  "must never be retried automatically", on the ground that the restart is the
  caller's choice, not an automatic retry. Judge whether the correction is
  justified, and whether it weakens critique 2's objection more than it should.
- **Additions.** Does the merge add arguments, evidence, or findings that no
  source contains? Anything added by the synthesizer outside the section
  "The synthesizer's seeds" is a fidelity fault, unless it is connective text
  that carries no claim.
- **Framing.** Do the merged titles, the opening summary, the themes, and the
  answers to the steward's questions represent the three critiques' emphases
  fairly — including where the critics disagreed?

You may also note anything a reasonable reader would take as the merge
favouring the targets — for example, in the "What Held Up" section, in how
concessions are phrased, or in which arguments lead.

## The report

Write your report as a Markdown file at
`/tmp/opencode/VoxSynthesisReview.Report.md`, and nowhere else. Structure it
as follows:

```
# Fidelity review — VOX-DRAFT-critique-model

**Reviewer:** <your model>
**Digests:** <match, or which differ>
**Summary:** <one paragraph: is the merge faithful, and the faults that matter most>

## Faults
- **F1** <severity: serious | moderate | minor> — <merged finding or section> —
  <source critique and finding> — <what was lost, softened, demoted,
  misattributed, misquoted, or added> — <the source's own words, quoted, where
  they show it> — <the fix you would propose>
- **F2** ...

## Checked and faithful
<the source findings you checked and found faithfully merged, briefly>

## Notes
<anything else: framing, emphasis, the judgment calls, the correction>
```

Number the faults F1, F2, … in order of severity. A **serious** fault loses or
materially weakens an objection, demotes a severity against rule 3, or
misquotes evidence a finding rests on. A **moderate** fault narrows an argument
or a seed, or misattributes. A **minor** fault is a wording or citation slip
that changes nothing a reader would decide. Quote the source wherever a fault
turns on what it said.

## Constraints

- **Do not edit any file in the repository,** and do not commit. Write only the
  report file named above.
- Do not consult the design discussion behind the targets or the merge; work
  from the files.
- If you cannot check something — a source you cannot fetch, a record you
  cannot resolve — say so in the report rather than guessing.
