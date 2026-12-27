---
id:            VOX-DRAFT-critique-model
title:         "The Vox Model: Critique"
genre:         Eval
subtype:       critique
scope:         project
project:       Vox
language:      en
status:        Draft
provenance:
  assistant:   claude-opus-5-5
  session:     Synthesis of three independent critiques of the Vox model (VOX-0001 and VOX-0002 at bcf28af), written by GPT-6.2 Sol, glm-5.3, and claude-opus-5-5 and kept in xdoc/; merged by the assistant that co-wrote the targets, under the rules stated in Method; revised after a fidelity review by GLM-5.3 (xdoc/VoxSynthesisReview.Report.md)
relates-to:
  - VOX-0001
  - VOX-0002
open-questions:
  - VOX-DRAFT-critique-model-O1
  - VOX-DRAFT-critique-model-O2
  - VOX-DRAFT-critique-model-O3
  - VOX-DRAFT-critique-model-O4
  - VOX-DRAFT-critique-model-O5
  - VOX-DRAFT-critique-model-O6
  - VOX-DRAFT-critique-model-O7
  - VOX-DRAFT-critique-model-O8
  - VOX-DRAFT-critique-model-O11
  - VOX-DRAFT-critique-model-O12
  - VOX-DRAFT-critique-model-O13
  - VOX-DRAFT-critique-model-O10
  - VOX-DRAFT-critique-model-O14
  - VOX-DRAFT-critique-model-O9
  - VOX-DRAFT-critique-model-O15
  - VOX-DRAFT-critique-model-O16
  - VOX-DRAFT-critique-model-O17
  - VOX-DRAFT-critique-model-O18
cites:
  - title:    The Psyche Architecture — A Hardware Design Record for a Tagged Lisp Computing System
    locator:  "~/src/chat/PsycheArchitecture.md, §1.2 (the type-and-complexity thesis; CORBA and DCOM), §1.4 (the translation boundary), §2.3, §3.2, §3.3, §5, §7.7 (rules 1, 3, and 4), §8.7, §8.8 (failure modes the design still owes), §11"
    external: true
  - title:    The Psyche Operating System (name pending)
    locator:  "~/src/chat/PsycheOS.md, §7.14 (Charter and Roster before Psyche hardware), §8.3 (one canonical form for storage, wire, and signature), §8.4"
    external: true
  - title:    "Strategic Positioning: Psyche in the Computing Ecosystem"
    locator:  "~/src/chat/PsycheStrategy.md, §2, §8 (risk 7), §10.7, §10.9"
    external: true
  - title:    A Note on Distributed Computing
    locator:  "J. Waldo, G. Wyant, A. Wollrath, S. Kendall, Sun Microsystems Laboratories SMLI TR-94-29, November 1994; the section on partial failure and concurrency, and 'The Myth of Quality of Service' (the queue retried after time-outs; 'change the protocol to add request IDs')"
    external: true
  - title:    "IBM CICS TS 6.x: Synchronization points"
    locator:  "IBM Documentation, CICS TS 6.x, 'Synchronization points' ('Nonrecoverable resources are never backed out'; Examples of synchronization points), consulted 2026-12-21"
    external: true
  - title:    "IBM CICS TS 6.x: Unit of work recovery"
    locator:  "IBM Documentation, CICS TS 6.x, 'Unit of work recovery' (the unit of work as 'the atomic component'; a partial copy 'shunted to await retry of the commit process'), consulted 2026-12-21"
    external: true
  - title:    Sagas
    locator:  "H. Garcia-Molina and K. Salem, Proceedings of ACM SIGMOD 1987, pp. 249-259, doi:10.1145/38713.38742"
    external: true
  - title:    "IBM z/OS 3.1: CCW Channel Program"
    locator:  "IBM Documentation, z/OS 3.1.0, 'CCW Channel Program' (operation codes described per device; EXCP translates a virtual channel program, copying CCWs to fixed storage and page-fixing buffers; EXCPVR does not), consulted 2026-12-21"
    external: true
  - title:    z/Architecture Principles of Operation (SA22-7832)
    locator:  "chapter 1, 'Input and Output': dynamic reconnection, and a device accessible by 'as many as eight different channel paths'"
    external: true
  - title:    "NFSv4.1 (RFC 8881)"
    locator:  "§2.10.6 Exactly Once Semantics (the overlapping WRITE A and WRITE B example), §2.10.6.1 Slot Identifiers and Reply Cache, §2.10.6.5 Persistence"
    external: true
  - title:    "Virtual I/O Device (VIRTIO) Version 1.3, Committee Specification Draft 01"
    locator:  "§2.1.1 (requests in flight when DEVICE_NEEDS_RESET is set), §2.2 Feature Bits, §2.4 Device Reset, §2.7 and §2.8 split and packed virtqueues, §4.1 to §4.3 transports"
    external: true
  - title:    "F_GET_SEALS(2const), Linux man-pages"
    locator:  "man7.org, DESCRIPTION: F_SEAL_WRITE fails with EBUSY while a writable shared mapping exists; F_SEAL_FUTURE_WRITE leaves earlier writable mappings in effect"
    external: true
  - title:    "Learnings from kCTF VRP's 42 Linux kernel exploits submissions"
    locator:  "Google Security Blog, June 2023, security.googleblog.com/2023/06/learnings-from-kctf-vrps-42-linux.html, 'Learnings and Statistics' and 'Limiting io_uring', consulted 2026-12-21 (later reported unavailable at that address; available through mirrors)"
    external: true
  - title:    io_uring linked requests
    locator:  "Linux man-pages, io_uring_linked_requests(7), 'Soft links vs hard links'; io_uring_enter(2), IOSQE_IO_LINK and IOSQE_IO_HARDLINK"
    external: true
  - title:    Cap'n Proto RPC Protocol
    locator:  "capnproto.org/rpc.html, 'Time Travel! (Promise Pipelining)' and 'Handling disconnects'"
    external: true
  - title:    "gRPC: Deadlines"
    locator:  "grpc.io/docs/guides/deadlines/, 'Deadline Propagation'"
    external: true
  - title:    The Confused Deputy (or why capabilities might have been invented)
    locator:  "N. Hardy, ACM SIGOPS Operating Systems Review 22(4), October 1988, pp. 36-38, doi:10.1145/54289.871709; the paragraph beginning 'The fundamental problem'"
    external: true
  - title:    "The Security Design of the AWS Nitro System"
    locator:  "AWS whitepaper, 'The components of the Nitro System': Nitro Cards present NVMe for block storage and the Elastic Network Adapter for networking"
    external: true
  - title:    Common Lisp HyperSpec
    locator:  "Type FIXNUM; Constant Variable MOST-POSITIVE-FIXNUM; Function =, /=, <, ... (examples (= 3 3.0) and (= 0.0 -0.0)); Function APPEND; §3.2.4.4 Additional Constraints on Externalizable Objects; §12.1.3.2 Rule of Canonical Representation for Rationals"
    external: true
  - title:    "UTF-8, a transformation format of ISO 10646 (RFC 3629)"
    locator:  "§3: the prohibition of U+D800 to U+DFFF, and 'MUST protect against decoding invalid sequences'"
    external: true
  - title:    "Concise Binary Object Representation (CBOR), RFC 8949"
    locator:  "§3.4.3 Bignums (preferred serialization never uses a bignum for a value expressible as a basic integer); §4.2.2 Additional Deterministic Encoding Considerations"
    external: true
  - title:    "CBOR Object Signing and Encryption (COSE): Structures and Process (RFC 9052)"
    locator:  "§4.4 Signing and Verification Process (the Sig_structure as the well-defined byte string signed)"
    external: true
  - title:    "CBOR Tags for Typed Arrays (RFC 8746)"
    locator:  "§1 (both byte orders; a protocol wanting determinism must choose among the variants), §3.1 (row-major and column-major multi-dimensional arrays)"
    external: true
  - title:    Apache Arrow Columnar Format
    locator:  "arrow.apache.org/docs/format/Columnar.html, 'Buffer Alignment and Padding' and 'Serialization and Interprocess Communication (IPC)'"
    external: true
  - title:    Apache Arrow C Data Interface
    locator:  "arrow.apache.org/docs/format/CDataInterface.html, 'Goals' (zero-copy sharing between runtimes in one process; 'yet another marshalling layer')"
    external: true
  - title:    Babel
    locator:  "Quicklisp distribution babel-20230214-git; babel:string-to-octets and babel:octets-to-string with :utf-8, run under SBCL 2.3.4 on 2026-12-21"
    external: true
  - title:    SBCL 2.3.4
    locator:  "x86-64 Linux; char-code-limit, code-char, most-positive-fixnum, sb-ext:string-to-octets, append, destructuring-bind, run on 2026-12-21"
    external: true
---

# The Vox Model: Critique

This critique attacks the Vox model as the Vox Survey
([VOX-0001](Survey.Vox.md)) describes it and the Foundation Plan
([VOX-0002](Plan.Foundation.md)) decides it. It merges three critiques written
independently, by three different models, from the same brief: what the
model's weak points and blind spots are, whether it anticipates the direction
of the industry, and which pitfalls to watch for. Its findings are open
questions for the steward to dispose of; it decides nothing.

The short answer the three critics share: keep the channel idea — inspectable
descriptors of work, carried out by another engine, batched where useful, with
precise outcomes — but do not infer from it transactions, location
transparency, enforceable protection, or a value model independent of one Lisp.
The model designs what work is far more carefully than what happens when work
half-happens, waits on other work, is abandoned, or is read by another
implementation.

## Method

