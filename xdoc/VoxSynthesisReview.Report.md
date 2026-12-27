# Fidelity review — VOX-DRAFT-critique-model

**Reviewer:** GLM-5.3 (OpenCode, provider `opencode`). Disclosure: GLM-5.3 is the same
model that wrote source critique 2 (`xdoc/Eval.Critique.Model.2.md`), so I am not
independent of one of the three sources. The brief requires only a reviewer other than
`claude-opus-5-5`, which I satisfy, and the steward instructed me to proceed and flag
the items where my authorship could bias me. I flag two: the merge's correction of
critique 2's `retry-submission` claim (Notes), and the severity cells of findings fed
by critique 2. On the first I believe the correction is right — the claim, as worded,
was an overreach — but the steward should read that judgment knowing its author.

**Digests:** all four match the brief (`sha256sum`): the merge
`9855811c…ff41b`, critique 1 `cb8b7fe0…579f`, critique 2 `dfd48222…de6d`,
critique 3 `b2e1c6f6…06ad`.

**Summary:** The merge is faithful in substance. Every one of the 36 source findings
(12 + 9 + 15) is present at its place in the Appendix, at comparable force, with seeds
carried and attribution correct wherever I checked; and every quotation I checked —
from the targets at `bcf28af`, from the program records, and from the external
sources I could re-fetch — verifies, most of them verbatim. The faults that matter
are in the severity bookkeeping around the merge's own splits: one undisclosed
demotion (O12, where an argument from critique 1's high finding 7 now sits in a medium
finding whose table cell shows critique 1 at "M", a severity critique 1 never gave),
three further table cells that misstate a critic's severity, a dropped argument from
critique 2's first finding, and a handful of minor dropped details. No addition by the
synthesizer outside the marked sections; the one correction is justified and narrowly
drawn; the pre-named judgment calls are handled defensibly except where F1 says
otherwise.

## Faults

