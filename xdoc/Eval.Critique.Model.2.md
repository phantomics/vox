---
id:            VOX-DRAFT-critique-model
title:         "The Vox Model: An Adversarial Evaluation"
genre:         Eval
subtype:      critique
scope:         project
project:      Vox
language:      en
status:        Draft
provenance:
  assistant:   glm-5.3
  session:     Independent critique of the Vox model (VOX-0001 and VOX-0002 at commit bcf28af), written to the steward's commission with the cited sources read and the external ones verified
relates-to:
  - VOX-0001
  - VOX-0002
  - SEED-0009
  - SEED-0026
  - SPECOPS-0012
  - SPECOPS-0016
  - ORIGIN-0006
open-questions:
  - VOX-DRAFT-critique-model-O1
  - VOX-DRAFT-critique-model-O2
  - VOX-DRAFT-critique-model-O3
  - VOX-DRAFT-critique-model-O4
  - VOX-DRAFT-critique-model-O5
  - VOX-DRAFT-critique-model-O6
  - VOX-DRAFT-critique-model-O7
  - VOX-DRAFT-critique-model-O8
  - VOX-DRAFT-critique-model-O9
cites:
  - title:    The Psyche Architecture — A Hardware Design Record for a Tagged Lisp Computing System
    locator:  "~/src/chat/PsycheArchitecture.md, §2.3, §3.2, §5, §7.7, §8.7, §8.8, §11, §14; the candidate FUTURE type of §5, and the register's decisions 12, 27, 37, 48"
    external: true
  - title:    "UTF-8, a transformation format of ISO 10646 (RFC 3629)"
    locator:  "§3, the decoding rules and the normative requirement to protect against invalid sequences; §4, the ABNF by which overlong and surrogate forms are invalid; §10, Security Considerations"
    external: true
  - title:    Common Lisp HyperSpec, Type FIXNUM
    locator:  "the Description clause: exactly which integers are fixnums is implementation-defined"
    external: true
  - title:    Babel
    locator:  "release 20230214, babel:octets-to-string with encoding :utf-8, exercised on SBCL 2.3.4: the overlong sequence C0 80, the surrogate ED A0 80, and a truncated lead byte are all refused with Babel's own conditions"
    external: true
---

# The Vox Model: An Adversarial Evaluation

This Eval criticizes the Vox model as its two accepted documents describe and
plan it: the Survey ([VOX-0001](Survey.Vox.md)), which sets out the
channel-program lineage, the payload profiles, the canonical encoding, the
carriers, and the completions, and the Foundation Plan
([VOX-0002](Plan.Foundation.md)), whose decisions VOX-D1 to VOX-D16 settle the
first stage. It was written independently of the design discussion that
produced them, to the steward's commission, and it answers the questions the
commission asks: where the model's reasoning fails, where its design will
break, where better alternatives exist, what it has not considered, and
whether it anticipates the direction of the industry. It finds nine
weaknesses, three of them severe: the completion protocol's defaults are
unsafe under partial application (VOX-DRAFT-critique-model-O1), the default
carrier stalls under the nesting its own flagship workload performs
(VOX-DRAFT-critique-model-O2), and the shared-memory carrier inherits a
protection rule that software cannot enforce
(VOX-DRAFT-critique-model-O3). Each finding states the target's own case
before its objection, and every objection rests on evidence that can be
checked.

## Method

**The target.** VOX-0001 and VOX-0002 at commit `bcf28af` ("assign
doc/Plan.Foundation"), which is this repository's HEAD with a clean working
tree, so the files as read are the commit's. The scope is the model as
VOX-0001 describes it and VOX-0002's accepted decisions. The Psyche
architecture record's own Vox model is context and evidence, not a target;
the findings that descend from it say so, and the Synthesis names where they
bear on the record.

**The stance.** Red team. The critique attacks the model as designed, not as
it might someday be built, and takes the documents' claims at their word to
see whether they hold under the workloads and adversaries the documents
themselves name. Where a target concedes a weakness in its Honest Limits, the
finding says so and presses only where the concession does not answer the
objection; a critique that charged the targets with what they already record
would be double-counting.

**Independence.** The targets were written by the steward with a Claude Opus
assistant, in a design discussion I took no part in and have not seen; the
steward's rationale reached me only as the written commission this document
answers, and each finding's Rationale restates the relevant part of that case
from the targets' own text rather than from any conversation. I am a
different model from the co-author and share no model lineage with it. One
caveat belongs in the record: both assistants are trained on overlapping
public literature, so what can be claimed honestly is independence of
conversation and of model, not of training corpus.

**The evidence standard.** Every finding's Evidence names something
checkable: a Compass identifier and section, a section of the architecture
record read in the source, or an external source. The external sources were
verified before citing: RFC 3629 was fetched and read; the HyperSpec's Type
FIXNUM page was fetched and read; Babel's UTF-8 strictness was exercised on
this machine (SBCL 2.3.4, Babel release 20230214) rather than asserted; the
architecture record's sections were read at the locators VOX-0001 cites.
Claims of absence ("the documents do not consider X") were checked by
searching both targets. An objection I could not ground in this way is
recorded in the Synthesis as a seed, not as a finding.

**What was left unexamined.** Performance — nothing exists to measure, and
SPECOPS-0016 records that even the probes' encodings are unmeasured. The
socket carrier's cryptography (VOX-O9 is open; there is no mechanism to
attack). SpecOps's manifest layer beyond its documents and probes, and
Seed's code beyond its Surveys. The Instances profile's versioning, which
VOX-0001 itself defers as "deferred, not solved". The Psyche architecture
record's model as a target, per the commission. And the strategy documents'
market claims, which no document in this corpus could falsify.