**The target.** VOX-0001 and VOX-0002 at commit `bcf28af` ("assign
doc/Plan.Foundation"), which all three critics read with a clean working tree.
Of the later commits, one (`7f951ee`) added the source critiques to `xdoc/`,
and one (`c6a16d6`) changed only the form of the targets' citations of the
architecture record and the form of VOX-0001's resolution notes; no claim or
decision the findings rest on changed. The scope is the model as VOX-0001
describes it and VOX-0002's decisions, VOX-D1 to VOX-D16. The Psyche
architecture record's own Vox model is context and evidence, not a target;
where a finding bears on it, the Synthesis says so. No Vox code exists, so no
code is pinned.

**The critics.** Three critiques were commissioned from one brief, each in a
conversation of its own with no access to the design discussion behind the
targets. The brief, `xdoc/VoxBrief.md`, quotes the steward's rationale for the
model as he wrote it; the Rationales below that quote the steward — "bespoke
JSON formats for every API", "a single format and protocol that preserves
types in transit", and the like — quote it from there. The critiques are kept
unchanged outside the corpus, in the repository's `xdoc/` directory:

Table: The three source critiques, their authors, and their stances.

| Critique | File | Model | Findings | Stance |
|---|---|---|---|---|
| 1 | `xdoc/Eval.Critique.Model.1.md` | GPT-6.2 Sol | 12 (7 high, 5 medium) | Pre-mortem from the standpoint of someone adopting Vox for Seed before Psyche exists |
| 2 | `xdoc/Eval.Critique.Model.2.md` | glm-5.3 | 9 (3 high, 5 medium, 1 low) | Red team, taking the documents' claims at their word and not charging what they already concede |
| 3 | `xdoc/Eval.Critique.Model.3.md` | claude-opus-5-5 | 15 (3 high, 9 medium, 3 low) | Red team working from a pre-mortem two years out |

Critiques 1 and 2 were written by models other than the one that co-wrote the
targets. Critique 3 was written by the same model, `claude-opus-5-5`, in a
fresh context, and declares that it may share the targets' blind spots.

**The synthesizer.** This merge was written by `claude-opus-5-5` in the
conversation that co-wrote VOX-0001 and VOX-0002 with the steward. It is
therefore not independent of the targets: it helped draft every decision of
VOX-0002, VOX-D1 to VOX-D16, which most findings below attack. To keep the
merge from softening them, it follows fixed rules, and its first draft was
reviewed against the three originals by a critic of another model (below,
"The fidelity review"):

1. **Cluster by underlying issue.** Each merged finding gathers the source
   findings that raise the same weakness.
2. **Drop nothing silently.** Every source finding, and every seed a source
   lists, maps to a merged finding or to a stated place in the Synthesis; the
   Appendix gives the map.
3. **Severity is the most severe any critic gave,** with the spread recorded in
   the Synthesis, so that the steward can recalibrate it. No finding is
   demoted by the synthesizer. A source finding split across several merged
   findings counts at its full severity in each merged finding that takes an
   argument from its Objection; a merged finding that takes only a clause of
   its Seed records it in the Appendix but does not count it.
4. **The Rationale states the target's case** as fairly as the best source
   states it, citing the decision record or section that made the choice.
5. **The Objection keeps the strongest arguments** of each source, and corrects
   one overreach, named where it occurs.
6. **Evidence was re-verified** for this merge (below).
7. **A finding raised by only one critic stays,** at that critic's severity.
   Findings raised only by critique 3, which shares a model with the
   synthesizer, had their evidence checked with particular care.
8. **The synthesizer's own objections,** raised in the design discussion and
   by none of the critics, appear only in the Synthesis, marked as such, never
   as findings.

**The evidence standard.** Each finding's evidence names a Compass identifier
and section, a `cites:` title with its locator, or an experiment, and says how
it supports the objection. For this merge, on 2026-12-21, the external sources
were fetched again and the quotations and claims the findings use were checked
against them; the Compass identifiers the critiques cite were resolved across
the federation; and critique 3's experiments, with critique 2's test of Babel,
were rerun on SBCL 2.3.4 with Babel from Quicklisp's distribution of
2023-02-14. Every claim was confirmed, but one quotation was attributed to the
wrong record, as the fidelity review found (below). For *Sagas* the
bibliographic details were confirmed and the content rests on the established
literature; *The Confused Deputy*'s quotation was confirmed from a published
copy. The experiment, as rerun:

```lisp
(code-char #xD800)                                ; => #\UD800 (char-code-limit is #x110000)
(babel:string-to-octets (string (code-char #xD800)) :encoding :utf-8)
                                                  ; => #(237 160 128), ED A0 80
(babel:octets-to-string #(237 160 128) :encoding :utf-8)
                                                  ; signals CHARACTER-OUT-OF-RANGE
(sb-ext:string-to-octets (string (code-char #xD800)) :external-format :utf-8)
                                                  ; signals "Unable to encode character 55296 as :UTF-8"
(babel:octets-to-string #(#xC0 #x80) :encoding :utf-8)
                                                  ; signals OVERLONG-UTF8-SEQUENCE
(babel:octets-to-string #(#xE2 #x82) :encoding :utf-8)
                                                  ; signals END-OF-INPUT-IN-CHARACTER
most-positive-fixnum                              ; => 4611686018427387903, 2^62 - 1
(let* ((base (list :x 1))
       (a (append (list :a 1) base))
       (b (append (list :b 2) base)))
  (eq (cddr a) (cddr b)))                         ; => T
(destructuring-bind (&key symbol) '() symbol)     ; => NIL
(destructuring-bind (&key symbol) '(:symbl "ACME") symbol)
                                                  ; signals SB-KERNEL::DEFMACRO-LAMBDA-LIST-BROKEN-KEY-LIST-ERROR
(list (/ 4 2) (/ 2 4))                            ; => (2 1/2)
```

**The fidelity review.** The merge's first draft, committed as `f0b36b6`, was
reviewed against the three originals by GLM-5.3, from the brief
`xdoc/VoxSynthesisReview.md`; its report is
`xdoc/VoxSynthesisReview.Report.md`. The reviewer is not `claude-opus-5-5`, but
it is the model that wrote critique 2, which it disclosed, flagging the two
judgments where its authorship could bias it: the correction of critique 2's
claim about `retry-submission`, which it endorsed, and the severities of
findings fed by critique 2. It found the merge faithful in substance — every
source finding present at comparable force, and every quotation it checked
verified — and found five faults, all corrected in this revision: an
undisclosed demotion of the finding on symbol resolution, recorded at medium
though it carries an argument of critique 1's high finding on canonical bytes,
which led to the rule for split findings in rule 3 above and raised two
findings to high; four severity cells and one count misstated; an argument of
critique 2's first finding dropped; a quotation from VOX-D14 attributed to
SPECOPS-O63; and eight minor details dropped. The findings were renumbered to
keep the most severe first.

**Left unexamined:** listed in the Synthesis.

## The Shared Scenario

The scenarios follow the deployment the targets stage — Seed adopting Vox in
the order SEED-0026 gives, on commodity hardware, first within one image, then
across shared memory, then over sockets, and then through the codec — with the
failures and adversaries the targets themselves name.

**S1 — Branches calling branches.** A Seed content branch calls a clipboard
branch through `grow` from inside its own handler, first within one image,
then across images (SEED-0009, "Clipboard and history as branches"; VOX-0002,
"Goals").

**S2 — A commit that fails halfway.** An editor updates a catalog entry. The
branch's act phase succeeds and queues three effects — write the entry, update
an index, notify a view — submitted as a chain at commit (VOX-D16). The index
update fails (SEED-O14).

**S3 — A peer that disappears.** A word is submitted over the shared-memory or
socket carrier, and the serving image crashes, restarts, or is cut off after
performing the work but before its completion is read.

**S4 — A hostile or careless peer.** A peer on a socket carrier, or another
process on the shared region that is allowed to connect but not trusted to
keep the receiver's invariants or to act for every user, sends payloads within
every stated limit but chosen to cost the receiver as much as possible.

**S5 — A signature read years later.** An Annals claim, signed over Vox's
canonical bytes, is verified by a different implementation: another Lisp, the
Psyche hardware, or a verifier on a commodity system (PsycheOS §8.3, §8.4).

**S6 — Two versions at once.** Two images run different versions of a branch,
or of a package whose symbols cross, during a rolling update; an old event log
is opened in a fresh image without the writer's packages.

**S7 — Bulk arrays.** A chart's data, a large `double-float` array, crosses
between images on one host and then to a tool on another.

**S8 — Control under load.** An Origin client expects status, progress, and
cancellation while a large transfer occupies the data path.

Table: The scenarios by the stage of deployment in which each first bites.

| Stage | Carrier and workload | Scenarios |
|---|---|---|
| In-image, now (VOX-0002, Roadmap steps 2 to 4) | `grow` over the in-image carrier; chains of effects at commit | S1, S2 |
| One host, next | Shared memory: Seed, Origin, and Stacks; arrays by reference | S3, S4, S7, S8 |
| Between hosts, later | Sockets; charts, catalogs, supervision | S3, S4, S6, S8 |
| The codec, at SpecOps 0.3.0 | Canonical bytes, golden encodings, signed claims | S5, S6 |

## The Rubric

Table: The qualities the model is judged against, and what holding up means for each.

| Code | Quality | Holding up means |
|---|---|---|
| C1 | Fidelity to the thesis | The model delivers the property it is justified by: types preserved and no format designed per interface, or the claim is restated to what it delivers |
| C2 | Failure semantics | Every outcome a caller can observe, including "unknown", is named; a retry or replay is safe by construction or not offered |
| C3 | Composed work | A chain, and a commit made of several words, has defined all-or-nothing, continuing, or compensating behaviour, and reports what applied |
| C4 | Liveness and progress | The configurations the model permits — nested calls, unawaited completions, bounded queues, single workers, worker loss — cannot deadlock, starve, or leak |
| C5 | Boundedness | Everything a peer can make the receiver spend — bytes, magnitudes, copies, retained results — is bounded before it is spent |
| C6 | Canonical form and portable meaning | One value has one encoding across implementations and over time, one encoding has one value across receivers, and the format can be implemented and checked from a document |
| C7 | Authority and boundary integrity | What a word may cause is limited by authority it carries or that is checked for it, and each protection the model relies on has an enforcer |
| C8 | Lineage and prior art | Each borrowed mechanism brings the property it had in its original setting, and the relevant modern prior art is weighed |
| C9 | Sequencing and fit | Permanent choices are made after the designs that justify them, and one caller-facing protocol does not hide locality, cost, or a consumer's existing semantics |

A **high** finding is a gate before relying on the affected stage or
guarantee, not necessarily a blocker for scaffolding; a **medium** finding is a
mismatch to resolve before the affected integration, carrier, or format
hardens; a **low** finding belongs to a later Plan. These are critique 1's
definitions, the only source to state them.

## Findings

### VOX-DRAFT-critique-model-O1 — A chain is an ordered batch, not a commit: partial application is neither reported nor compensated, and a retry is offered regardless

**Rationale:** VOX-D10 follows command chaining: a chain runs its words in
order on one worker "with no return to the submitter between them", and if a
word fails or is cancelled the words after it complete `:skipped`, because "a
chain's later steps usually depend on its earlier ones". VOX-D16 supplies an
effects executor in which effects are "queued as words during an act phase,
submitted as a chain at commit, and discarded if the act fails". VOX-0001
frames these effects through CICS — "effects are channel command words that
the executor submits at commit" — and calls the executor "Vox's first channel
subsystem" ("What the lineage asks of the software Vox"; SEED-0009, "Effects
as queued words"). VOX-D8 offers `retry-submission`, `use-value`, and `abort`,
and warns that retrying a word whose effect accumulates "may repeat the
effect", leaving "the caller [to answer] for the consequence" until effect
classes are declared (VOX-O17).

**Objection:** The executor handles the case that needs no help — the act fails
and nothing is submitted — and leaves the case that does. In S2 the entry is
written, the index update fails, and the notification is skipped: the branch
has committed a state that is neither the old one nor the intended one. The
failed word itself may have changed state before signalling. CICS's syncpoint
is not the queueing but the recovery: a unit of work is "the atomic component"
whose changes are all committed or all backed out, and one that fails during
commit is not abandoned but "shunted to await retry of the commit process".
Skipping is the one policy CICS does not have. VOX-D10 settles what status the
unexecuted words get and says nothing of the executed ones: a failed chain's
completions do not report which prefix applied, so a caller cannot know what to
compensate. Retrying the failed word is not resuming the chain, whose suffix
has already completed as skipped, and retrying the chain repeats what already
ran — what SEED-O16 means to rule out when it says effecting operations "must
never be retried automatically". (Critique 2 calls VOX-D8 a contradiction of
SEED-O16; strictly, `retry-submission` is a restart the caller chooses, not an
automatic retry. The objection that stands is that the protocol offers it by
default, for unclassified work, with no report of what applied.) Seed's Survey
holds that calls across images "can be retried, cached or logged only if the
caller knows what a branch does", and VOX-0001 itself says the effect classes
"decide which calls a caller may retry and a log may replay"; those classes are
still open. And the default is not local to this carrier: the protocol is the
part the Plan freezes first — "later carriers implement it unchanged" — so an
unsafe default propagates to every carrier that follows. Two further limits
bite once effects leave the image: a chain runs at one endpoint, so effects
aimed at several — a file service, another branch, a log — cannot be one chain;
and a chained word cannot use an earlier word's result, so a chain is a batch
with an abort, not a program. The architecture record itself lists recovery
from a link lost mid-chain as work "the claim implies" (§8.8). None of this
needs a network: it holds on one worker in one image (C3, C2).