- **F1** serious — `VOX-DRAFT-critique-model-O12` (receiver-dependent symbols) and its
  row in the Synthesis severity table — critique 1, finding 7 — a demotion of severity
  against rule 3, undisclosed. Critique 1's finding 7, "Canonical bytes require a data
  model independent of the receiving Lisp," is **high**, and its Objection argues the
  symbol case in its own words: *"On the other side of decoding, the same qualified
  name becomes a symbol in one receiver and a descriptor in another; re-encoding a
  materialized value as if it were the original neutral value is not a stable
  canonicality test."* The merge's Appendix itself maps finding 7 into O12 ("1 | 7 |
  … | high | O5 (integers, equivalence); **O12 (symbols)**; O10 (tag mapping)"), and
  merged O12 carries that argument (nearly verbatim from critique 3's parallel
  finding). But the severity table reads "| O12 — receiver-dependent symbols | C6 |
  **M** | — | M | **medium**|" — critique 1's cell shows M, a severity critique 1
  gave to no finding, and the merged severity is medium. By the merge's own stated
  convention for split findings (its footnote counts critique 2's split finding 2.4
  at M in *both* O5 and O11), critique 1's cell for O12 should be H, and by rule 3
  ("Severity is the most severe any critic gave… No finding is demoted by the
  synthesizer") the merged severity is then high. The footnote explains the analogous
  cells for O14, O5, and O11, and is silent here, so the steward recalibrating from
  the recorded spread cannot see the demotion. Fix: set critique 1's O12 cell to H
  and either raise O12 to high or add it to the footnote's disclosed judgment calls.
- **F2** moderate — the Synthesis severity table and the Method's critics table —
  several cells misstate a critic's severity or count.
  - O10's critique-3 cell shows **L**, but the Appendix maps critique 3's finding 9
    ("Type codes on Psyche's tag families," **medium**) into O10 for the tag-coupling
    argument, which merged O10 carries ("Once signed data depends on the codes, the
    record's tag assignment, which serves the tag ALU's classifier and dispatch,
    inherits a constraint from a wire format"). The cell should reflect M (from 3.9)
    as well as L (from 3.15). The merged severity is medium either way, so nothing is
    demoted, but the spread is wrong.
  - O11's critique-1 cell shows **M**, but the Appendix maps nothing from critique 1
    into O11 (finding 7's parts go to O5, O12, O10). No critique-1 finding or seed
    supports the cell; it should be "—".
  - O8's critique-2 cell shows **s** (a seed only), but the Appendix maps no critique-2
    seed into O8 (critique 2's printed-reader seed is held in the Synthesis's
    "Objections without evidence"). The cell should be "—".
  - The Method's table says critique 1 has "12 (**6 high, 6 medium**)" findings.
    Critique 1's findings 1–7 are all high and 8–12 medium: **7 high, 5 medium**.
  Fix the four cells; none changes a merged severity, but the table is the steward's
  calibration instrument and should be exact.
- **F3** moderate — merged O1 (a chain is an ordered batch, not a commit) — critique 2,
  finding 1 — an argument of the source's Objection is dropped. Critique 2 argued:
  *"The protocol is the part the Plan freezes first — 'later carriers implement it
  unchanged' (VOX-0002 Goals) — so an unsafe default propagates to every carrier that
  follows."* (The quote verifies verbatim in VOX-0002 at `bcf28af`.) Merged O1 does
  not carry this: the unsafe-default-by-design argument and the propagation-to-every-
  carrier argument are absent from O1's Objection, and O2's Rationale uses the
  adjacent Plan sentence ("all of it fixes interfaces that every later carrier must
  keep") only as the target's case, not as the critics' objection. Also dropped from
  merged O1 is critique 2's supporting point that SEED-0026's effect ladder exists
  precisely to decide *"which calls a caller may retry and a log may replay."* Fix:
  add to O1's Objection that the completion protocol is the part the Plan freezes
  first, so the default it ships propagates unchanged to every later carrier.
- **F4** minor — merged O10's Rationale — inherited citation slip. O10 quotes: *a word
  in a shared-memory queue "is read in place and may be patched, which needs fixed
  widths" (SPECOPS-O63).* Those words are VOX-D14's Context in the Plan (which cites
  SPECOPS-O63); SPECOPS-O63's own text reads "fixed widths suit queues in shared
  memory, where a word is read in place, may be patched, and can be read without a
  length first." Critiques 2 and 3 both cite the quote as "(SPECOPS-O63)", so the
  merge is faithful to its sources, but rule 6 claims the evidence was re-verified,
  and a reader sent to O63 will not find the words. Fix: cite VOX-D14 (or VOX-O13) for
  the quote, or quote O63's own words.
- **F5** minor — assorted dropped supporting details and seed clauses; each is a
  non-load-bearing point whose absence narrows nothing a reader would decide, but the
  steward should know they are gone:
  - critique 3, finding 13: "Google disabled it on ChromeOS and made it unreachable
    to Android apps" (merged O4 keeps the 60% and mitigation-bypass facts);
  - critique 2, finding 5: "IBM fixed the CCW after the channel existed; NVMe and
    io_uring fixed their command entries against real hardware queues" (the
    historical-sequencing argument for O10);
  - critique 3, finding 5: the case of "a handler that submits into its own
    endpoint's full queue" (O3 keeps the same-endpoint await and the call cycle);
  - critique 1, finding 4: "Nor does a full submission queue account for copies held
    by waiting submitters" (O6 covers retained results and copying cost, not this
    admission-side case);
  - critique 3, finding 9's seed: "likewise one kind per float format regardless of
    boxing" (absent from O5's seed);
  - critique 1, finding 8's seed: "Decide separately whether Seed needs an audit log,
    deterministic reconstruction, or re-execution of live effects" (absent from O8's
    seed);
  - critique 1, finding 2's seed: "make the record of execution consistent with the
    effect" (the rest of the seed is carried into O2);
  - from the "Not examined" union: critique 2's "the strategy documents' market
    claims, which no document in this corpus could falsify," critique 3's VOX-O18
    versioning beyond O1/O8, and critique 3's closing note that no fault outside the
    model was found beyond the three known `ref/short-record` warnings.
  Fix: none is required for fidelity of the objections; restore any the steward
  wants kept, most cheaply as clauses in the corresponding seeds or "Not examined".

## Checked and faithful