## The Shared Scenario

The scenario is the deployment the documents themselves stage: Seed adopting
Vox in the order SEED-0026 states, on commodity hardware, years before any
Psyche hardware, with Origin and Stacks following. The workloads are Seed's
branch calls (small plists), commit-time chains of effects, charts as arrays,
catalogs, and the event log of canonical Datum. The failure modes and
adversaries are the ones the targets name: untrusted carriers, hostile bytes,
peers that die or stall mid-chain, callers that time out and retry, and — once
canonical bytes carry signatures — any encoder variation that gives one value
two byte sequences.

Table: The staged scenario — carriers, workloads, and what can go wrong in each stage.

| Stage | Carrier and workload | Failure modes and adversaries in view |
|---|---|---|
| In-image, now (VOX-0002 Roadmap 2–4) | `grow` over the in-image carrier; commit-time chains of effects; a handler that itself calls `grow` | a handler that fails mid-chain; a caller that times out and retries; a call cycle between endpoints |
| One host, next (VOX-0001 "Carriers": the first priority) | shared memory: Seed instances, Origin, Stacks; arrays by reference; the event log as canonical Datum | a peer that dies holding a buffer; a compromised peer on the region; a word changed while it is read |
| Between hosts, later | sockets, Impulse-compatible framing; charts, catalogs, supervision | an unauthenticated sender; a slow or lost peer; replayed input |
| The codec, when SpecOps 0.3.0 exists | canonical bytes; golden encodings; the printed form; later, Annals claims signed in the same bytes | hostile bytes in every encoding; the same payload on two implementations; a reader after the format freezes |

## The Rubric

Six qualities, each with what holding up means:

- **C1 — The analogy earns its keep.** Each mechanism borrowed from the
  channel architecture pays in software on its own terms, without assuming
  the isolation, the enforcement, or the single trusted engine of the
  hardware it came from.
- **C2 — Canonicality.** One value has one byte sequence, and the refusal of
  every other is a stated rule of the format, not a property of whichever
  library or implementation happens to read it.
- **C3 — Failure honesty.** A completion tells the caller enough to act
  safely — what applied, what did not, and what is safe to repeat — and the
  protocol's defaults are safe without knowledge the protocol does not
  carry.
- **C4 — Liveness.** Configurations the model itself permits — nested calls,
  words submitted and not awaited, bounded queues, single workers — cannot
  deadlock, starve, or leak.
- **C5 — Standalone value.** The software design serves its consumers on
  commodity hardware, and its permanent choices (codes, layouts, rules) are
  justified without the hardware that may never follow.
- **C6 — Deliverability.** Each stage of the plan feeds the next without
  hostage-taking between projects.

## Findings

### VOX-DRAFT-critique-model-O1 — A chain's partial application is neither reported nor compensated, and the default retry restart can repeat it

**Rationale:** The Plan's chains follow command chaining: a chain runs its
words in order on one worker "with no return to the submitter between them"
(VOX-D10), because that is how a channel program saves round trips, and
Seed's effects are the chain carried out at commit, "after the syncpoint of
IBM's CICS" (VOX-0001 "Vox words and channel programs", quoting SEED-0009
"Effects as queued words"). VOX-D8 follows the architecture record's
completion design (its §5), signalling a failure with the restarts
`retry-submission`, `use-value`, and `abort`. Effect classes are open
(VOX-O17), so the restart is offered without them, and "the caller answers
for the consequence."