**Evidence:** VOX-D8, VOX-D10, and VOX-D16; VOX-0001, "What the lineage asks of
the software Vox"; SEED-0009, "Effects as queued words" ("Neither system undoes
an effect that fails partway through execution") and "Transactions" (rollback
covers the act phase only); SEED-O14 (what happens when an effect fails after
act has committed, left open) and SEED-O16; SEED-0026, "Between Images: Vox",
the paragraph "A branch's semantics", and SEED-O109 (the effect ladder, open);
VOX-0001, "Vox and Seed" (effect classes, VOX-O17); VOX-0002, "Goals" ("later
carriers implement it unchanged"). *IBM CICS TS 6.x: Unit of work recovery*
(the atomic unit; commit-failed units shunted for retry) and *IBM CICS TS 6.x:
Synchronization points* ("Nonrecoverable resources are never backed out").
*io_uring linked requests*: the nearest current form of a chain offers both
policies — a soft link that cancels the rest of the chain on failure and a hard
link that "doesn't sever regardless of the completion result" — where VOX-D10
weighed only skipping against continuing. *Cap'n Proto RPC Protocol*, "Time
Travel! (Promise Pipelining)", as the control for words that consume earlier
results. *The Psyche Architecture*, §8.8.

**Severity:** high

**Seed:** Name the construct an ordered batch in the executor's contract.
Report the applied prefix in a failed chain's completions. Offer a policy per
chain — sever, continue, or compensate — and `retry-submission` only for words
whose effect class permits it (VOX-O17). Write a Plan for commit with Seed:
either sagas, each effect paired with a compensating word run in reverse order
when a later one fails (*Sagas*), or effects made idempotent and retried to
completion from a durable queue, as CICS retries a failed commit; keep coupled
writes within one recoverable resource where atomicity is needed; and decide
how effects that span endpoints are coordinated. Demonstrate a failed suffix,
and its reconciliation, in the worked executor.

### VOX-DRAFT-critique-model-O2 — The model has no account of partial failure: no outcome "unknown", no request lifecycle, and identifiers that suppress no duplicates, fixed on a carrier that cannot fail

**Rationale:** VOX-D7 keeps submission and outcome apart, with timeouts on
both, and lets a caller stop waiting without withdrawing the word. VOX-D6 gives
every word an identifier. VOX-0001's "Completions" takes the controller's
"lost on resume" error, with its `resubmit` restart, as the precedent for a
peer that restarts. The in-image carrier comes first because Seed needs it now,
and "all of it fixes interfaces that every later carrier must keep" (VOX-0002,
"Problem"); a carrier conformance suite, and later a loopback carrier that
encodes every word, hold later carriers to the same behaviour ("Testing every
carrier alike"). VOX-0001 says of `grow` across images that "Handlers do not
change" ("Vox and Seed").

**Objection:** The statuses the Plan names — success, `:failed`, `:cancelled`,
`:skipped` — each assert what happened. On every carrier after the first, the
commonest bad outcome is that the caller cannot know: the word may have run,
partly run, or never arrived (S3). Local admission is known atomically; a
socket write is not proof of remote admission, and waiting for an
acknowledgement of admission does not remove the uncertainty if the
acknowledgement is lost. After a disconnect or reset the caller sees the same
evidence whether the update never started or finished before the reply was
lost. The Plan has no status for that; no rule for what `abort`, after a
timed-out `vox-await`, means for the word it leaves pending; and nothing on
whether a word's identifier is unique, by whom, for how long, or whether a
serving endpoint suppresses a duplicate — the one mechanism that makes a retry
of an effecting word safe. Waldo and his colleagues' cautionary example is this
design: a queue whose caller, after time-outs, retries until it succeeds, and
finds requests processed "two, three, four, or more times", which only adding
request identifiers to the protocol can fix. Nor is idempotence enough by
itself: NFSv4.1 requires exactly-once execution even for idempotent writes,
because a delayed WRITE A retried and then overtaken by WRITE B can overwrite
B. Meanwhile the in-image carrier on which the interfaces are fixed cannot lose
a word, deliver one twice, or outlive its peer, and the loopback carrier only
encodes and decodes, so the conformance suite will certify the interfaces
against the one case that never occurs in it. "Handlers do not change" is the
claim the Note argues cannot hold: partial failure belongs in the interface,
not in an implementation's quality of service (C2, C9).

**Evidence:** VOX-D6, VOX-D7, VOX-D8, and VOX-D10 (the statuses); VOX-0002,
"Problem" and "Testing every carrier alike"; VOX-0001, "Completions" ("a peer
that restarts loses its in-flight words in the same way") and "Vox and Seed";
VOX-O17 (effect classes, not the lifecycle of an identifier). *A Note on
Distributed Computing*, on partial failure, and "The Myth of Quality of
Service". *NFSv4.1 (RFC 8881)*, §2.10.6 (exactly-once semantics, with the WRITE
A and WRITE B example), §2.10.6.1 (slots, sequence identifiers, and the reply
cache), and §2.10.6.5 (the reply cache persisted across restart). *Virtual
I/O Device (VIRTIO) Version 1.3*, §2.1.1: a driver "can't assume requests in
flight will be completed if DEVICE_NEEDS_RESET is set, nor can it assume that
they have not been completed". *The Psyche Architecture*, §8.8, lists a link
lost mid-chain and a node failing while others hold its capabilities among the
failure modes "the design still owes".

**Severity:** high

**Seed:** Write a request state machine before freezing the common interface:
local enqueue, known rejection, acknowledged acceptance, terminal result, and
outcome unknown, with a status for the last distinct from `:failed`. Make a
word's identifier a key for suppressing duplicates, scoped to a client and a
logical operation, with a stated retention window, where a service promises
deduplication, and make the record of execution consistent with the effect;
do not require every service to promise it. Offer a restart
that asks the serving endpoint what became of a word. Add a carrier that
injects faults — drop, delay, duplicate, reorder, peer death, loss before
admission and after effect but before reply — to the conformance suite before
the interfaces are frozen.

### VOX-DRAFT-critique-model-O3 — The default carrier deadlocks on the nested calls its first consumer makes, the test mode hides it, and nothing bounds a handler's time

**Rationale:** VOX-D9 models the carrier on NVMe's and io_uring's queue pairs:
the serving endpoint runs "a bounded set of worker threads, one by default",
taking words in order, and tests may run a carrier in an immediate mode, in
which the handler runs on the submitting thread. VOX-D7 rejects callbacks so
that failures reach the caller's own handlers, and gives `vox-await` a timeout
that "leaves the word pending". VOX-D10 keeps a chain on one worker to preserve
order. This avoids a thread per word and gives Seed the queue shape later
carriers implement; the Plan's first goal is that "Seed's branches can call
one another" through the in-image carrier (VOX-0002, "Goals").

**Objection:** A branch calls another through `grow` from inside its own
handler, as content branches call the clipboard and history branches, and a
commit's effects may call branches too (S1). With one worker, a handler that
submits a word served by its own endpoint and awaits it waits on a word queued
behind itself; a handler that submits into its own endpoint's full queue waits
for a place that only its own worker could free; two endpoints that call each
other deadlock both carriers; and more workers only raise the number of
simultaneous waits needed to exhaust a pool. The wait ends only at the timeout,
as a `vox-timeout` that reports a deadlock as slowness, with `wait-again`
restarts spinning on work that cannot progress, and the word stays pending, to
run later after its caller has given up. Immediate mode runs the nested handler
on the caller's thread and so cannot deadlock: the mode offered to tests is the
one that hides the fault, which is why VOX-D9's own Alternatives refuse it as
the default. Separately, nothing bounds how long a handler runs, no caller's
deadline reaches it, and `vox-cancel` does nothing once a word has started, so
on a one-worker endpoint one slow handler stops every word behind it. Catching
a handler's errors does not say who resolves the completions a worker held if
it actually exits (VOX-O24). Neither target mentions nesting, reentrancy, or
deadlock, as critique 2 verified by search (C4).

**Evidence:** VOX-D7, VOX-D9, and VOX-D10; VOX-0002, "Goals" and "Testing every
carrier alike"; VOX-O24; SEED-0009, "grow over Vox" (a handler is the next
submitter), "Clipboard and history as branches" (`grow` called from a content
branch), and "Effects as queued words" (calling other branches is an effect);
VOX-0001, "What would be new work" (`grow` submits to the in-image carrier
first). *gRPC: Deadlines*: a deadline propagated from an incoming call to an
outgoing one.

**Severity:** high

**Seed:** Decide reentrancy in the carrier protocol before the conformance
suite fixes carriers' obligations: run a word that a handler submits to its own
endpoint on the submitting thread, or let a waiting worker serve other words,
or forbid workers to await and say so, or name deadlock detection as a
carrier's duty. Carry a deadline in the word and make it visible to the
handler. Define which completions a supervisor resolves on worker loss. Add
nested and cyclic calls, and worker exit, on the threaded carrier to the
conformance suite; use immediate mode for functional tests only, not as
evidence of liveness.

### VOX-DRAFT-critique-model-O4 — The shared-memory carrier inherits a protection rule its software cannot enforce, and its threat model is one paragraph

**Rationale:** VOX-0001 makes shared memory between images "the first priority"
among carriers — "the Psyche model before Psyche hardware" — after NVMe's
queues, io_uring, and QDIO ("Carriers"). It imports two rules of the
architecture record's grid executive: shape travels in the word, never the
buffer, and "on submission the sender's write access to a buffer is withdrawn
until its completion" (§7.7, rules 1 and 3). Its Security Considerations add
that the region is protected by the operating system's permissions, and that a
decoder of shared memory "should copy a frame before decoding it, or the
carrier should guarantee that a submitted entry is not written until its
completion"; SPECOPS-0016 repeats both. VOX-O8 reserves the carrier's
organization, and VOX-D14 makes the word's fixed fields readable in place.

**Objection:** On Psyche, rule 3 is enforced by a principal above both peers:
"Basis revokes the Linux cell's write mapping to the exchange-buffer slot until
Basis/Exec returns it" — a page-table act by firmware neither peer can reach.
Between peer images in POSIX shared memory there is no such principal: each
peer maps the region and can rewrite anything in it, queue entries included.
The region's permissions keep outsiders out; they do not keep a peer honest. A
reduced-rights descriptor granted to the reader does not withdraw the writer's
existing mappings: Linux refuses a permanent write seal while any writable
shared mapping exists, and the seal that can be added later leaves earlier
writable mappings in effect. Copying a frame protects only the decoder's read
of that frame; it does not make the bulk region immutable, is not an atomic
view of a buffer still being written, and leaves unprotected a handler that
reads an exchange buffer twice — the double fetch the record's rule exists to
close. After a timeout, a lost completion, or a reset, reusing a slot also
needs proof that the previous consumer can no longer reach it, which neither
mapping permissions nor a queue completion gives. The documents assign the
carrier a guarantee only hardware above the peers can provide, name no software
mechanism for it, and commit the word format to in-place reading and patching,
the practice that needs the guarantee most. Beyond the double fetch, the threat
model omits what the record's "minimal doorbell" addresses — validating the
indices a peer writes, by accepting only a slot number checked against a fixed
range — and a peer that stops consuming or floods completions. The closest
current design, io_uring, has been the commonest target of kernel exploits
submitted to Google's reward program, and Google disabled it on ChromeOS and
made it unreachable to Android apps; those were flaws in the kernel code behind
the rings, not in the idea of a ring, but they show how dense the attack
surface of code serving a shared ring for a less trusted peer is (C7, C4).

**Evidence:** VOX-0001, "Carriers" and "Security Considerations"; VOX-D14;
VOX-O8; SPECOPS-0016, "Security Considerations"; *The Psyche Architecture*,
§7.7, rules 1, 3 (revocation is Basis's act), and 4 (the minimal doorbell);
*F_GET_SEALS(2const), Linux man-pages* (F_SEAL_WRITE refused with EBUSY while a
writable shared mapping exists; F_SEAL_FUTURE_WRITE leaves earlier writable
mappings effective); *Virtual I/O Device (VIRTIO) Version 1.3*, §2.4 (an
explicit reset); *Learnings from kCTF VRP's 42 Linux kernel exploits
submissions* ("60% of the submissions exploited the io_uring component", and
io_uring was used in all submissions that bypassed Google's mitigations).

**Severity:** high

**Seed:** Before the shared-memory carrier is built, its Plan names its
enforcement mechanism and its price: copy everything and give up in-place
words; flip page permissions per slot and pay the system calls; seal buffers
where the mapping discipline allows; or trust the peer explicitly and say what
a compromised peer can then reach. Name two profiles if needed — cooperative
shared memory, and a boundary with private or enforceably immutable inputs —
and fall back to a copying carrier where the stronger guarantee cannot be
enforced. Specify who may write each descriptor, completion, and buffer in
each state, how publication becomes visible, and what proves quiescence before
reuse. Start the threat model from the doorbell rule: the only thing a peer
writes that the other side acts on is a slot number checked against a fixed
range. Revisit VOX-D14's in-place word with that decision.

### VOX-DRAFT-critique-model-O5 — Canonical bytes need a value model independent of the implementation: the fixnum boundary gives one integer two encodings

**Rationale:** VOX-0001 promises that "Equal values encode to identical bytes",
so that payloads are comparable, hashable, and replayable, and that canonical
bytes "outlive their writers" in signed Annals claims ("The encoding").
VOX-D12 lays the type codes out on the architecture record's nibbles, and
VOX-0001's table of value kinds gives the fixnum an immediate code and the
bignum a heap-reference one. VOX-D13 keeps float widths and negative zero and
folds NaNs by width. The encoder "chooses each node's tag from the value"
(VOX-0002, "The codec's step").

**Objection:** Which integers are fixnums is implementation-defined: the
standard requires only that `most-positive-fixnum` be at least 2^15 − 1; it is
2^62 − 1 on SBCL for x86-64; a Psyche register carries a full 64 bits. An
encoder that chooses the fixnum code by the value's Lisp type therefore gives
one value two encodings across implementations, breaking the format's first
promise and, with it, the cross-implementation log, hash, and signature the
canonical form exists to carry (S5). No target fixes a boundary of the format's
own, and SpecOps's probe has a `:fixnum` tag and no bignum. More broadly,
"equal values" is not a test until Vox says which distinctions count:
legitimately it distinguishes `3` from `3.0` and `0.0` from `-0.0`, which
Lisp's numerical equality does not. CBOR, VOX-0001's model for canonical rules,
puts the integer boundary at a width of the format, never uses a bignum where a
basic integer will do, and makes every protocol state its choices for small
integers in bignum form, signed zero, numeric equivalence, and NaNs. Type
preservation is therefore a promise about a defined interchange domain, not
about all Lisp values (C6).

**Evidence:** VOX-D12 and VOX-D13; VOX-0001, "The encoding" (the claim and the
table of value kinds); VOX-0002, "The codec's step"; *Common Lisp HyperSpec*,
Type FIXNUM ("Exactly which integers are fixnums is implementation-defined"),
`most-positive-fixnum`, and the examples `(= 3 3.0)` and `(= 0.0 -0.0)`; the
experiment in Method (`most-positive-fixnum` is 2^62 − 1 on SBCL 2.3.4);
SPECOPS-0016, "A walker over a node, today" (the probe's `:fixnum` branch) and
"Honest Limits" (bignums not probed); *Concise Binary Object Representation
(CBOR), RFC 8949*, §3.4.3 and §4.2.2.

**Severity:** high

**Seed:** Specify normalized Datum and its equivalence first, in the format's
own terms. Use one wire integer kind, written minimal whatever its size, or a
split by magnitude fixed by the format and independent of any implementation's
fixnum range; likewise one kind for each float format, whether or not the
implementation boxes it. Require golden vectors produced and checked by more
than one implementation before anything is signed or stored.

### VOX-DRAFT-critique-model-O6 — The Datum limits bound counts, not bytes, magnitudes, or copies

**Rationale:** VOX-0001 bounds Datum in "depth, length, and total size" and
requires that a limit be "checked before what it bounds is allocated"
("Payload profiles"; "Security Considerations"). VOX-D11 sets defaults — a depth
of 64, 65,536 elements in a list or vector, 1,048,576 characters in a string,
and 1,048,576 values in all, provisional until measured — and holds that "the
in-image stage must refuse what the codec would refuse". VOX-D4 copies every
payload at submission and every result at completion, because branches change
their input destructively. VOX-D15 has the decoder check "integers' values
against its limits", and SpecOps budgets the units each read consumes
(SPECOPS-D144).

**Objection:** No default bounds size. Unless a string's characters count as
values, which VOX-D11 does not say, a payload of a million strings of a million
characters each passes every limit — on the order of 10^12 characters, some
four terabytes in SBCL's strings — and `copy-datum` copies it whole before any
handler sees it. An integer is one value however large; VOX-D11 gives no limit
on its magnitude for VOX-D15 to check against, SpecOps's layer bounds an
LEB128's units, not its value, and a ratio is two such integers whose storage
and arithmetic grow with them. SpecOps's budget counts source units, not
retained results or peak allocation, and the codec's intermediate plists are a
second allocation (SPECOPS-D138); the in-image stage, which Seed uses first,
has no budget at all. Nor do the limits price copying: the in-image carrier's
precedent, Erlang, exempts large binaries from copying, but within one image
exchange buffers are out of scope, so legal payloads at VOX-D11's limits cost
megabytes of allocation twice per crossing, per word of a chain, on a default
of one worker. At Seed's branch sizes the copy is cheap, as SEED-0009 says; the
finding is that nothing bounds what a payload may cost, only what it may
contain (S4, C5).

**Evidence:** VOX-D4, VOX-D11, and VOX-D15; VOX-0001, "Payload profiles" and
"Security Considerations"; VOX-0002, "Scope and Non-Goals" (exchange buffers
out of scope in-image) and "Prior Art" (the Erlang row); SPECOPS-0016,
"Security Considerations" ("An integer's value is not bounded") and
SPECOPS-O66; SPECOPS-D138 and SPECOPS-D144; SEED-0009, "Copy semantics within
one image".

**Severity:** high

**Seed:** Add a limit on total size to the profile — in encoded octets, or in
characters and integer bits — checked by `check-datum` and set from the same
value as the codec's read budget, and a limit on an integer's length in bits.
Say whether characters count toward "values in all". Charge source bytes and
decoding or copying work separately. Either keep in-image payloads small by a
limit on cost, or give the in-image carrier exchange buffers of its own.
Measure live bytes, allocation, and latency under mixed bulk and control
traffic.

### VOX-DRAFT-critique-model-O7 — A recognized operation is not authority to perform it: a word carries no authority, so every endpoint is a confused deputy

**Rationale:** VOX-D6 gives a word an identifier, an operation named by a
keyword, a Datum payload, buffer references, and flags, and resolves the
operation only through the serving endpoint's table, so that a name from
outside selects code only through that table. VOX-0001 assigns authentication
to the carrier (VOX-O9), expects buffer references to become capabilities
later ("The correspondence"), and requires words that change policy to "carry
authority of their own" ("Security Considerations"). The Plan deliberately
leaves authentication out of the first carrier. VOX-D5 notes that "endpoints in
one image may serve different peers".

**Objection:** Deferring a handshake is reasonable; deferring the dispatch
interface's notion of authority is not the same thing. An operation table
answers what can run, not for whom or on which object. An endpoint that serves
several peers holds the union of the authority its handlers need, and a word
arrives with no authority of its own, only the carrier it came by: whatever a
handler does, it does with the endpoint's authority on behalf of whichever
peer asked — the confused deputy, which Hardy traces to a program acting with
"authority stemming from two sources". A client allowed to read catalog entries
must not thereby be allowed to edit another editor's session, cancel another's
request, or write a referenced region (S4). Authenticating the carrier answers
who is connected, not whether this peer may invoke this operation on this
record, and a word relayed by an intermediate endpoint (S1) loses even that.
Origin already separates permission to open a socket from per-dispatch checks
of effect and tier, and the operating system's prototypes separate
authentication, grants, and enforcement. The architecture record's word
carries "references and capabilities"; Vox's has no field for authority, and
VOX-D14 fixes the word's layout before one is designed. Adding authority to a
fixed-width word, and to every handler's signature, is the change hardest to
make once Seed, Origin, and Stacks have adopted the protocol, and a working
in-image handler is a poor template for the network boundary (C7, C9).

**Evidence:** VOX-D5, VOX-D6, and VOX-D14; VOX-O9 and VOX-O15; VOX-0001,
"Security Considerations" and "The correspondence"; ORIGIN-D25 (effect and
tier enforced per dispatch) and ORIGIN-D33 (tier pinned by the listener, apart
from permission to open the socket); *The Psyche Operating System*, §7.14
(Roster authenticates, Charter grants, the application enforces; capabilities
between processes and hosts as tokens "checked by the receiving service");
*The Psyche Architecture*, §5 (the word's "references and capabilities") and
§7.7 (a Linux cell's queue pair "limited to capabilities granted to the Linux
cell"); *The Confused Deputy*.

**Severity:** high

**Seed:** Reserve an endpoint-owned call context and an authorization hook now,
and a field for authority in the word — a token or capability reference,
checked per operation by the serving endpoint, empty or synthetic in the
in-image stage — so that Charter's tokens can fill it later without a change of
format. Let `define-operation` declare the authority an operation requires.
Test independent decisions for operation, target or session, buffer access,
and cancellation.

### VOX-DRAFT-critique-model-O8 — Datum carries plain data, not typed objects: the per-interface format the model means to retire returns as unchecked plist vocabularies

**Rationale:** The steward's case is that conventional systems serialize
between modules with JSON, CSV, and protocol buffers, designing "bespoke JSON
formats for every API", and that Vox replaces them with "a single format and
protocol that preserves types in transit", whose translation "is deterministic
and works the same way for all Lisp data". VOX-0001 makes serialization "the
redundant mechanism to derive" ("Motivation"), separates format from
vocabulary ("Vox and Seed", the paragraph "A format, not a vocabulary"), and
reserves the version of a vocabulary apart from the format's (VOX-O18). VOX-D3
fixes Datum as numbers, characters, strings, keywords, `T`, `NIL`, symbols of
registered packages and their descriptors, proper lists, and general vectors,
and refuses structures and instances; the Instances profile, which would carry
a program's own classes, is "off unless enabled", and its versioning is
"deferred, not solved" ("Honest Limits").

**Objection:** What crosses under the only profile the Plan builds is JSON's
data model with exact numbers, characters, and symbols added. A program's own
types do not cross: they are taken apart into keyword lists on one side and
rebuilt on the other by code written for each operation — the per-interface
format under another name. Vox fixes the syntax of the plist and leaves its
schema — which keys, which kinds of value, which are required — to each
handler, unchecked. The Plan's own sketch shows it: the `:quote` handler takes
its payload apart with `destructuring-bind (&key symbol)`, which gives `NIL`
for a missing key without complaint and, for a misspelt one, signals an
implementation-internal error that crosses as a generic failure. VOX-0001
concedes the point — "a receiver validates meaning, against its own vocabulary,
and that check is the guarantee" — but nothing in the model gives a vocabulary
a definition, a place, or a check. Two releases can agree on the bytes of a
plist and disagree on a field's units, its required keys, or the effect its
branch performs (S6); an old log entry can be perfectly readable and no longer
reproducible, because its handler, state, or dependencies changed, and Seed's
event log records neither; and a format version in a live frame tells an
offline reader nothing about how to interpret a stored claim. What Vox removes
is real but narrower than claimed: redundant value codecs, lossy numbers,
strings standing in for symbols, and escaping designed per format — not
per-vocabulary validation, evolution, or the bindings foreign clients need
(C1).

**Evidence:** VOX-0002, "A sketch of use", and the experiment in Method
(`destructuring-bind`); VOX-D3; VOX-O18; VOX-0001, "Vox and Seed" and "Honest
Limits"; SEED-0026, "Vocabularies and Formats" ("Vox's profiles bound the form
of what arrives; only a vocabulary bounds its meaning"); SEED-O118 (a branch's
input shape not yet declared); SEED-0009, "Payload profiles and what crosses
the wire" ("sending the `fx`/`dx` data as Datum and rebuilding") and "The event
log" (branch, session, time, and input, but no handler or schema version).
Against these stand the program's claims: *Strategic Positioning*, §2 ("when
typed objects cross every boundary intact, mismatches of representation —
parsing, schema drift, lost type information … — cannot arise") and §10.9,
whose exam for this stage is to carry "typed objects between images … with no
conversion at the boundaries"; *The Psyche Architecture*, §1.2 ("no API
contract to keep synchronized between client and server"). *CBOR Object
Signing and Encryption (COSE): Structures and Process (RFC 9052)*, §4.4, as a
precedent for defining what a signature binds apart from how a message is
delivered.

**Severity:** high

**Seed:** Give the vocabulary a home in Vox: `define-operation` declares its
payload's shape — keys, kinds of value, required and optional, open or closed
— checked by the serving endpoint before the handler runs and reported by a
`describe`, after Impulse's mandatory `describe` (SEED-0026, "What Origin
adds"; SEED-O118). Take one Seed vocabulary through an actual upgrade: stable
operation and schema identifiers, defaults, a policy for unknown optional
fields, and tests for old and new peers and migrated logs. Give signed claims a
self-describing, versioned domain with their original bytes kept and an offline
verifier. Decide separately whether Seed's event log is to be an audit log, a
means of deterministic reconstruction, or a record for re-executing live
effects. Restate VOX-0001's claim, and the strategy's exam, as what Datum
gives: one syntax and exact values at every boundary between Lisp images, with
schemas still to be declared.

### VOX-DRAFT-critique-model-O9 — A completion no one awaits has no owner, and bounded queues make that a stall

**Rationale:** A carrier is a queue pair, a submission queue and a completion
queue, after NVMe, io_uring, and QDIO (VOX-D6, VOX-D9). `vox-submit` "returns
its completions as soon as the words are queued", and the effects executor
"submits a chain and need only learn whether it succeeded" (VOX-D7). A
notification is "a word with no completion awaited" (VOX-0001, "Vox and
Impulse"). VOX-D10 gives every skipped word a completion of its own.

**Objection:** A completion no one awaits still arrives on the completion
queue, and the documents give it no owner. If the submitting side does not
drain — a caller that submits and walks away, an executor that polls only at
the end of commit, a notification by construction — then on a bounded
completion queue the serving workers block writing completions, the submission
queue fills behind them, and `vox-submit` times out: the bounded queue moves
the stall to the completion side rather than preventing it. VOX-O23 asks what a
full submission queue does and never asks the completion side; no document says
who discards an unawaited completion, whether the completion queue may be
unbounded when the submission queue is bounded, or what the carrier owes a
submitter that has stopped listening. Nor is it stated whether a chain larger
than the queue, or one submitted when the queue fills partway, is admitted all
or nothing, and a full submission queue does not account for the copies its
waiting submitters already hold. On Psyche a completion is a page the
controller's own DMA resolves and hardware drains nothing; a software queue
pair must, and its contract is unwritten (C4, C5).

**Evidence:** VOX-D6, VOX-D7, VOX-D9, and VOX-D10; VOX-0001, "Vox and Impulse"
and "Completions"; VOX-O23 (the submission side only); absence of a rule for
draining or abandonment verified by critique 2's search of both targets; *The
Psyche Architecture*, §5 (completion objects written by the controller).

**Severity:** high

**Seed:** State the completion queue's contract before the conformance suite
fixes it: drained by the carrier for unawaited words, or bounded with an
eviction status the completion reports. Reserve completion capacity as part of
admission. Admit a chain all or nothing, and refuse one that cannot fit.

### VOX-DRAFT-critique-model-O10 — Symbol resolution makes a payload's meaning depend on the receiver's registry, and a failure to resolve is silent

**Rationale:** VOX-D5: keywords, `T`, and `NIL` always resolve; each endpoint
keeps a registry of packages; an external symbol of a registered package
crosses as itself, and any other symbol as a `symbol-descriptor`, never
interned; "The receiving endpoint's registry decides". The rule keeps senders
from filling the symbol table, the lesson of Erlang's atom table, and lets Seed
send the names of Classic's classes with their packages (SEED-O112).

**Objection:** The same bytes decode to different values at different
receivers, and at one receiver over time. A symbol exported by the sender's
version of a package but not the receiver's, or one from a package not yet
registered, arrives as a descriptor; no error is signalled, and a handler that
compares with `eq` or dispatches with `case` on the symbol it expects simply
takes another branch (S6). Canonical bytes are promised to make Seed's event
log "replayable", but a replay decodes under the registry in force when it
runs, so a log replayed after a package has been registered, or a symbol
exported, yields different values from those it held when written. Nor does
the Plan say whether a descriptor re-encodes to the same bytes as the symbol
it names, which decides whether a payload relayed through an image that lacks
the package keeps its hash and signature (S5). Re-encoding a materialized value
is then not a stable test of canonical form. This is schema drift again
(VOX-DRAFT-critique-model-O8), in the one place where Vox does resolve meaning,
and stable wire names need to be distinguished from endpoint-local resolution
(C6).

**Evidence:** VOX-D5; VOX-0001, "Payload profiles" (the paragraph on symbols),
"The encoding" ("Canonical bytes outlive their writers"), and "Vox and Seed"
(the event log); SEED-O112.

**Severity:** high

**Seed:** Fail closed by default: an endpoint refuses a symbol it cannot
resolve unless the operation declares that it accepts descriptors. Specify that
a descriptor and the symbol it names encode identically. Have an event log
record the registry under which each entry was decoded, or log descriptors
only.

### VOX-DRAFT-critique-model-O11 — The format has no specification or second implementation apart from one library, and its codec waits, unmeasured, on another project

**Rationale:** The architecture record calls the binary word format "the
hardware specification" and its test suite "the hardware's golden reference"
(§11). VOX-D1 builds the codec once, on SpecOps's recursive manifests at
release 0.3.0, and writes no walker, since one first "would be written twice";
the coupling is mutual by design (SPECOPS-D148, SPECOPS-D153). VOX-D12 keeps
the code assignment as "one table in Vox's source, later described in a
Reference"; the codec's step ends in golden encodings "meant to outlive the
implementation" and a loopback carrier (VOX-0002, "The codec's step"). VOX-D15
asks SpecOps to check minimal LEB128 and truncation, and keeps the profile's
checks in Vox.

**Objection:** A file of encodings produced by an implementation records what
it does, mistakes included; it is not a document against which the
implementation can be found wrong, and a loopback carrier can agree with itself
while disagreeing with a second implementation. The readers that must agree
with Vox's bytes are not all this library: the Vox controller in FPGA logic,
the Annals' verifiers on commodity systems, and the hosted languages, whose
bindings "convert their data to and from Vox payloads". The program's own
remedy for a core everything depends on is "an open specification that allows
independent implementations". Built through another project's macro layer, the
reference's behaviour at the edges — which LEB128 forms it accepts, which
truncations it catches — is partly SpecOps's and still open there. Checks after
conversion work only if the parser kept the evidence: a decoder that reads
every NaN as `:nan`, as SpecOps's interface does on implementations other than
SBCL, cannot tell the canonical bit pattern there or report the original bits
as VOX-D13 intends, so settling the two named SpecOps questions is necessary
but not sufficient. The double-writing argument is half right: the recursive
path still leaves Vox a conversion from plists to values, so Vox writes
value-building code either way, and adds a full intermediate materialization of
every payload, unmeasured. The walker VOX-D1 declines is the cheapest second
implementation there will be; SpecOps itself requires its converted writers to
be checked independently of their manifests, because a field misplaced in a
manifest is misplaced in both directions. And the schedule is two projects
waiting on each other, with no written fallback if 0.3.0 slips (C6, C9).

**Evidence:** VOX-D1, VOX-D12, VOX-D13, and VOX-D15; VOX-0002, "Problem", "The
codec's step", and "Scope and Non-Goals" (the codec waits on SpecOps);
VOX-0001, "Vox and SpecOps" (reading gives plists); SPECOPS-D138, SPECOPS-D148,
SPECOPS-D153, SPECOPS-D154, and SPECOPS-D160; SPECOPS-0007,
`decode-float-bits`; SPECOPS-0016, "A walker over a node, today", "What the
layer offers Vox, and what it leaves", and "Honest Limits" ("Nothing is
measured"); *The Psyche Architecture*, §11; *The Psyche Operating System*, §8.3
and §8.4; *Strategic Positioning*, §8 (risk 7) and §10.7.

**Severity:** medium

**Seed:** A Spec, in Compass's `Spec` genre, of the Datum encoding and its
canonical rules, written before the golden file and the source of it. A small
walker kept beside the manifest codec as a differential oracle, and a corpus
of encodings and refusals derived by hand now. SpecOps's readiness stated as a
list of tested properties — float bits visible before materialization, exact
consumption of a body, limits enforced before expensive conversion — not a
release number. A measured comparison of the walker and the recursive
manifest at VOX-D11's limits, and of a minimal reference against a restricted
deterministic-CBOR binding on the same corpus, recorded before the format is
frozen, with any Lisp distinctions the latter would need as explicit tags. A
written fallback if 0.3.0 slips.

### VOX-DRAFT-critique-model-O12 — The word's width, its single layout, and the code table harden before the fields, the carriers, and the value model that justify them

**Rationale:** VOX-D14 fixes one word layout for every carrier, after the CCW's
fixed record, because a word in a queue in shared memory "is read in place and
may be patched, which needs fixed widths" (VOX-D14, Context, answering the
question SpecOps raised in SPECOPS-O63); frames differ by carrier.
VOX-D12 assigns type codes now, laid out on the architecture record's nibbles,
because "the codec needs codes, and a provisional table is the proposal",
offered to the record for adoption. Both are provisional — format version 0,
revisable until the format is frozen. One layout reduces translators and can
make a good reference if the carriers' needs align.

**Objection:** The provisional label does not soften the sequencing. IBM fixed
the CCW after the channel existed; NVMe and io_uring fixed their command
entries against real hardware queues. Here the reason for fixed width belongs
to a carrier the Plan excludes from its scope and whose organization is open
(VOX-O8), and the word's fields are open too: VOX-D14 itself defers them
(VOX-O21, VOX-O11). The size of a fixed record is what cannot grow without a
new version, and candidates the Plan does not mention arise from this critique
alone: an authority field (VOX-DRAFT-critique-model-O7), a deadline
(VOX-DRAFT-critique-model-O3), and a key for suppressing duplicates
(VOX-DRAFT-critique-model-O2). The reason given — patching in place in memory a
peer can write — is the pattern VOX-0001's Security Considerations advise
against; if a word is copied before it is read, a layout with lengths costs one
more pass, and fixed width reduces to unmeasured speed. A ring needs
publication and ownership rules, alignment, and local handles; a stream needs
framing and negotiation, and cannot resolve a same-host region because the
fixed header arrived intact: hardening one layout before trying those paths
encodes one carrier's costs in another. IBM's own channel programs are not
submitted unchanged across settings: z/OS translates a virtual channel program
into a real one, copying the CCWs and fixing the buffers; virtio negotiates
features and defines split and packed rings over separate transports. The same
inversion governs the codes. VOX-D12 assigns the table while VOX-O20 is open —
complex numbers and non-simple arrays may yet join Datum — and the code space
inherits a wall from a hardware vocabulary whose byte values the record never
fixed. A tag says how a value is held in a heap; a wire format needs to say
only what the value is. Once signed data depends on the codes, the record's tag
assignment, which serves the tag ALU's classifier and dispatch, inherits a
constraint from a wire format, and the adoption path is one-way, with no stated
course if the record declines or assigns differently. The Plan's own Risks name
the failure mode: provisional codes "may harden by use before they are
reviewed" (C9, C6).

**Evidence:** VOX-D12 and VOX-D14; VOX-O8, VOX-O11, VOX-O20, and VOX-O21;
VOX-0002, "Scope and Non-Goals" (the shared-memory carrier and its regions
excluded) and its Risks; VOX-0001, "Security Considerations" and "The three
things Vox carries" (region references are same-host in software); VOX-O7
(large stream payloads open); SPECOPS-0016, "Security Considerations"; *The
Psyche Architecture*, §3.2 (the nibble structure and its instance-header range)
and §3.3; *IBM z/OS 3.1: CCW Channel Program* (EXCP's translation of a virtual
channel program); *Virtual I/O Device (VIRTIO) Version 1.3*, §2.2, §2.7 and
§2.8, and §4.1 to §4.3.

**Severity:** medium

**Seed:** Specify the logical word apart from its bindings, and compare a
common fixed prefix with a ring-native binding and a length-delimited stream
binding on the same calls. Leave VOX-D14 provisional until the word's fields
are listed, and reserve room in the fixed part for a version and an extension
length. Give the scheduler explicit locality and bulk capabilities, and test
that an unsupported route rejects work before execution rather than silently
copying a large buffer. Assign the codes once the value model is closed, keep
the mapping to Psyche's tag families as a table in the promised Reference so
each can change without the other, and state what the software format does if
the record does not adopt the table.

### VOX-DRAFT-critique-model-O13 — Datum is defined by Lisp's types, not by what the wire can carry: the in-image stage accepts what the codec cannot encode, and the UTF-8 rule is a dependency's behaviour

**Rationale:** VOX-D3 accepts characters and strings without further condition.
VOX-0001 writes strings as UTF-8 ("The encoding"), and VOX-D2 takes Babel for
it, as SpecOps's WebAssembly module does (SPECOPS-D161). VOX-D11 requires the
in-image stage to refuse what the codec would refuse, and VOX-0001 requires the
encoding to be canonical on reading as well as writing. VOX-D13 settles the NaN
rule because implementations disagree, and VOX-D15 lists the decoder's own
checks: integers' values, NaNs, symbols, and tags.

**Objection:** A Common Lisp character need not be a Unicode scalar value. On
SBCL, `(code-char #xD800)` is a character, a lone surrogate, and a string
holding it passes VOX-D3. UTF-8 cannot encode it: RFC 3629 prohibits encoding
U+D800 to U+DFFF and requires decoders to "protect against decoding invalid
sequences". Babel encodes the string anyway, to `ED A0 80`, and then refuses to
decode its own output, so a payload the in-image carrier accepts and delivers
is written by the codec as invalid UTF-8 and refused by Vox's own decoder, or,
with a lenient decoder, read back as something else. Babel does refuse
overlong, surrogate, and truncated input today, but that is a dependency's
behaviour, not a rule of the format: VOX-0001's checklist for a canonical
decoder and VOX-D15 never mention the string encoding, and SpecOps's probes
left Babel's handling of malformed input untested. The same seam shows at other
edges. VOX-D3 copies a NaN with whatever payload it holds, which VOX-D13
rewrites to one canonical NaN on the wire, so the in-image carrier and the
codec deliver different values. VOX-D15's list omits rationals, which must
arrive in lowest terms with a denominator greater than one, as Lisp represents
them; `4/2` or `2/4` on the wire would otherwise read as `2` and `1/2`, two
encodings for one value (C6).

**Evidence:** VOX-D2, VOX-D3, VOX-D11, VOX-D13, and VOX-D15; VOX-0001, "The
encoding" and "Vox and SpecOps" (the checklist for a canonical decoder); the
experiment in Method (*SBCL 2.3.4*; *Babel*); *UTF-8, a transformation format
of ISO 10646 (RFC 3629)*, §3; *Common Lisp HyperSpec*, §12.1.3.2; SPECOPS-0016,
"Honest Limits" ("Strings are ASCII in the probes; UTF-8, and Babel's handling
of malformed input, are not tested here").

**Severity:** medium

**Seed:** Define Datum's domain by the wire: characters are Unicode scalar
values, and `check-datum` refuses any other. State a UTF-8 strictness clause in
the format, as VOX-D13 states the NaN rule, with overlong, surrogate, and
truncated encodings in the golden suite. Canonicalize NaNs in the in-image
stage as the codec does, and require rationals in lowest terms. Make the
decoder's canonical check a re-encoding of what it read, compared octet for
octet with its input, which catches every form the encoder would not produce
without having to list them.

### VOX-DRAFT-critique-model-O14 — Datum refuses shared conses that ordinary code and the file compiler produce, on a ground it accepts for strings

**Rationale:** VOX-D3 refuses a cons reached twice, "as structure shared like a
graph's", because copying it as a tree would show the receiver "a different
shape from the sender's"; but it copies apart a string or vector reached twice,
since "two equal literals may be one object without the programmer's meaning
it", as "a compiler may make of two equal literal strings".

**Objection:** The same is true of conses. `append` copies every list but the
last, which "is not copied; it becomes the cdr" of the result, so two plists
built by appending to one list of defaults share their tail — idiomatic Lisp,
and a natural way to build Seed's plists. And the file compiler may coalesce
any two similar literal objects other than symbols and packages, conses
included, so a payload that quotes two equal lists may be refused in compiled
code and accepted at the REPL. The rule cannot tell intended sharing from
incidental sharing, and in plists the incidental kind is the common one: it
refuses payloads whose authors meant no sharing, depending on how they were
built or compiled, while the reason VOX-D3 gives for leniency with strings
applies to them word for word (S1, C1).

**Evidence:** VOX-D3; *Common Lisp HyperSpec*, Function APPEND and §3.2.4.4
("any two literal objects in code being processed by the file compiler may be
coalesced if and only if they are similar"); the experiment in Method.

**Severity:** medium

**Seed:** Treat a repeated cons as VOX-D3 treats a repeated string — copied
apart, each occurrence counted against the limits, which also bounds the
expansion of a heavily shared structure — and refuse only cycles; or keep the
refusal, and have the condition say that the sharing may be incidental and name
`copy-tree` as the remedy.

### VOX-DRAFT-critique-model-O15 — The failure detail's default discloses, and can hang the worker, before its question is answered

**Rationale:** VOX-D8 crosses failures as data, after Impulse (ORIGIN-D24),
with error detail built by "a generic function on the serving endpoint, whose
default gives the class name and the condition's printed message". What the
detail should disclose is deliberately left to VOX-O22, which also notes the
report-function hazard and sketches a remedy.

**Objection:** The roadmap delivers failures as data in its third step while
the disclosure question is open, so the first implementation ships the leaky
default. SEED-0026 warns that "An error that crosses a boundary can reveal what
lies behind it", and a condition's class name and printed message reveal the
serving image's packages, its condition hierarchy, and often its data, to any
caller with leave to submit a word. The liveness fault is worse than the leak:
building the default runs the condition's report function, which VOX-O22 itself
notes "may itself signal an error, or loop, while the failure detail is being
built" — on the serving endpoint, in a worker, where a signal or a loop holds
the carrier's only worker (VOX-DRAFT-critique-model-O3, reached from another
cause). The Plan elsewhere settles a rule before the stage that needs it, as
VOX-D13 does for NaNs; the failure default should follow the same order (C2,
C4, C7).

**Evidence:** VOX-D8 and VOX-D9; VOX-O22; VOX-0002, "Roadmap", step 3;
SEED-0026, "Security Considerations", topic 10.

**Severity:** medium

**Seed:** Answer VOX-O22 before roadmap step 3, taking its own sketch: the
class name by default, messages disclosed only by an endpoint that chooses to,
printed under a handler with a bound on length. Return stable public failure
codes by default, and keep diagnostic reports local unless explicitly
disclosed.

### VOX-DRAFT-critique-model-O16 — The reliability credited to the channel model came from machinery the model leaves out; what it keeps is remote procedure call over queues, and that field's prior art is missing

**Rationale:** The steward chose the CCW pattern "because it was designed as an
autonomous I/O framework for a computer system designed to offer high
throughput with the best possible reliability and availability". VOX-0001 keeps
four things from it — a descriptor carried out by another engine, chains that
save round trips, precise status for every operation, and independence from
transport ("What Vox keeps") — and departs from it by making operations
semantic, resolved "by the endpoint that serves it, wherever that endpoint is"
("Where Vox departs"). Its Honest Limits concede that the software Vox "gains
the model's structure, not its isolation or its performance".

**Objection:** The channel subsystem's availability did not come from the CCW.
It came from path management — a device reachable over "as many as eight
different channel paths", the subsystem choosing an available one — from
dynamic reconnection, from path recovery, and from dedicated processors. A Vox
carrier is one queue pair between two endpoints, with no second path, no
failover, and no recovery. The Honest Limits name isolation and performance as
what the software Vox loses, but not availability, the property the steward
chose the model for. Of what is kept, device independence is the one thing the
Survey admits the channel interface "never had across device types", and an
operation named by a keyword and resolved through the server's table is a
remote procedure call. The lineage therefore supplies vocabulary — chains,
status apart from sense data, program-controlled interruptions, suspend and
resume — while the problems the software Vox will meet are those of remote
procedure call (VOX-DRAFT-critique-model-O1, VOX-DRAFT-critique-model-O2,
VOX-DRAFT-critique-model-O3), whose literature VOX-0001's Prior Art does not
weigh: not the Note on Distributed Computing, not CORBA — which the
architecture record itself names as the precedent for typed transport in
software, failed because it "tried to impose type preservation in software atop
type-ignorant hardware" (§1.2), a description of the software Vox before Psyche
— and not the propagation of deadlines in current RPC systems (C8).

**Evidence:** *z/Architecture Principles of Operation*, chapter 1 (dynamic
reconnection; "as many as eight different channel paths"); *The Psyche
Architecture*, §1.2 and §8.8 (Z's "path groups, alternate pathing, sysplex
failure isolation", of which "Psyche would need analogs"); VOX-0001, "What Vox
keeps", "Where Vox departs", "Honest Limits", and "Prior Art"; VOX-D6 and
VOX-D9; *A Note on Distributed Computing*; *gRPC: Deadlines*.

**Severity:** medium

**Seed:** Keep the channel vocabulary, but justify each borrowed mechanism by
the property it buys in software; add the failure semantics of RPC and actor
systems to VOX-0001's Prior Art; say why Vox escapes the fate the record
ascribes to CORBA; and decide, for the shared-memory and socket carriers,
whether an endpoint may be reached by more than one carrier, the software
counterpart of a path group.

### VOX-DRAFT-critique-model-O17 — Impulse's cancellation and notifications are more than queued words naming an identifier

**Rationale:** VOX-0001, "Vox and Impulse", maps requests to words, replies to
completions, notifications to words with no completion awaited, and
cancellation frames to control words naming the word they cancel. The benefit
is layering: Impulse keeps its vocabulary and gains carriers. VOX-D7 chooses
withdrawal before execution for the first carrier and does not interrupt a
running handler.

**Objection:** These mappings do not yet preserve the semantics of a running
operation or a subscription. Impulse keeps cancel and unwatch as transport
control frames acted on by the read loop, precisely because a dispatched verb
queued behind work "could not guarantee timely delivery". If control is served
by an occupied data worker, the cancellation cannot reach the running handler
in time, and even a priority queue does not free a worker (S8). Vox need not
implement Impulse's cancellation itself, but an adapter must be able to deliver
control independently of the data path, and to send several correlated
progress messages with bounded buffering. The mismatch is an integration gap,
not a defect of a Plan that does not yet implement Impulse; it matters because
VOX-0001 already calls for protected control traffic (C9, C4).

**Evidence:** VOX-0001, "Vox and Impulse" and "Security Considerations"
(control traffic policed by class); VOX-D7 and VOX-D9; ORIGIN-0008, "One
abstraction, two streams" (notifications keyed by the original request;
cancellation at safe points during dispatch); ORIGIN-D56 (the request
identifier as the cancellation token; cancel and unwatch as control frames read
inline).

**Severity:** medium

**Seed:** Keep Impulse's codec and stream path as the baseline. Compare an
opaque Impulse stream over Vox with a native adapter that has an independent
control path and explicit credits for notifications, and make watch, progress,
and cancel under load a compatibility gate before replacing anything (VOX-O10).

### VOX-DRAFT-critique-model-O18 — A typed array header is not a portable raw-array layout, and the Arrays profile is designed without the de facto standard for the job

**Rationale:** VOX-0001's Arrays profile carries specialized arrays "as raw
blocks after a typed header of element type, rank, and dimensions"; large
arrays on one host travel instead as exchange buffers, never serialized ("The
three things Vox carries"); VOX-O12 asks how array blocks should be aligned "so
that a receiving image can use them in place". VOX-D13 gives scalar floats a
precise rule. The Prior Art weighs Cap'n Proto and FlatBuffers for reading in
place. This is a credible way to make charts cheaper to move.

**Objection:** Shape and element type alone do not fix a block's byte order,
packing, or the order of its dimensions. The scalar NaN rule does not say
whether a raw float array normalizes its NaNs or keeps every bit; applying it
everywhere could force a scan or copy that an in-place path would avoid.
Alignment cannot make a portable Lisp array view out of every mapped buffer:
the model needs to distinguish an interchange representation from an opt-in
native view. CBOR's typed-array tags define both byte orders and both
dimension orders and leave the deterministic choice to the protocol using
them. And Apache Arrow answers the question across languages: buffers aligned
and padded to 8 or 64 bytes, an interprocess format that reconstructs data
"without need for memory copying", and a C data interface whose goals include
zero-copy sharing between runtimes in one process, to avoid "yet another
marshalling layer". VOX-0001 cites neither. Choosing the header and alignment
compatible with Arrow's buffers would let a chart's data reach tools outside
Lisp, on the grid or a commodity host, without a copy or a converter (S7, C8,
C6).

**Evidence:** VOX-0001, "Payload profiles", "The three things Vox carries", and
"Prior Art"; VOX-O12; VOX-D13; SPECOPS-0016, "An array header" (an octet body
and a redundant length checked against the dimensions, not direct access);
*CBOR Tags for Typed Arrays (RFC 8746)*, §1 and §3.1; *Apache Arrow Columnar
Format*, "Buffer Alignment and Padding" and "Serialization and Interprocess
Communication (IPC)"; *Apache Arrow C Data Interface*, "Goals".

**Severity:** medium

**Seed:** The Arrays profile's Plan starts with the element types Seed actually
sends; specifies a portable layout and exact byte count from shape and type;
tests an asymmetric matrix, zero-sized arrays, and consistency between scalar
and array floats; surveys Arrow and adopts its alignment and buffer layout
unless a measured reason argues otherwise; and measures a borrowed view on a
supported runtime against an ordinary copy, exposing the view's lifetime and a
copy fallback rather than promising a native array everywhere.

## What Held Up

- **The three things Vox carries** (VOX-0001). Keeping the descriptor, bulk
  data by reference, and inline values apart keeps large arrays out of the
  value encoding and lets a small validated descriptor describe large work, as
  RDMA's registered regions and Arrow's buffers do. All three critics name it.
- **Batching known steps,** apart from hardware: io_uring's linked requests are
  a close modern counterpart. They also show that ordering and error policy are
  explicit choices (VOX-DRAFT-critique-model-O1), and Cap'n Proto's promise
  pipelining is the better control for words that consume earlier results; no
  need to add graphs until a workload shows the need.
- **Nothing is interned** (VOX-D5). The danger is real and the rule meets it;
  VOX-DRAFT-critique-model-O10 objects to the silence of a failed resolution,
  not to the rule.
- **Instances only through registered decoders** (VOX-0001, "Payload
  profiles"). The filter Java's and Python's serialization acquired after the
  fact is designed in. Defer the profile until a real consumer beats explicit
  data and local construction.
- **Canonical on reading as well as writing** (VOX-0001, "The encoding";
  VOX-D15). The model draws the right lesson; the findings concern where the
  list of checks falls short, not the principle.
- **Bounds before allocation,** inherited whole from SpecOps's layer
  (SPECOPS-D144; VOX-D11).
- **Copying at submission** (VOX-D4). Giving the in-image carrier the aliasing
  behaviour of a carrier between images keeps the semantics honest where
  sharing would have hidden a difference.
- **Explicit submission and awaiting** (VOX-D7). A completion awaited with a
  timeout, rather than a transparent future, keeps latency and failure in view
  at the call site, which is what the Note on Distributed Computing asks of a
  remote interface — though it sits uneasily with "Handlers do not change"
  (VOX-DRAFT-critique-model-O2).
- **Failures as data, restarts local** (VOX-D8). Not holding a failed
  endpoint's restarts open across the wire works with every peer, as Impulse
  has shown (ORIGIN-D24); keep the immutable failure report apart from the
  caller's decision to retry.
- **Operations through tables** (VOX-D6). No name from outside reaches
  `symbol-function`.
- **Floats** (VOX-D13). Bits written as they are, negative zero kept, one NaN
  per width, and a decoder's own condition where an implementation cannot
  represent a value: a consistent set.
- **Candour.** VOX-0001's Honest Limits concede most of what a lazy critique
  would charge — the hardware's guarantees absent, the model borrowed without
  its machinery, Instances unsolved, the schedule coupled to SpecOps. Critique
  2 took those concessions as given and pressed only where they do not answer
  the objection; several findings here extend a limit the Survey already
  admits.

## Synthesis

**Themes, by severity.**

1. **Obligations without enforcers** (VOX-DRAFT-critique-model-O1,
   VOX-DRAFT-critique-model-O3, VOX-DRAFT-critique-model-O4). Critique 2's
   phrase names the root these three high findings share. The channel lineage
   is transplanted into settings where the machinery that made it safe is
   absent, and the documents borrow the rule while leaving its enforcement to a
   design that does not exist: CICS's syncpoint supplies a coordinator that
   completes or backs out, and the chain takes its queueing and not its
   recovery; a channel program ran on an engine that never called back into its
   submitter, and a Vox handler is Lisp that submits and awaits; the grid
   executive's rule 3 is a page revocation by a principal above both peers, and
   the shared-memory carrier is peers alone.
2. **Distribution has no semantics yet** (VOX-DRAFT-critique-model-O2,
   VOX-DRAFT-critique-model-O9, VOX-DRAFT-critique-model-O16,
   VOX-DRAFT-critique-model-O17). The channel frame shows one program for one
   device under one supervisor; Vox serves peers that fail independently.
   Outcomes that cannot be known, duplicates, abandoned completions, deadlines,
   and control that must overtake data are the substance of the problem, and
   they matter now, because the Plan fixes interfaces on a carrier that cannot
   exhibit them.
3. **The claim outruns the profile** (VOX-DRAFT-critique-model-O8). Datum gives
   every boundary between Lisp images one syntax and exact values. It does not
   carry a program's types or remove the schema each interface carries; it
   moves the schema into plists nothing declares or checks.
4. **The canonical format's foundations are shaped by one implementation**
   (VOX-DRAFT-critique-model-O5, VOX-DRAFT-critique-model-O10 to
   VOX-DRAFT-critique-model-O14). Lisp's types rather than the wire's define
   the domain; the tag layout rather than the value picks integer codes; the
   receiver's registry decides a symbol's meaning; the reference is a file
   produced by code; and permanent widths and codes are fixed before the
   designs that justify them. Once signed or stored data depends on the bytes
   (VOX-O18), each becomes permanent — the Plan's own stated risk.
5. **Bounds and authority** (VOX-DRAFT-critique-model-O6,
   VOX-DRAFT-critique-model-O7, VOX-DRAFT-critique-model-O15). Limits count
   elements but not cost; a word carries no authority; the failure detail
   leaks and can hang a worker.
6. **Prior art** (VOX-DRAFT-critique-model-O16,
   VOX-DRAFT-critique-model-O18): remote procedure call and Arrow are the two
   bodies of work the model most needs and does not cite.

Table: The merged findings, with each critic's severity for the source findings merged into it (H high, M medium, L low; — not raised; s a seed only).

| Finding | Criteria | Critique 1 | Critique 2 | Critique 3 | Merged |
|---|---|---|---|---|---|
| VOX-DRAFT-critique-model-O1 — chain is not a commit | C3, C2 | H | H | H | high |
| VOX-DRAFT-critique-model-O2 — no account of partial failure | C2, C9 | H | s | H | high |
| VOX-DRAFT-critique-model-O3 — nested calls deadlock | C4 | H | H | M | high |
| VOX-DRAFT-critique-model-O4 — unenforceable shared-memory protection | C7, C4 | H | H | L | high |
| VOX-DRAFT-critique-model-O5 — fixnum boundary and value model | C6 | H | M | M | high |
| VOX-DRAFT-critique-model-O6 — counts, not bytes or copies | C5 | H | L | M | high |
| VOX-DRAFT-critique-model-O7 — no authority in a word | C7, C9 | H | — | M | high |
| VOX-DRAFT-critique-model-O8 — plain data, unchecked vocabularies | C1 | M | — | H | high |
| VOX-DRAFT-critique-model-O9 — unowned completions | C4, C5 | H | M | — | high |
| VOX-DRAFT-critique-model-O10 — receiver-dependent symbols | C6 | H | — | M | high |
| VOX-DRAFT-critique-model-O11 — no specification or second implementation | C6, C9 | M | M | M | medium |
| VOX-DRAFT-critique-model-O12 — widths and codes hardened early | C9, C6 | M | M | M | medium |
| VOX-DRAFT-critique-model-O13 — Datum domain against the wire | C6 | — | M | M | medium |
| VOX-DRAFT-critique-model-O14 — shared conses refused | C1 | — | — | M | medium |
| VOX-DRAFT-critique-model-O15 — leaky, hangable failure detail | C2, C4, C7 | s | M | — | medium |
| VOX-DRAFT-critique-model-O16 — lineage and missing RPC prior art | C8 | — | — | M | medium |
| VOX-DRAFT-critique-model-O17 — Impulse cancellation and streams | C9, C4 | M | — | — | medium |
| VOX-DRAFT-critique-model-O18 — array layout and Arrow | C8, C6 | M | — | L | medium |

The cells follow rule 3's treatment of split findings, and the Appendix shows
each split. Critique 1's high finding on bounds feeds both the finding on
counts and the finding on unowned completions, since its Objection argues the
completion-side stall, so both are high. Its high finding on canonical bytes
feeds the finding on the fixnum boundary and the finding on symbols, whose
arguments it makes, so both are high; it gives the finding on widths and codes
only a seed clause, which is not counted there. Critique 2's finding on
canonical rules feeds both the fixnum finding and the finding on Datum's
domain; critique 3's finding on type codes feeds both the fixnum finding and
the finding on widths and codes. The first draft of this merge recorded the
symbol finding at medium and the completions finding at medium by judgment; the
fidelity review found the first an undisclosed demotion, and rule 3's treatment
of split findings now settles both. The spreads widest — shared memory (H, H,
L), the deadlock (H, H, M), authority (H, —, M), symbols (H, —, M), and the
thesis (M, —, H) — are where the steward's calibration matters most.

**The steward's questions.**

- *Weak points.* In order: the failure semantics of composed and distributed
  work — chains that cannot commit, outcomes that cannot be known, a default
  carrier that deadlocks, and completions no one owns — and the protection the
  shared-memory carrier assumes; then a canonical format whose rules depend on
  SBCL, Babel, SpecOps, the tag layout, and the receiver's registry; then the
  gap between the thesis and Datum.
- *Blind spots.* The largest, which all three critics reach by different paths,
  is that the hard part of a protocol between processes is not getting values
  on and off the wire but agreeing on what happened when something fails — the
  Note's point: "The hard problems in distributed computing concern dealing
  with partial failure and the lack of a central resource manager." The second
  is the schema: most of the cost of designing JSON per interface lies in the
  shape of each message, not in JSON's syntax. The third is comparison: a
  conventional cloud application serializes between languages as well as
  modules, and Vox addresses only the boundaries between Lisp images, with the
  conversion at the edge remaining, as the architecture record says it must
  (§1.4). The fourth is in the record itself, whose account of CORBA's failure
  describes the software Vox before Psyche; the argument that Vox is worth
  having without Psyche needs to say why it escapes that fate. There is an
  answer — Datum carries data only, with no remote objects, and one language
  needs no interface definition language — but the Survey does not give it, and
  it makes Vox a peer of Erlang's external term format and Clojure's Transit
  and EDN rather than a successor to the cross-language formats it is compared
  with.
- *The direction of the industry.* Half of the model follows the industry and
  half runs against it. Declarative descriptors carried out on queues by
  another engine are already the mainstream — NVMe's queues, RDMA's work
  requests, virtio's rings, and io_uring, all cited by VOX-0001 — so Vox joins
  that direction rather than anticipating it. Even there the industry does not
  converge on one interface: AWS's Nitro cards offload storage and networking
  through different host interfaces, NVMe and the Elastic Network Adapter. The
  typed, language-native half goes the other way: for data exchanged between
  processes the industry has moved to schema-described formats — VOX-0001
  itself classes Protocol Buffers, Cap'n Proto, and FlatBuffers as
  schema-driven — and to zero-copy layouts shared across languages, of which
  Arrow is the plainest case, while the language-native serializers of Java and
  Python are being fenced in after their vulnerabilities. And the industry buys
  its efficiency with offload and kernel bypass, which the software stages do
  not deliver: the in-image carrier copies every payload, and the socket
  carrier encodes. Vox anticipates the control-plane direction while inverting
  the data-plane convention, which is defensible inside an all-Lisp program —
  one typed format in place of a bespoke JSON schema per boundary is a real
  simplification — but has no network effect outside it.
- *Pitfalls.* Fixing interfaces on a carrier that cannot fail; testing in the
  one mode that cannot deadlock; provisional widths, codes, and limits
  hardening by use before review; treating a golden file as a specification; a
  two-project schedule lock with no written fallback; permanent format choices
  made for hardware that has not adopted them and may adopt differently; taking
  the CCW lineage as justification for a mechanism rather than as its name; and
  letting the schema live nowhere, so that the drift Vox was to remove returns
  through keys and symbols.

**Seeds for later records.**

- A revision of VOX-0002 before its third roadmap step: an outcome-unknown
  status and a request state machine, duplicate suppression, retry tied to
  effect class, deadlines, reentrancy, the completion queue's contract, chain
  admission, an authority field and call context, the answer to VOX-O22, and a
  fault-injecting carrier in the conformance suite
  (VOX-DRAFT-critique-model-O2, VOX-DRAFT-critique-model-O3,
  VOX-DRAFT-critique-model-O7, VOX-DRAFT-critique-model-O9,
  VOX-DRAFT-critique-model-O15).
- A Plan for commit, with Seed: sagas or idempotent retry, a policy per chain,
  and coordination across endpoints (VOX-DRAFT-critique-model-O1).
- A Survey, or a section of the next Plan, on operation vocabularies: declared
  payload shapes, checked at the endpoint and reported by `describe`, with
  Seed's SEED-O118, and one vocabulary taken through an upgrade
  (VOX-DRAFT-critique-model-O8).
- A Spec of the Datum encoding, settling the domain, integer kinds, rationals,
  symbols, UTF-8, and a size budget, written before the golden file; a walker
  kept as an oracle; and a comparison with deterministic CBOR carrying explicit
  Lisp tags, on real Seed forms and charts (VOX-DRAFT-critique-model-O5,
  VOX-DRAFT-critique-model-O6, VOX-DRAFT-critique-model-O10 to
  VOX-DRAFT-critique-model-O14).
- A threat model of the shared-memory carrier, and a carrier Plan comparing
  copied sockets, cooperative and protected shared memory, and a ring-native
  binding on the same logical words, measuring small-call tail latency,
  allocation per request, bulk throughput, copies, and time to reclaim after a
  peer exits, with control latency reported while the data path is busy
  (VOX-DRAFT-critique-model-O4, VOX-DRAFT-critique-model-O12,
  VOX-DRAFT-critique-model-O17).
- Remote procedure call and actor systems added to VOX-0001's Prior Art, and
  Arrow and RFC 8746 to the Arrays Plan's (VOX-DRAFT-critique-model-O16,
  VOX-DRAFT-critique-model-O18).

**Objections without evidence, held as seeds.**

- *Cost* (critique 3). Copying and checking every payload, a thread handoff per
  call, a decode that builds plists before values, and decoding large bignums
  may make Vox too slow for Seed's busiest branches. Benchmarks of the in-image
  carrier against a direct call, and of the codec at release 0.3.0, would
  settle it.
- *Timing* (critique 3). Until a second image exists, Seed might be better
  served by a direct call wrapped in `copy-datum` than by a carrier with
  threads and queues. Seed's own schedule for calls between images would
  settle it.
- *Fitness of the analogy* (critique 3). The steward holds that the declarative
  character CCWs share with Lisp makes the model "a natural fit". That is a
  judgment of design taste no source can confirm or refute; the critique tests
  only the properties claimed to follow from it.
- *Whether Lisp-native interchange saves enough integration work to justify its
  own encoding* (critique 1). An empirical question: count the adapters and
  version-specific code that survive two independently deployed Seed releases,
  and measure against an existing typed encoding.
- *The printed form as a second decoding path* (critiques 1 and 2). Impulse
  validates after reading (ORIGIN-D30); whether Vox's printed reader carries a
  grammar check of its own, and whether the printed form should be an input
  format at all, is unstated. The codec's step would settle it.
- *Session identity and remote references* (critique 2). They precede the
  socket carrier and SEED-O15's `grow`, and no roadmap entry owns them; they
  are VOX-O15's, and a finding waits for the socket carrier's Plan.

**The synthesizer's seeds.** These objections were raised by the synthesizer in
the design discussion and by none of the three critics; as the synthesizer
co-wrote the targets and is not independent of them, they are recorded here
for the steward and are not findings.

- *LEB128 against a hardware parser.* Decoding LEB128 is a loop over bytes,
  awkward in FPGA logic; a prefix varint, as QUIC's or SQLite's, gives the
  length in the first byte. VOX-D14 keeps words fixed-width, but a tag-aware
  controller that inspects payloads would pay for LEB128.
- *Separate versions for encoding, protocol, and transport.* The Annals use
  only the encoding, Seed the words and completions, and carriers come and go;
  the encoding needs decades of stability and the word protocol room to grow.
  Critique 1's separation of the logical word from its bindings
  (VOX-DRAFT-critique-model-O12) is the nearest finding.
- *A closed vocabulary of failure categories,* after gRPC's status codes, with
  the condition kept as detail beneath it, so that a remote caller can act on a
  failure without parsing a class name; critique 1's "stable public failure
  codes" (VOX-DRAFT-critique-model-O15) is the nearest finding.
- *Fuzzing the decoder,* differentially against a second implementation
  (VOX-DRAFT-critique-model-O11), before the codec reads untrusted input.

**Collective blind spots.** Beyond the synthesizer's seeds, none of the critics
examined observability across images — trace or causality context carried in
words — or how a person debugs a chain that failed in another image, though
inspectability is an asset the model claims.

**Bearing on the architecture record.** The record's own Vox model is not a
target, but several findings reach it. The retry restarts VOX-D8 adopts are the
record's completion design (§5), so VOX-DRAFT-critique-model-O1's objection
applies to it as written, and the record lists mid-chain recovery as an open
debt (§8.8). Its §8.8 failure modes are VOX-DRAFT-critique-model-O2 at the
fabric's scale, and its delivery guarantees need the same distinction between
link delivery and committed effects. Rule 3 of §7.7 is enforceable on Psyche
and not in software (VOX-DRAFT-critique-model-O4), and should stay explicit.
Its §1.2 claim that typed transport leaves "no API contract to keep
synchronized" meets VOX-DRAFT-critique-model-O8 even with tags inline, unless
instances cross with an explicit versioning rule, which §5 also defers. Its
rationale for the channel model in §2.3 and §5 is open to
VOX-DRAFT-critique-model-O16. Adopting Vox's codes into the tag vocabulary of
§3.2 would import VOX-DRAFT-critique-model-O12's coupling; preserving locality
and scheduling work near buffers (§8.7 to §8.9) matters more than matching one
software header to a hardware tag. Calling a test suite the hardware's "golden
reference" (§11) invites VOX-DRAFT-critique-model-O11. Its word carries
"references and capabilities" (§5), which Vox's does not
(VOX-DRAFT-critique-model-O7). Its candidate of implicitly touched futures for
completions is the transparency the Note warns against. The operating
system's Annals (PsycheOS §8.3) can keep identical claim bytes in storage and
transit without freezing a transport envelope with them, and the strategy's
exam for Vox on commodity machines (§10.9) would be stronger framed as
eliminating bespoke value conversion between compatible endpoints, not
vocabulary or version boundaries.

**Not examined.** The Instances profile; references to objects in another image
(VOX-O15); the Impulse carrier beyond VOX-DRAFT-critique-model-O17 and
VOX-O10; the authentication of socket carriers (VOX-O9); SpecOps's recursion
design beyond what SPECOPS-0016 reports; Seed's and Origin's code; measured
performance, since nothing exists to measure; the feasibility of the Psyche
hardware and its Vox controller; the design of a distributed transaction
protocol or a choice of handshake; the versioning of vocabularies and formats
(VOX-O18) beyond VOX-DRAFT-critique-model-O5 and VOX-DRAFT-critique-model-O8;
the strategy documents' market claims, which no document in this corpus could
falsify; and the targets' conformance to Compass, which is `compass-review`'s
work. The critics found no fault in the targets outside the model beyond three
`ref/short-record` warnings then known, since fixed.

## Appendix — Source Map

Every finding of the three source critiques, and the merged finding or place
in this critique that holds it.

Table: Each source finding, its severity in its critique, and where it is merged.

| Critique | Finding | Title, abridged | Severity | Merged into |
|---|---|---|---|---|
| 1 | 1 | A stopped chain is not a rolled-back transaction | high | VOX-DRAFT-critique-model-O1 |
| 1 | 2 | Losing a completion does not prove that the work was lost | high | VOX-DRAFT-critique-model-O2 |
| 1 | 3 | Blocking branch calls can exhaust the workers needed to answer them | high | VOX-DRAFT-critique-model-O3 |
| 1 | 4 | Bounded queues and Datum counts do not bound admitted work | high | VOX-DRAFT-critique-model-O6 (bounds); VOX-DRAFT-critique-model-O9 (completions, chain admission) |
| 1 | 5 | Access to a shared region is not proof of exclusive ownership | high | VOX-DRAFT-critique-model-O4 |
| 1 | 6 | A recognized operation is not authority to perform it | high | VOX-DRAFT-critique-model-O7; its seed on public failure codes in VOX-DRAFT-critique-model-O15 |
| 1 | 7 | Canonical bytes require a data model independent of the receiving Lisp | high | VOX-DRAFT-critique-model-O5 (integers, equivalence); VOX-DRAFT-critique-model-O10 (symbols); VOX-DRAFT-critique-model-O12 (tag mapping, a seed clause only, not counted in its severity) |
| 1 | 8 | One codec does not version meanings or make replay deterministic | medium | VOX-DRAFT-critique-model-O8 |
| 1 | 9 | Impulse's cancellation is more than a queued word naming an ID | medium | VOX-DRAFT-critique-model-O17 |
| 1 | 10 | A common word does not require the same queue ABI and socket layout | medium | VOX-DRAFT-critique-model-O12 |
| 1 | 11 | A typed array header is not a portable raw-array layout | medium | VOX-DRAFT-critique-model-O18 |
| 1 | 12 | The production codec can wait; the independent reference should not | medium | VOX-DRAFT-critique-model-O11 |
| 2 | 1 | A chain's partial application is neither reported nor compensated | high | VOX-DRAFT-critique-model-O1 (its "automatic retry" claim corrected there) |
| 2 | 2 | The default carrier stalls under nested submission | high | VOX-DRAFT-critique-model-O3 |
| 2 | 3 | The shared-memory carrier inherits a protection rule software cannot enforce | high | VOX-DRAFT-critique-model-O4 |
| 2 | 4 | The canonical rules are written only where disagreement has been recorded | medium | VOX-DRAFT-critique-model-O5 (integers); VOX-DRAFT-critique-model-O13 (UTF-8) |
| 2 | 5 | The word's width and the code table harden before the designs that need them | medium | VOX-DRAFT-critique-model-O12 |
| 2 | 6 | The codec's schedule is another project's, and its substrate costs a second pass | medium | VOX-DRAFT-critique-model-O11 |
| 2 | 7 | The failure detail's default discloses, and can hang the worker | medium | VOX-DRAFT-critique-model-O15 |
| 2 | 8 | A completion no one awaits has no owner | medium | VOX-DRAFT-critique-model-O9 |
| 2 | 9 | The in-image carrier's copies have no bulk relief | low | VOX-DRAFT-critique-model-O6 |
| 3 | 1 | Datum carries plain data, not typed objects | high | VOX-DRAFT-critique-model-O8 |
| 3 | 2 | The model has no account of partial failure | high | VOX-DRAFT-critique-model-O2 |
| 3 | 3 | A chain cannot carry a commit | high | VOX-DRAFT-critique-model-O1 |
| 3 | 4 | The reliability credited to the channel model comes from machinery left out | medium | VOX-DRAFT-critique-model-O16 |
| 3 | 5 | One worker per endpoint deadlocks nested calls; nothing bounds a handler's time | medium | VOX-DRAFT-critique-model-O3 |
| 3 | 6 | Authority has no place in a word | medium | VOX-DRAFT-critique-model-O7 |
| 3 | 7 | The Datum limits bound counts, not size | medium | VOX-DRAFT-critique-model-O6 |
| 3 | 8 | Symbol resolution depends on the receiver's registry, silently | medium | VOX-DRAFT-critique-model-O10 |
| 3 | 9 | Type codes on Psyche's tag families carry one implementation's representation | medium | VOX-DRAFT-critique-model-O5 (integer boundary); VOX-DRAFT-critique-model-O12 (tag coupling) |
| 3 | 10 | The format has no specification apart from its implementation | medium | VOX-DRAFT-critique-model-O11 |
| 3 | 11 | Datum is defined by Lisp's types, not by what the wire can carry | medium | VOX-DRAFT-critique-model-O13 |
| 3 | 12 | Datum refuses shared conses on a ground it accepts for strings | medium | VOX-DRAFT-critique-model-O14 |
| 3 | 13 | The shared-memory carrier's precedent and one-paragraph threat model | low | VOX-DRAFT-critique-model-O4 |
| 3 | 14 | The Arrays profile is designed without the de facto standard | low | VOX-DRAFT-critique-model-O18 |
| 3 | 15 | One fixed-width word layout is chosen before the word's fields | low | VOX-DRAFT-critique-model-O12 |

Table: Each source's seeds and unexamined points, and where this critique holds them.

| Critique | Seed or point | Held in |
|---|---|---|
| 1 | Whether Lisp-native interchange saves enough work to justify its encoding | Synthesis, "Objections without evidence" |
| 1 | Whether the printed form should be an input format | Synthesis, "Objections without evidence" |
| 1 | Instances beyond versioned explicit construction | What Held Up (registered decoders) |
| 2 | Session identity and remote references | Synthesis, "Objections without evidence" (VOX-O15) |
| 2 | Exactly-once delivery after a peer restart | VOX-DRAFT-critique-model-O2 |
| 2 | The printed reader's grammar check | Synthesis, "Objections without evidence" |
| 2 | Chain submission when the queue fills partway | VOX-DRAFT-critique-model-O9 |
| 3 | Cost | Synthesis, "Objections without evidence" |
| 3 | Timing | Synthesis, "Objections without evidence" |
| 3 | Fitness of the analogy | Synthesis, "Objections without evidence" |
| 2 | The strategy documents' market claims, unexamined | Synthesis, "Not examined" |
| 3 | Versioning (VOX-O18) beyond its two findings, unexamined | Synthesis, "Not examined" |
| 3 | No fault outside the model beyond three known warnings | Synthesis, "Not examined" |