All 36 source findings were traced through the Appendix and found present at
comparable force. Verified in detail and faithful: critique 1's findings 1, 2, 3, 5,
6, 8, 9, 10, 11, 12 (finding 4's split across O6/O14 loses only the F5 clause;
finding 6's failure-codes seed correctly landed in O15 and the Appendix says so;
finding 7's split is faithful except for the severity, F1); critique 2's findings 2,
3, 4, 5, 6, 7, 8, 9 (finding 1 is faithful except for the dropped propagation
argument, F3, and its "automatic retry" overreach is corrected as its Appendix row
promises); critique 3's findings 1–15 (finding 9's split into O5/O10 is faithful;
finding 13's ChromeOS/Android detail is the F5 loss). Every seed and unexamined point
listed in the Appendix's second table is held where the table says, without narrowing
beyond F5's clauses. The synthesizer's own objections appear only under "The
synthesizer's seeds," marked; the collective-blind-spot (observability) is presented
as such; the two tiny elaborations I found outside marked sections (O6's "whose
storage and arithmetic grow with them," extending 3.7's "a ratio is two such
integers"; O18's "cites neither," extending 3.14's "does not cite it" to RFC 8746 as
well) are connective and accurate.

Evidence: every load-bearing quotation checks out. Against the targets at `bcf28af`
(verified untouched in substance by the post-`bcf28af` commits): VOX-D6–D16 and the
open questions (D8's "resubmits the word as it was… the caller answers for the
consequence," D9's "a bounded set of worker threads, one by default," D10's "with no
return to the submitter between them," D14's fixed-width rationale, the D3 shared-
cons and literal-string wording, VOX-O22's report-function hazard, VOX-O23, the
Roadmap step 3, the conformance suite and loopback carrier, and the rest). Against
the program records: SEED-O16's "must never be retried automatically," SEED-0009's
"Neither system undoes an effect that fails partway through execution" and its
`grow`/Transactions/Copy-semantics sections, SEED-0026's two quotes, SPECOPS-0016's
three, SPECOPS-O63's actual wording, the ORIGIN records (D24, D25, D30, D33, D56,
ORIGIN-0008's "could not guarantee timely delivery"), and PsycheArchitecture §1.2,
§1.4, §3.2/§3.3, §3.8, §5, §7.7 (the Basis revocation, the doorbell, "limited to
capabilities granted to the Linux cell"), §8.8, §11, PsycheOS §7.14/§8.3, and
PsycheStrategy §2, §10.9, §8 (risk 7). Re-fetched and confirmed externally: both CICS
pages ("Nonrecoverable resources are never backed out"; "the atomic component"; "a
partial copy… is shunted to await retry of the commit process"), Waldo et al.
("two, three, four, or more times"; "change the protocol to add request IDs"; the
"hard problems in distributed computing" sentence), NFSv4.1 §2.10.6/§2.10.6.1 (the
WRITE A/WRITE B example), VIRTIO §2.1.1 (the DEVICE_NEEDS_RESET note, verbatim), §2.2/
§2.4/§2.7–§2.8/§4.1–§4.3, F_GET_SEALS (EBUSY; F_SEAL_FUTURE_WRITE), the kCTF post
("60% of the submissions exploited the io_uring component"; used in all submissions
that bypassed mitigations — via mirrors, the blog URL itself now 404s), Hardy
("authority stemming from two sources," verbatim), RFC 8949 §3.4.3/§4.2.2, RFC 3629
§3 (the U+D800–U+DFFF prohibition; "MUST protect against decoding invalid
sequences"), RFC 8746 §1/§3.1, RFC 9052 §4.4, both Arrow pages ("without need for
memory copying"; "yet another marshalling layer"; zero-copy between runtimes in the
same process; 8/64-byte alignment), gRPC's "Deadline Propagation," HyperSpec (Type
FIXNUM, APPEND's "is not copied; it becomes the cdr," §3.2.4.4's coalescing rule),
z/Architecture POP ("as many as eight different channel paths," verbatim, plus path
management and dynamic reconnection), the z/OS CCW page (EXCP's translation, copying,
page-fixing; EXCPVR not; operation codes per device), and Cap'n Proto's two section
headings. Could not be checked: the four steward-rationale quotes in the Rationales
of O8 and O16 ("bespoke JSON formats for every API," "a single format and protocol
that preserves types in transit," "is deterministic and works the same way for all
Lisp data," "designed as an autonomous I/O framework…") — they are in none of the
targets or program records I can read, presumably from the steward's commission
brief, which I do not have; they are identical in critique 3, which is independent of
the merge, so the merge is faithful to its sources on them. *Sagas* rests on
bibliographic details (correct) and the established literature, as the merge itself
states; the AWS Nitro detail reproduces critique 1's What Held Up.

## Notes

- **The judgment call on O14 (medium, though critique 1's related finding is high).**
  Disclosed, and defensible: critique 1's high belongs to its aggregate bounds
  finding, and the critic whose finding was wholly about unowned completions
  (critique 2) rated it medium. But the letter of rule 3 — most severe any critic
  gave, no demotion — would set O14 high, since critique 1's high finding argued the
  completion-side stall ("the bounded queue moves the stall to the completion side
  rather than preventing it") as part of its case, and the merge's footnote counts
  split findings into every merged finding they feed (as it does for critique 2's
  2.4). My judgment: acceptable *because* it is disclosed and the H cell is recorded
  for recalibration — but the steward should read O14's effective severity as H/M,
  not medium. The inconsistency that matters is that O12, the same situation, was
  left undisclosed (F1).
- **The judgment call on O6 (high, though critique 2's related finding is low).**
  Correct under rule 3: the most severe severities are critique 1's H (finding 4) and
  critique 3's M (finding 7); critique 2's low (finding 9) is recorded in the table,
  and the merge even keeps critique 2's own bounding concession ("At Seed's branch
  sizes the copy is cheap, as SEED-0009 says"). No fault.
- **The splits** of critique 1's findings 4 and 7 and critique 3's finding 9 are
  sound as clustering (bounds vs completion ownership; integer boundary vs symbol
  resolution vs tag coupling are different issues), and no argument was lost by the
  splitting itself — only the severity bookkeeping went wrong (F1, F2).
- **The one correction.** Critique 2 called VOX-D8's `retry-submission` "precisely
  what SEED-O16 forbids" for effecting operations. SEED-O16, verified, forbids
  retries that are *automatic* ("must never be retried automatically"), and VOX-D8's
  restart is one the caller chooses ("`retry-submission` resubmits the word as it
  was, and the caller answers for the consequence"). The correction is therefore
  justified, it is named where it occurs as rule 5 requires, and it is narrowly
  drawn: the objection that stands — the restart is offered by default, for
  unclassified work, with no report of what applied — is kept at full force, as is
  the seed's remedy (retry only where the effect class permits). What weakens
  critique 2's O1 in the merge is not the correction but the dropped propagation
  argument (F3). Flagged per my disclosure: as critique 2's author I may be biased
  both toward resenting the correction and toward over-crediting the merge's
  treatment of my own text; the steward should weigh this Note accordingly.
- **Framing.** The merged titles, opening summary, themes, and the answers to the
    steward's questions represent the critics' emphases fairly. The weak-points
  answer orders failure semantics first and the thesis gap last — critique 1's and
  2's order, not critique 3's (thesis first) — but that follows the merged severity
  table (O1–O4 high) rather than favouring the targets, and the thesis gap is kept at
  high in O8. The blind-spots answer preserves all four of critique 3's blind spots,
  including the uncomfortable one that the record's own account of CORBA's failure
  describes the software Vox, and honestly notes there is an answer the Survey does
  not give. The industry answer keeps both halves (control-plane direction followed,
  data-plane convention inverted) with the all-Lisp concession. Where the critics
  disagreed, the spreads are recorded and the widest ones are named for calibration.
  "What Held Up" is drawn from the sources' own lists, and its "All three critics name
  it" claim about the three-things split is true. No place where I found the merge
  softening an objection to favour a decision the synthesizer co-wrote — the softening
  that exists (F1, F3) looks like bookkeeping error, not advocacy.
- **Trivia.** The Method's "Two later commits changed only the form of the targets'
  citations" is loosely worded: two commits do follow `bcf28af` before the merge, but
  only one (`c6a16d6`) touched the targets, changing citation forms only — I checked
  the diff, and the substantive claim ("no claim or decision the findings rest on
  changed") is verified. The Waldo splice in the Synthesis ('the Note's point that
  "the hard problems in distributed computing concern" partial failure') quotes a
  real contiguous fragment of the paper and completes it accurately; odd splicing,
  not a misquote. Critique 3's "a chain of commands" paraphrase of the POP's "a chain
  of I/O operations" (dynamic reconnection) is another inherited imprecision the
  merge wisely did not reproduce.