**Objection:** CICS's syncpoint is not the queueing but the rollback, and
the rollback the model actually has covers only the act phase: Seed's
transaction stage snapshots `of-state` and discards the queue before any
effect runs (SEED-0009 "Transactions"), and SEED-0009 concedes the rest —
"Neither system undoes an effect that fails partway through execution" —
leaving SEED-O14, "what happens when an effect fails during execution, after
act has already committed", as the remaining question. VOX-D10 answers a
different question: it settles what status the unexecuted words get
(`:skipped`) and says nothing about the executed ones. A failed chain's
completions do not report which prefix applied, so a caller cannot know what
to compensate. VOX-D8 then makes the gap dangerous: `retry-submission`
"resubmits the word as it was", and for a chain that means re-running
effects that already ran — precisely what SEED-O16 forbids for effecting
operations ("must never be retried automatically"), and what SEED-0026 names
the effect ladder's purpose for deciding: "which calls a caller may retry
and a log may replay". The protocol is the part the Plan freezes first —
"later carriers implement it unchanged" (VOX-0002 Goals) — so an unsafe
default propagates to every carrier that follows. The architecture record
itself treats mid-chain failure as work it still owes ("a link going down
mid-Vox-word-chain (partial-completion detection and recovery)", its
§8.8); the Plan's settling skip statuses now is ahead of the hardware
record on a question the record holds open.

**Evidence:** VOX-D10 (skip semantics, no report of the applied prefix);
VOX-D8 ("resubmits the word as it was"); VOX-D16 (chains submitted at
commit); SEED-0009 "Effects as queued words" and "Transactions" (rollback is
act-phase only; the partway failure is conceded); SEED-O14; SEED-O16;
SEED-0026 "Between Images: Vox", the paragraph "A branch's semantics"; the
architecture record, cited in VOX-0001, its §5 (the restarts' origin) and
§8.8 (partial-completion recovery recorded as an open debt).

**Severity:** high.

**Seed:** Settle VOX-O17 with the carrier protocol, not after it: an
operation declares its effect class at `define-operation`, a chain's
completion reports its applied prefix, and `retry-submission` is offered
only for words the class permits.

### VOX-DRAFT-critique-model-O2 — The default carrier stalls under nested submission, which its own flagship workload performs

**Rationale:** VOX-D9 models the carrier on NVMe's and io_uring's queue
pairs: a serving endpoint runs "a bounded set of worker threads, one by
default", which take words in order, run their handlers, and write
completions. VOX-D7 separates submission from completion for exactly the
case where "a peer may be slow, busy, or gone". The Plan's headline consumer
is network-transparent `grow`: handlers do not change, and a `grow` that
crosses images becomes a word submitted and awaited from the caller's code
(SEED-0009 "grow over Vox").

**Objection:** Handlers run on the serving endpoint's workers, and nothing
in the protocol forbids a handler from submitting words of its own. Seed's
design performs this on day one: a branch handler calls `grow`, which
"through a configuration table, submits a Vox word to the image serving the
branch" (SEED-0009), and the in-image carrier is where `grow` goes first
(VOX-0001 "What would be new work"). With one worker per endpoint, a handler
that awaits holds that endpoint's only worker; a two-endpoint call cycle
deadlocks both carriers, and a branch that reaches its own endpoint through
the carrier stalls its own queue until every await times out. A `vox-await`
timeout "leaves the word pending" (VOX-D7), so a stall does not surface as
an error that names the cause but as timeouts with `wait-again` restarts
spinning on work that cannot progress. Neither document mentions nesting,
reentrancy, or deadlock — a search of both targets for these and for
draining, backpressure, and abandoned completions finds nothing — and the
conformance suite tests one carrier's behavior (VOX-0002 "Testing every
carrier alike"), not call graphs between them. Immediate mode (VOX-D9) would
hide the failure in tests entirely, which its own Alternatives note is why
it is not the default.

**Evidence:** VOX-D9 (one worker by default; handlers run on workers;
immediate mode's purpose), VOX-D7 (await holds the caller; timeout leaves
the word pending), SEED-0009 "grow over Vox" (a handler is the next
submitter), VOX-0001 "What would be new work" (`grow` submits to the
in-image carrier); absence verified by searching both targets.

**Severity:** high.

**Seed:** A reentrancy rule in the carrier protocol before the conformance
suite freezes carrier obligations: workers may submit but never await, or a
documented worker-budget rule for serving endpoints that nest, or a
deadlock-detection duty named as the carrier's.

### VOX-DRAFT-critique-model-O3 — The shared-memory carrier inherits a protection rule that software cannot enforce

**Rationale:** The Survey takes two rules of the record's grid executive
into the shared-memory carrier: shape travels in the word, never the
buffer, and "on submission the sender's write access to a buffer is
withdrawn until its completion, so that it cannot change the data while it
is being read" (VOX-0001 "Carriers", citing the record's §7.7, rules 1 and
3). The Security section adds the mitigation: a decoder of shared memory
"should copy a frame before decoding it, or the carrier should guarantee
that a submitted entry is not written until its completion" (VOX-0001
"Security Considerations"; SPECOPS-0016 "Security Considerations" repeats
both).

**Objection:** On Psyche, rule 3 is enforced by a principal above both
peers: "On submission, Basis revokes the Linux cell's write mapping to the
exchange-buffer slot until Basis/Exec returns it" (the record's §7.7, rule
3) — a stage-2 page-table act by firmware neither peer can reach. In POSIX
shared memory between peer images there is no such principal: each peer
holds a mapping of the whole region and can rewrite anything in it, queue
entries included. The region's permissions, which the Survey offers as the
software carrier's protection, keep outsiders out; they do not keep a peer
honest. The documents assign the carrier a guarantee only hardware above
the peers can provide and name no software mechanism for it — no
page-permission flips, no dual read-only mappings, no copy-on-entry rule —
while VOX-D14 commits the word format to being read in place and patched,
the practice that needs the guarantee most. The offered alternative,
copying a frame before decoding, protects only the decoder's read: a
handler that reads an exchange buffer twice has no protection at all, which
is the double-fetch the record's rule exists to close. And the carrier is
stated to be the model's own pre-hardware form — "the Psyche model before
Psyche hardware" (VOX-0001 "Carriers") — precisely where the model's
protection lived in the hardware. VOX-O8 poses the question as one of
organization, but before organization comes enforceability, and the two
mitigations the documents offer are one that does not close the gap and one
that software cannot deliver.

**Evidence:** VOX-0001 "Carriers" (rules imported, citing the record's §7.7)
and "Security Considerations" (the two mitigations); the record's §7.7,
rule 3, read in the source (revocation is Basis's act, not a peer's);
SPECOPS-0016 "Security Considerations" (the same two mitigations restated);
VOX-D14 (in-place reading and patching settled now); VOX-O8 (poses
organization, not enforceability).

**Severity:** high.

**Seed:** The shared-memory Plan must name its enforcement mechanism and
its price before the carrier is built: copy everything and give up in-place
words; or flip page permissions per slot and pay the syscalls; or trust the
peer explicitly and say what a compromised peer can then reach. VOX-D14's
in-place word should be revisited with that decision, not before it.

### VOX-DRAFT-critique-model-O4 — The canonical rules are written only where disagreement has already been recorded

**Rationale:** The Plan writes canonical rules where implementations already
disagree: floats are bit-exact with one canonical NaN because
"implementations disagree" (VOX-D13), and non-minimal LEB128 is to be
refused, in Vox or in the layer, because SPECOPS-0016 demonstrated the
malleability ("0 as #x80 #x00 reads as 0, as #x00 does"). Vox's conversion
pass "checks integers' values against its limits, NaNs, symbols, and tags
itself" (VOX-D15).

**Objection:** The same standard is not applied to the two rules where no
disagreement has yet been recorded. First, integers. The Survey's kind table
gives fixnum and bignum separate tags (VOX-0001 "The encoding"), and the
Plan's encoder "chooses each node's tag from the value" (VOX-0002 "The
codec's step") — but which integers are fixnums is implementation-defined
(the HyperSpec, Type FIXNUM), so the same integer is a fixnum on a 64-bit
implementation and a bignum on a 32-bit one, and encodes under different
tags on each. Equal values then encode to different bytes across
implementations, breaking the format's first promise ("Equal values encode
to identical bytes") and with it the cross-implementation log, hash, and
signature the canonical form exists to carry. Either fixnum and bignum take
distinct codes — then the boundary must be the format's, not the sender
implementation's, and no document states it — or all integers share one
code — then the kind table and the record's nibble layout it defers to say
otherwise. The Psyche CPU's own fixnum range is an architectural fact of
that hardware; the software format runs on stock implementations, whose
boundary is not. Second, strings. The canonical-reading checklists
(VOX-0001 "What a canonical, untrusted format needs"; VOX-D15) never
mention the string encoding. UTF-8 admits non-shortest overlong and
surrogate encodings that a decoder must refuse (RFC 3629, its §3 and §4) —
the same two-encodings-one-value flaw for which the Survey rejects
non-minimal LEB128. Vox's strictness is today a property of Babel, whose
handling of malformed input SPECOPS-0016 records as untested ("Strings are
ASCII in the probes; UTF-8, and Babel's handling of malformed input, are
not tested here"). I exercised it: Babel release 20230214 on SBCL 2.3.4
refuses the overlong sequence C0 80, the surrogate ED A0 80, and a
truncated lead byte, each with its own condition — so the present behavior
is right, but it is a dependency's behavior, not the format's rule. A
format whose bytes are to be signed in the Annals and to outlive its
implementation as the controller's golden reference (VOX-0001 "The
encoding"; VOX-0002 "The codec's step") must state its UTF-8 rule as
VOX-D13 states the NaN rule, and test it in the golden suite.

**Evidence:** VOX-0001 "The encoding" (the kind table's separate fixnum and
bignum tags; the canonical claims) and "What a canonical, untrusted format
needs" (the checklist, strings absent); VOX-0002 "The codec's step" (the
encoder chooses tags from the value); VOX-D15 (the conversion pass's
enumerated checks, strings absent); the HyperSpec, Type FIXNUM, fetched and
read; RFC 3629, its §3, §4, and §10, fetched and read; SPECOPS-0016
"Honest Limits" (Babel's malformed-input handling untested in the probes);
Babel's behavior verified by test on this machine.

**Severity:** medium.

**Seed:** Two rules stated in the format's own terms: an integer boundary
chosen for the format (integers beyond a fixed range under the bignum tag
whatever the sender's implementation makes of them), and a UTF-8 strictness
clause with hostile encodings — overlong, surrogate, truncated — in the
golden suite.

### VOX-DRAFT-critique-model-O5 — The word's width and the code table harden before the designs that need them exist

**Rationale:** VOX-D14 fixes one word layout for every carrier, after the
CCW's fixed record, because a word in a shared-memory queue "is read in
place and may be patched, which needs fixed widths" (SPECOPS-O63). VOX-D12
assigns the type codes now, laid out on the architecture record's nibbles,
because "the codec needs codes, and a provisional table is the proposal",
offered to the record for adoption. Both decisions are explicitly
provisional — format version 0, revisable until the format is frozen.

**Objection:** The provisional label does not soften the sequencing. The
reason for fixed width — in-place read and patch in a shared-memory queue —
belongs to a carrier the Plan excludes from its own scope ("their regions
and ownership belong to the shared-memory carrier's Plan", VOX-0002 "Scope
and Non-Goals") and whose organization is open (VOX-O8); and the word's
fields are open too — VOX-D14 itself defers them ("The word's fields are
settled with the codec", naming VOX-O21 and VOX-O11). The Plan fixes the
width discipline of a record whose contents and motivating carrier are both
undecided. IBM fixed the CCW after the channel existed; NVMe and io_uring
fixed their command entries against real hardware queues. The same inversion
governs the codes: VOX-D12 assigns the table while VOX-O20 is open — complex
numbers and non-simple arrays may yet join Datum and need codes the table
does not place — and the code space inherits a hard wall ("no codes under
C to F", the record's instance-header range) from a hardware vocabulary
whose byte values the record itself never fixed. The adoption path is also
one-way: the table is "offered to the architecture record for adoption"
with no stated course if the record declines or assigns differently. The
Plan's own Risks name the failure mode — "Provisional codes and limits may
harden by use before they are reviewed" — and the interval between now and
the codec's step is exactly such use. The mitigation is real (version 0,
no signed or stored data until the freeze), and the finding is not that the
choices are wrong but that they are being made by the wrong schedule: the
shared-memory queue's entry layout should settle the word's width, and the
value model should close before the codes are laid out.

**Evidence:** VOX-D14 (fixed width now, fields deferred in the same
decision); VOX-D12 (codes now, offered for adoption); VOX-O8, VOX-O20, and
VOX-O11 (the undecided consumers of both); VOX-0002 "Scope and Non-Goals"
(shared-memory carrier excluded) and "Risks" (hardening by use, the Plan's
own words); the record's §3.2 (the nibble structure and its reserved
instance-header range, read in the source).

**Severity:** medium.

**Seed:** Reorder the freezes: settle VOX-O20 and the word's fields, design
the shared-memory queue entry, then fix the word's width; assign codes with
the value model closed; and state, in VOX-D12 or its successor, what the
software format does if the record does not adopt its table.

### VOX-DRAFT-critique-model-O6 — The codec's schedule is another project's, and its substrate costs an unmeasured second pass

**Rationale:** VOX-D1 builds the codec once, on SpecOps's recursive
manifests at release 0.3.0, refusing a walker because "it would be written
twice". The coupling is mutual by design: the Plan's Problem section states
that SpecOps's recursion design "waits in turn on how Vox's first encoder
is built", and SpecOps holds recursion back for exactly this use case
(SPECOPS-D148, SPECOPS-D153).

**Objection:** The double-writing argument is half right. The walker's
reading half is replaced, but the recursive path leaves Vox a conversion of
its own anyway — a recursive read "gives nested plists … which Vox turns
into the values they stand for" (VOX-0001 "Vox and SpecOps"; SPECOPS-D138) —
so Vox writes value-building code under either choice. What the recursive
path adds is a full intermediate materialization of every payload as
plists, allocated and traversed a second time, at limits of a million
values a payload (VOX-D11). The Plan treats the codec's permanence as the
reason for care, yet nothing measures the cost of the design chosen for
that permanence — SPECOPS-0016's Honest Limits: "Nothing is measured:
neither the walker's speed nor a recursive manifest's". The schedule risk
the Plan concedes ("The codec waits on SpecOps's schedule") is the
commission's own question about deliverability, and the coupling runs both
ways: two projects whose next steps wait on each other, coordinated so far
by the steward's sequencing alone (VOX-D1: "the steward will expedite
SpecOps's remaining demonstrations"). Meanwhile the parts Seed needs first
do not need the codec at all — the Plan's own Problem says so — so the
decision is defensible; its cost is unrecorded, and its fallback, if
SpecOps's 0.3.0 slips or its recursion disappoints, is unwritten.

**Evidence:** VOX-D1 and its Alternatives; VOX-0001 "Vox and SpecOps" (the
plist conversion Vox keeps); SPECOPS-D138 (a cycle's reads give plists);
SPECOPS-D148 (recursion held for this use case) and SPECOPS-D153 (release
0.3.0); SPECOPS-0016 "Honest Limits" (nothing measured); VOX-0002 Problem
and Risks (the mutual wait, stated by the Plan itself).

**Severity:** medium.

**Seed:** When recursion lands, a measured comparison — the walker kept as
a test oracle against the recursive manifest, on payloads at VOX-D11's
limits — recorded before the codec is declared done; and a written fallback
if release 0.3.0 slips.

### VOX-DRAFT-critique-model-O7 — The failure detail's default discloses, and can hang the worker, before its question is answered

**Rationale:** VOX-D8 crosses failures as data after Impulse (ORIGIN-D24),
with error detail built by "a generic function on the serving endpoint,
whose default gives the class name and the condition's printed message".
What the detail discloses is deliberately left to VOX-O22.

**Objection:** The roadmap delivers failures as data (VOX-0002 Roadmap 3)
while the disclosure question is open, so the first implementation ships
the leaky default. SEED-0026's warning applies directly: "An error that
crosses a boundary can reveal what lies behind it" (its Security
Considerations, topic 10) — and a condition's class name and printed message
reveal the serving image's packages, its condition hierarchy, and often its
data, to any caller with leave to submit a word. The liveness fault is
worse than the leak: building the default runs the condition's report
function, which VOX-O22 itself notes "may itself signal an error, or loop,
while the failure detail is being built" — and the detail is built on the
serving endpoint, in a worker, where a signal or a loop holds the carrier's
only worker (VOX-D9), which is the second finding's stall reached from
another cause. The open question even sketches the remedy (print under a handler
that falls back to the class name, within a bound on the message's
length). The rest of the Plan follows the opposite order elsewhere — VOX-D13
settles the NaN rule before the codec because implementations disagree —
and the failure default should follow it: the safe default first, the
disclosure question with it.

**Evidence:** VOX-D8 (the default detail), VOX-O22 (the question, including
the report-function hazard), VOX-0002 Roadmap 3 (failures as data delivered
before VOX-O22 has an answer), SEED-0026 "Security Considerations" topic
10, VOX-D9 (where the detail is built and what a blocked worker stalls).

**Severity:** medium.

**Seed:** Answer VOX-O22 before roadmap step 3, taking its own sketch: the
class name by default, messages disclosed only by an endpoint that chooses
to, printed under a handler with a bound on length.

### VOX-DRAFT-critique-model-O8 — A completion no one awaits has no owner, and bounded queues make that a stall

**Rationale:** A carrier is a queue pair: a submission queue and a
completion queue between two endpoints (VOX-D6, VOX-D9, after NVMe,
io_uring, and QDIO). `vox-submit` "returns its completions as soon as the words are
queued" (VOX-D7), and the effects executor "submits a chain and need only
learn whether it succeeded" (VOX-D7, Context). A notification is "a word
with no completion awaited" (VOX-0001 "Vox and Impulse").

**Objection:** A completion no one awaits still arrives on the completion
queue, and the documents give it no owner. If the submitting side does not
drain — a caller that submits and walks away, an executor that polls only
at commit's end, a notification's word by construction — then on a bounded
completion queue the serving endpoint's workers block writing completions,
the submission queue fills behind them, and `vox-submit` times out: the
carrier stalls from the direction the model least examines. VOX-O23 asks
"What does a full submission queue do?" and never asks the completion side;
no document says who discards an unawaited completion, whether a completion
queue may be unbounded when the submission queue is bounded, or what the
carrier owes a submitter that has stopped listening. On Psyche the
completion is a page the controller's own DMA resolves (the record's §5) —
hardware parks nothing and drains nothing; a software queue pair must, and
its contract is unwritten.

**Evidence:** VOX-D7 ("returns its completions as soon as the words are
queued"; the executor's use), VOX-D9 (the queue pair; workers write
completions), VOX-D6 (the queue pair as the carrier's shape), VOX-0001 "Vox
and Impulse" (a notification's word with no awaited completion), VOX-O23
(asks only the submission side); absence of any draining or abandonment
rule verified by search of both targets.

**Severity:** medium.

**Seed:** The carrier protocol should state the completion queue's contract
before the conformance suite fixes it: drained by the carrier for unawaited
words, or bounded with an eviction status the completion reports.

### VOX-DRAFT-critique-model-O9 — The in-image carrier's copies have no bulk relief, and chains multiply them

**Rationale:** VOX-D4 copies every payload at submission and every result
at completion, because branches "change their input destructively" and the
in-image carrier must have the semantics a call across images would
(SEED-0009 "Copy semantics within one image"). The Plan's own precedent is
Erlang, which copies terms between process heaps "so that no process shares
another's data — except binaries over 64 bytes, which are reference-counted
and shared between processes, a precedent for passing bulk data by
reference as exchange buffers do" (VOX-0002, Prior Art).

**Objection:** The precedent cited exempts bulk data from the copy
discipline, and the Plan does not: within one image the relief mechanism —
exchange buffers — is out of scope ("their regions and ownership belong to
the shared-memory carrier's Plan"), so every word pays a full tree copy on
the caller's thread at submission and again on the serving side at
completion, and a chain of many words pays it per word in one submission. At
Seed's branch-payload sizes the copy is cheap, as SEED-0009 says — the
concession that bounds this finding. But the limits the Plan sets (65,536
elements, 1,048,576 characters, 1,048,576 values; VOX-D11) make legal
payloads whose every crossing costs megabytes of allocation twice, on a
default of one worker (VOX-D9), and nothing in either document bounds what
a payload may cost to copy, only what it may contain. The model's own bulk
answer exists but begins one carrier after the stage Seed runs first.

**Evidence:** VOX-D4 (copy at both crossings), VOX-0002 Prior Art, the
Erlang row (the precedent's own bulk exemption), VOX-0002 "Scope and
Non-Goals" (exchange buffers out of scope in-image), VOX-D11 (the limits),
SEED-0009 "Copy semantics within one image" (cheap at branch sizes).

**Severity:** low.

**Seed:** Either a rule that in-image payloads stay small — a limit on
payload cost, not just extent — or in-image exchange buffers owned by the
carrier, so the model's own bulk answer begins where its first carrier
does.

## What Held Up

- **The three-way separation.** Word, bulk by reference, inline values
  (VOX-0001 "The three things Vox carries") genuinely prevents the classic
  mistake of serializing bulk data, and the CCW's data address and count
  earn their keep in it.
- **The decoder registry.** The Instances profile answers the
  insecure-deserialization lineage it cites (Java serialization, Python
  pickle) by designing the filter in rather than bolting it on (VOX-0001
  "Payload profiles").
- **The symbol policy.** No interning, registered packages, descriptors for
  the rest — the atom-table hazard answered precisely, with ORIGIN-D31's
  stricter keyword-only policy acknowledged as the alternative (VOX-D5).
- **Bounds before allocation.** The manifest layer's discipline, inherited
  whole (SPECOPS-D144; VOX-D11).
- **The targets' own honesty.** Both documents concede most of what a lazy
  critique would charge — software gives none of the hardware's guarantees,
  the model is borrowed without its machinery, Instances are deferred, the
  format has no escape hatch (VOX-0001 "Honest Limits"). This critique took
  those concessions as given; every finding above presses where the
  concession does not answer the objection.

## Synthesis

**Themes by severity.** The three high findings share one root: obligations
without enforcers. The channel-program lineage is transplanted into
settings where the machinery that made the original safe is absent, and the
documents borrow the rule while leaving the enforcement to a design that
does not exist. CICS's syncpoint supplies a coordinator that rolls work
back, and the chain model takes its queueing and not its atomicity (the
first finding). A channel program ran on an engine that never called back
into its submitter; a Vox handler is Lisp that submits and awaits (the
second). The grid executive's rule 3 is a page revocation by a principal
above both peers; the shared-memory carrier is peers alone (the third). The
medium findings are of two kinds: specification gaps in the canonical form,
where the Plan writes rules only for the disagreements it has already met
(the fourth and seventh findings), and sequencing, where permanent things
are settled before the designs that would justify them exist (the fifth,
sixth, and eighth). The one low finding (the ninth) is the price of a
discipline otherwise correctly chosen.

Table: The findings by criterion and severity.

| Finding | Criterion | Severity |
|---|---|---|
| VOX-DRAFT-critique-model-O1 — partial application and the default retry | C3 | high |
| VOX-DRAFT-critique-model-O2 — nested submission stalls the default carrier | C4 | high |
| VOX-DRAFT-critique-model-O3 — a protection rule software cannot enforce | C1 | high |
| VOX-DRAFT-critique-model-O4 — canonical rules incomplete at the edges | C2 | medium |
| VOX-DRAFT-critique-model-O5 — word width and codes hardened early | C1, C5 | medium |
| VOX-DRAFT-critique-model-O6 — schedule coupling and the plist pass | C6 | medium |
| VOX-DRAFT-critique-model-O7 — the leaky, hangable failure detail | C3, C4 | medium |
| VOX-DRAFT-critique-model-O8 — completions without an owner | C4 | medium |
| VOX-DRAFT-critique-model-O9 — copies without in-image relief | C5 | low |

**Is the model anticipating the industry?** Partly, and the documents know
which part. The declarative, engine-offload direction is real and is the
targets' own citation base: io_uring, NVMe, RDMA, and virtio are the
precedents both documents lean on, and the architecture record's §8.7
observes that modern SmartNIC and DPU designs reach for the same
control-plane and data-plane separation the channel architecture embodied.
But the industry's offload work pairs with schema-driven, language-neutral
encodings — the Survey's own Prior Art (Protocol Buffers, Cap'n Proto,
FlatBuffers) is that convention — and buys its efficiency with zero-copy
and kernel bypass, which the software stages do not deliver: the in-image
carrier copies every payload (VOX-D4), and the socket carrier encodes.
Vox anticipates the control-plane direction while inverting the
data-plane convention. That inversion is defensible inside an all-Lisp
program — one typed format in place of a bespoke JSON schema per boundary
is a real simplification, and it is the steward's stated case — but it is
unsupported by any network effect outside the Lisp world, since
interoperation with foreign systems is explicitly not a goal (VOX-0001
"Honest Limits"). The utility case on commodity machines therefore rests
on adoption within the Psyche program's own projects, which makes the
staged exam the strategy names ("a typed wire protocol usable without
Psyche hardware", cited in VOX-0001 "Motivation") the right test, and
Seed's production use its only current candidate.

**Blind spots.** The model's blind spot is failure-time and liveness
semantics. It designs what work is — words, chains, profiles, carriers —
far more carefully than what happens when work half-happens (the first and
seventh findings), when work waits on work (the second and eighth), or when
work is abandoned. The lineage is partly the cause: a channel program's
engine completed or it did not, and the SCSW said which; Lisp handlers fail
in the middle, hold resources, and call one another.

**Pitfalls to watch.** Three, in the Plan's own terms: provisional things
hardening by use before review (the Plan's Risks say it; the fifth finding
is its shape); a two-project schedule lock with no written fallback (the
sixth); and permanent format decisions made to serve hardware that has not
yet adopted them and may adopt differently (the fifth's adoption clause).

**Seeds not risen to findings.**

- Session identity and references to objects in another image (VOX-O15) are
  preconditions of the socket carrier and its authentication (VOX-O9) and of
  SEED-O15's `grow`, but no roadmap entry owns them; a finding waits for the
  socket-carrier Plan's text.
- Exactly-once delivery after a peer restart — the Survey notes that a peer
  that restarts "loses its in-flight words" (VOX-0001 "Completions") —
  compounds with the first finding's retry; a decision on delivery
  semantics, taken with effect classes, would settle it.
- The printed form is a second decode path for hostile input; Impulse's
  answer is validation after the read (ORIGIN-D30), and whether Vox's
  printed reader carries a grammar check of its own is nowhere stated. The
  codec's step would settle it.
- A chain submitted when the queue fills mid-chain: VOX-D7 says a full queue
  signals `vox-timeout` and "queues nothing", but a chain is many words;
  whether its submission is all-or-nothing is unstated. The carrier
  protocol's specification would settle it.

**What this critique did not examine, and where it bears on the Psyche
record.** Performance (nothing exists to measure), the socket carrier's
cryptography (VOX-O9 is open; there is no mechanism to attack), SpecOps's
layer beyond its documents and probes, Seed's code, and the architecture
record's own model, which the commission places as context rather than
target. But three findings descend from the record and bear on it: the
retry restarts the Plan adopts are the record's own completion design (its
§5), so the first finding's objection applies to the record's model as
written; the third finding's rule 3 is the record's, and its software
emulation is precisely the Vox question this critique raises; and the
record itself records mid-chain failure recovery as an open debt (its
§8.8), which strengthens rather than weakens the first finding's case that
VOX-D10 has settled too little, too early.
