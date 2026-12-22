---
id:            VOX-DRAFT-critique-model
title:         Vox Model Critique
genre:         Eval
subtype:       critique
scope:         project
project:       Vox
language:      en
status:        Draft
provenance:
  assistant:   GPT-6.2 Sol (OpenCode)
  session:     Independent critique of the Vox model at bcf28af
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
  - VOX-DRAFT-critique-model-O9
  - VOX-DRAFT-critique-model-O10
  - VOX-DRAFT-critique-model-O11
  - VOX-DRAFT-critique-model-O12
cites:
  - title:    "IBM CICS TS 6.x: Synchronization points"
    locator:  "https://www.ibm.com/docs/en/cics-ts/6.x?topic=work-synchronization-points — definition of a syncpoint; Examples of synchronization points, Figure 2"
    external: true
  - title:    "IBM z/OS 3.1: CCW Channel Program"
    locator:  "https://www.ibm.com/docs/en/zos/3.1.0?topic=program-ccw-channel — opening paragraphs and EXCP versus EXCPVR translation"
    external: true
  - title:    "NFSv4.1 (RFC 8881)"
    locator:  "https://www.rfc-editor.org/rfc/rfc8881.html — §2.10.6, §2.10.6.1 and §2.10.6.5"
    external: true
  - title:    "Virtual I/O Device (VIRTIO) Version 1.3, Committee Specification Draft 01"
    locator:  "https://docs.oasis-open.org/virtio/virtio/v1.3/virtio-v1.3.html — §2.1.1, §2.2, §2.4 and §2.6.1; §2.7 and §2.8; §4.1–§4.3"
    external: true
  - title:    "F_GET_SEALS(2const), Linux man-pages"
    locator:  "https://man7.org/linux/man-pages/man2/F_GET_SEALS.2const.html — DESCRIPTION, F_SEAL_WRITE and F_SEAL_FUTURE_WRITE"
    external: true
  - title:    "Common Lisp HyperSpec: FIXNUM and numerical comparison"
    locator:  "https://www.lispworks.com/documentation/HyperSpec/Body/t_fixnum.htm — Description; https://www.lispworks.com/documentation/HyperSpec/Body/f_eq_sle.htm — Description and Examples"
    external: true
  - title:    "CBOR (RFC 8949)"
    locator:  "https://www.rfc-editor.org/rfc/rfc8949.html — §2.2, §3.4.3 and §4.2.2"
    external: true
  - title:    "COSE: Structures and Process (RFC 9052)"
    locator:  "https://www.rfc-editor.org/rfc/rfc9052.html — §3 (protected headers), §4.1 (payload), §4.4 (Sig_structure and verification)"
    external: true
  - title:    "CBOR Tags for Typed Arrays (RFC 8746)"
    locator:  "https://www.rfc-editor.org/rfc/rfc8746.txt — §1, §2.1 and §3.1"
    external: true
  - title:    "io_uring_linked_requests(7), liburing manual"
    locator:  "https://man7.org/linux/man-pages/man7/io_uring_linked_requests.7.html — Why use linked requests?, Soft links vs hard links, Completion ordering and NOTES"
    external: true
  - title:    "Cap’n Proto RPC Protocol"
    locator:  "https://capnproto.org/rpc.html — Time Travel! (Promise Pipelining) and Handling disconnects"
    external: true
  - title:    "The Security Design of the AWS Nitro System"
    locator:  "https://docs.aws.amazon.com/whitepapers/latest/security-design-of-aws-nitro-system/the-components-of-the-nitro-system.html — The Nitro Cards; Nitro Cards for I/O"
    external: true
  - title:    "The Psyche Architecture — A Hardware Design Record for a Tagged Lisp Computing System"
    locator:  "~/src/chat/PsycheArchitecture.md — §3.2, §5, §7.7 rules 1 and 3, §8.7–§8.9, §11"
    external: true
  - title:    The Psyche Operating System (name pending)
    locator:  "~/src/chat/PsycheOS.md — §7.14 (Charter and Roster) and §8.3 (one canonical form)"
    external: true
  - title:    "Strategic Positioning: Psyche in the Computing Ecosystem"
    locator:  "~/src/chat/PsycheStrategy.md — §10.6 and §10.9 (Vox on commodity machines)"
    external: true
---

# The Vox Model: Critique

Keep the channel idea: submit inspectable work, batch it where useful, and get
structured outcomes. Do not infer transactions, location transparency, or a
portable Lisp value model from it. The main question is what one Vox contract
can honestly promise across a local worker, a remote service, and a controller.

## Method

This is a pre-mortem of [VOX-0001](Survey.Vox.md) and
[VOX-0002](Plan.Foundation.md) at `bcf28afc23cd7ffd3c49aa67b4901639ceebb3c0`,
from the standpoint of someone adopting Vox for Seed before Psyche exists.
I took no part in the original design discussion and did not seek it. I used
the steward's supplied rationale and the published records. I am GPT-6.2 Sol,
not the `claude-opus-5-5` model credited in the targets. This is independence
from their drafting session, not a second human review.

Evidence is a stated rule and a counterexample or a verified precedent with a
specific bearing on it. The targets are pinned; the federated records are
corroborating context as read, not additional targets. Psyche's files are
context too, not proof that the hardware behaves as planned. The scenarios
below are deductions, not failures observed in running Vox. I did not audit
an implementation, measure carriers, validate on IBM Z, or review the FPGA,
the full capability system, or the long-term Instances design.

## The Shared Scenario

A Seed editor updates a catalog entry. Its branch calls a lookup branch and
queues three effects: write the entry, update an index, and notify a view.
The act phase succeeds. During execution, the index update may fail, a worker
may exit, or a peer may disconnect after writing but before reporting the
result. Meanwhile an Origin client expects status, progress, and cancellation
while a large chart is moving. Run this workload in one image, then across
two processes, then over a socket. Let the endpoints upgrade independently:
run a new chart client against an old service and open an old event log in a
fresh image without the writer's packages. Include a same-host peer that is
allowed to connect but not trusted to maintain the receiver's invariants or
act for every editor. No workload requires Psyche hardware to show the issue.

## The Rubric

- **C1 — Effects and recovery.** The caller can distinguish what did not run,
  what may have run, and what is known to have completed. A retry or replay
  cannot silently claim a stronger guarantee than the application provides.
- **C2 — Progress and cost.** Admission, retained results, and resource use
  have real bounds. Nested calls, slow readers, bulk work, and worker loss have
  explicit progress or failure rules.
- **C3 — Boundary integrity.** Each peer's authority, the stability of the
  bytes it supplies, and their validity are separate checks. The contract says
  which party enforces each one, including during reset and reclamation.
- **C4 — Portable meaning.** Independent implementations agree on accepted
  bytes and abstract values. Old signed records can be verified without a live
  writer image; an application knows which vocabulary to apply.
- **C5 — Fit to deployment.** One caller-facing protocol is useful without
  hiding where bytes live, forcing identical carrier machinery, or weakening
  a first consumer's existing semantics.

**High** means a gate before relying on the affected stage or guarantee, not
necessarily a blocker for scaffolding. **Medium** means a concrete mismatch
to resolve before the affected integration or format choice hardens.

## Findings

### VOX-DRAFT-critique-model-O1 — A stopped chain is not a rolled-back transaction

**Rationale:** VOX-D10 and VOX-D16 use the CCW pattern to sequence effects at
commit without returning to the caller between steps. Delaying effects also
lets Seed discard them if the act phase fails. VOX-D8 makes a handler failure
inspectable and lets the caller choose a restart; it expressly warns that
repeating a word can repeat its effect.

**Objection:** If the write succeeds and the index update fails, skipping the
notification leaves the catalog and index inconsistent. Even the failed word
may have changed state before signaling. A retry of that word is not a resume
of the chain: the suffix already completed as skipped, and retrying the whole
chain may repeat the write. This is true on one worker in one image; it does
not depend on a network. The worked example risks teaching a recovery rule it
cannot supply (C1).

**Evidence:** VOX-D10 defines only forward execution and a skipped suffix;
VOX-D16's discard is before execution. SEED-0009, “Effects as queued words,”
explicitly acknowledges that neither its model nor re-frame undoes an effect
that fails in execution. “IBM CICS TS 6.x: Synchronization points” distinguishes
backout of uncommitted changes to recoverable resources from nonrecoverable
ones. The analogy supports a decision boundary, not the same recovery semantics.

**Severity:** high

**Seed:** Call it an ordered batch in the executor contract. Demonstrate a
failed suffix and how the application reconciles it. If Seed needs atomicity,
keep the coupled writes within one recoverable resource or transaction; for
notifications consider a durable intent written in that transaction and
delivered separately with deduplication. Hide generic retry for effecting or
unclassified work unless the operation supplies a recovery contract.

### VOX-DRAFT-critique-model-O2 — Losing a completion does not prove that the work was lost

**Rationale:** VOX-D7 separates queue admission from awaiting an outcome and
lets the caller stop waiting without withdrawing the word. VOX-D6 attaches an
identifier; VOX-0001, “Completions,” takes the controller's lost-on-resume
condition as the precedent for peer restart. The common interface is intended
to carry Seed from in-image dispatch to remote dispatch without rewriting handlers.

**Objection:** Local admission can be known atomically; a socket write is not
proof of remote admission, and waiting for an admission acknowledgement does
not remove uncertainty if the acknowledgement is lost. After a disconnect or
reset, the caller can see the same evidence whether the update never started
or finished before the reply was lost. A timeout on `vox-await` already does
not imply cancellation; that distinction must extend to admission, reset, and
reconnect. Link reliability and correlation IDs do not settle execution, and
an idempotent write in isolation need not be harmless amid later edits (C1, C5).

**Evidence:** VOX-D7's submit timeout promises that nothing was queued;
VOX-0001, “Completions,” describes losing in-flight words and the hardware's
resubmit restart without saying how to reconcile prior effects. VOX-O17 asks
about effect class, not the lifecycle of the identifier in VOX-D6. “NFSv4.1
(RFC 8881)” distinguishes replay from execution using session slots, sequence
IDs and a reply cache, treats persistence separately, and gives an example of
reordered retries of writes. VIRTIO §2.1.1 explicitly warns that a device in
need of reset tells the driver neither that in-flight requests completed nor
that they did not.

**Severity:** high

**Seed:** Write a request state machine before freezing the common interface:
distinguish local enqueue, known rejection, acknowledged acceptance, terminal
result, and outcome unknown. Test loss before admission and after effect but
before reply. Where a service promises deduplication across restart, scope
keys to a client and logical operation, bound their retention, and make the
record of execution consistent with the effect. Do not require all services
to make that promise.

### VOX-DRAFT-critique-model-O3 — Blocking branch calls can exhaust the workers needed to answer them

**Rationale:** VOX-D7 allows a branch to wait for a result. VOX-D9 bounds
workers, with one by default and immediate mode available to tests. VOX-D10
keeps a chain on one worker to preserve order. This avoids a thread per word
and gives Seed the same queue shape later carriers are meant to implement.

**Objection:** A branch handler on the sole worker cannot await a lookup that
needs that same worker. Two endpoints can also wait on one another; more
workers just raise the number of simultaneous waits required to exhaust a
pool. A timeout bounds the wait, not the operation: a queued lookup can run
after the outer handler has unwound. Immediate mode can make exactly this
dependency complete in a test. In addition, catching handler errors does not
specify who terminates their futures if a worker actually exits (C1, C2).

**Evidence:** The counterexample requires only the scheduling of VOX-D7 and
VOX-D9 and the branch-to-branch dispatch anticipated in SEED-0009, “grow over
Vox.” VOX-O24 leaves worker-ending errors open, and VOX-0002, “Testing every
carrier alike,” provides a shared success-path mechanism without specifying
these scheduling and exit cases.

**Severity:** high

**Seed:** Choose an explicit rule for nested awaits: for example, require
nonblocking continuation for calls that need the same pool, or reject that
dependency in the first release. Define which completions a supervisor resolves
on worker loss. Run threaded conformance with worker dependencies and exit;
use immediate mode for functional tests, not as evidence of liveness.

### VOX-DRAFT-critique-model-O4 — Bounded queues and Datum counts do not bound admitted work

**Rationale:** VOX-D3, VOX-D4 and VOX-D11 cap tree shape and copy while checking;
VOX-D7, VOX-D9 and VOX-D10 use queue bounds, timed waits and whole-chain
submission. VOX-D15 uses SpecOps's bounded parsing to refuse invalid input.

**Objection:** Per-string length and total value count are not a practical
aggregate byte budget, and counting one integer as one value does not bound
its storage or conversion cost. The in-image copy and the wire decoder need
not charge the same work. Nor does a full submission queue account for copies
held by waiting submitters, a chain larger than the queue if admission is
all-or-none, or the completions a client has stopped consuming. If a worker
must wait to publish a result to a full queue, the bounded queue moves the
stall to the completion side rather than preventing it (C2).

**Evidence:** VOX-D11 lists depth, per-sequence length, per-string characters
and total values, but no aggregate bytes or integer magnitude. VOX-D7 and
VOX-O23 specify pressure on submission; VOX-D10 generates a completion even
for each skipped word. SPECOPS-D144 budgets source units, not retained result
storage or peak heap allocation; SPECOPS-D138 and VOX-0002, “The codec's
step,” describe a nested intermediate representation and a later conversion.
Neither set of units substitutes for the other.

**Severity:** high

**Seed:** Charge source bytes and decoded/copy work separately, including
integer and ratio components. Bound whole-chain size and reject a batch that
cannot fit. Reserve completion capacity as part of admission; specify result
draining or abandonment independently of the caller awaiting a particular
future. Measure live bytes, allocation, and status latency under mixed bulk
and control traffic, not just messages per second.

### VOX-DRAFT-critique-model-O5 — Access to a shared region is not proof of exclusive ownership

**Rationale:** VOX-0001, “Carriers” and “Security Considerations,” separates
small descriptors from uncopied bulk storage, acknowledges mutable shared
memory, and proposes copying the frame or protecting entries until
completion. VOX-O8 reserves protection and reclamation for a carrier Plan.
VOX-D14 makes the common fixed fields amenable to in-place access.

**Objection:** A reduced-rights descriptor granted to the reader does not, by
itself, withdraw a writer's existing mappings. Copying a bounded descriptor
into private memory lets the receiver validate and use the same local bytes;
it does not make the bulk region immutable, nor does it mean the copy is an
atomic view of a changing producer buffer. After a timeout, completion loss,
or reset, reclamation also needs proof that the previous consumer can no
longer access the slot. Neither mapping permissions at open time nor a queue
completion in isolation provides all of these guarantees (C3, C5).

**Evidence:** VOX-0001 requires writer exclusion for buffers in “Carriers” but
its copy alternative in “Security Considerations” addresses the frame. The
Psyche architecture record, §7.7 rule 3, relies on Basis actually revoking a
write mapping. “F_GET_SEALS(2const), Linux man-pages” explicitly distinguishes
permanent write sealing, which cannot be imposed while a writable shared
mapping exists, from a seal that leaves prior writable mappings effective.
VIRTIO §2.4 and §2.6.1 have an explicit reset acknowledgement and a cessation
of queue interaction; fixed-width fields alone provide neither.

**Severity:** high

**Seed:** Name two profiles if necessary: cooperative shared memory, and a
boundary with private or enforceably immutable inputs. Specify who can write
each descriptor, completion, and buffer at each state; how publication becomes
visible; and what proves quiescence before reuse. Fail closed or fall back to a
copying carrier where the stronger ownership guarantee cannot be enforced.

### VOX-DRAFT-critique-model-O6 — A recognized operation is not authority to perform it

**Rationale:** VOX-D6 limits dispatch to endpoint-registered handlers rather
than resolving arbitrary Lisp functions. VOX-0001, “Security Considerations,”
calls for authenticated links and special authority for control words;
VOX-O9 and VOX-O15 leave technology, identity and session references open.
The plan deliberately does not implement authentication in the first carrier.

**Objection:** Deferring a handshake is reasonable. Deferring the dispatch
interface's notion of authority is not equivalent. A client allowed to read
catalog entries must not thereby be allowed to edit another editor's session,
cancel their request, or write a referenced region. An endpoint operation table
answers what can run, not for whom or on which object. Without a trusted call
context, every handler or adapter has to reconstruct that distinction, and
a working in-image handler is a poor template for the network boundary (C3, C5).

**Evidence:** VOX-D6 lists word fields and the operation lookup but does not
define an admission identity or a permission check. VOX-O15 correctly asks who
may act for a session, establishing the need. ORIGIN-D25 and ORIGIN-D33
already distinguish per-dispatch effect/tier checks from permission to open a
socket. Psyche OS §7.14 likewise separates Roster authentication, Charter's
grants, and application enforcement. No later tag or carrier choice fills in
the policy by itself.

**Severity:** high

**Seed:** Reserve an endpoint-owned call context and an authorization hook now;
in-image tests can use synthetic principals without introducing network
authentication. Test independent decisions for operation, target/session,
buffer access and cancellation. Return stable public failure codes by default;
keep diagnostic reports local unless explicitly disclosed (VOX-O22).

### VOX-DRAFT-critique-model-O7 — Canonical bytes require a data model independent of the receiving Lisp

**Rationale:** VOX-D12 borrows Psyche's tag families for the future controller;
VOX-D13 preserves floating-point width and signed zero while folding NaNs by
width. VOX-D5 uses packages to preserve the qualified names Seed needs without
interning. VOX-0001, “The encoding,” wants byte equality for logs and hashing.

**Objection:** “Equal values” is not a test until Vox says which distinctions
count. It is legitimate to distinguish `3` from `3.0`, or `0.0` from `-0.0`,
but Lisp numerical equality does not. A local `fixnum`/`bignum` choice can
change the tag for the same integer even with minimal LEB128. On the other
side of decoding, the same qualified name becomes a symbol in one receiver
and a descriptor in another; re-encoding a materialized value as if it were the
original neutral value is not a stable canonicality test. Type preservation
is therefore a promise about a particular interchange domain, not all Lisp
values or all package environments (C4).

**Evidence:** “Common Lisp HyperSpec: FIXNUM and numerical comparison” makes
the fixnum range implementation-defined and gives both equality examples.
VOX-0001's provisional table lists both integer kinds, and VOX-0002, “The
codec's step,” selects tags from Lisp values. Neither supplies a wire integer
cutoff independent of local representation. VOX-D5 makes symbol resolution a
property of the receiving registry. “CBOR (RFC 8949),” §4.2.2, separately
specifies the choices a protocol must make for small integers with bignum
tags, signed zero, numeric equivalence, and NaNs.

**Severity:** high

**Seed:** Specify normalized Datum and its equivalence first. Use one wire
integer kind or a magnitude-based split fixed by the format. Distinguish
stable wire names from endpoint-local symbol resolution, including a rule
for absent keywords that never interns on receipt. Put hardware-tag mapping
at the materialization boundary unless sharing the codes proves useful.
Require independent golden vectors before signing or storing, including
results from differing implementations or package registries.

### VOX-DRAFT-critique-model-O8 — One codec does not version meanings or make replay deterministic

**Rationale:** VOX-0001, “Vox and Seed,” already separates grammar from
meaning and distinguishes format from vocabulary version. Its “The encoding”
section proposes reusing canonical bytes for transport, signed claims and
storage. VOX-0002, “Scope and Non-Goals,” prudently keeps version 0 out of
signed and stored data; VOX-O18 reserves the long-term compatibility policy.

**Objection:** Two releases can agree on the bytes of a plist and disagree on
a field's units, required keys, or which effect the branch performs. An old
log entry can be perfectly readable and no longer reproducible, because its
handler, initial state or dependencies changed. A format version in a live
frame also does not tell an offline reader how to interpret a stored claim.
Verification of its original bytes need not require re-encoding today's Lisp
object, and should not rely on being able to do so. The translation work Vox
can remove is redundant value codecs, not per-vocabulary validation,
evolution, or bindings for foreign clients (C4, C5).

**Evidence:** SEED-0009, “The event log,” lists branch, session, time and input,
not the handler/schema version or the state needed to reproduce execution.
SEED-0026, “Vocabularies and Formats,” already preserves adapters for different
media. Psyche OS §8.3 binds signatures and storage to the same claim bytes;
“COSE: Structures and Process (RFC 9052),” §3 and §4.4, preserves the encoded
protected headers and signs a defined context and payload bytes independent of
their transport. It is a precedent for separating what a signature binds
from how the message is delivered, not a proposal to adopt COSE wholesale.

**Severity:** medium

**Seed:** Take one Seed vocabulary through an actual upgrade: stable operation
and schema IDs, explicit required fields and defaults, a policy for unknown
optional fields, and tests for old/new peers and migrated logs. Give signed
claims a self-describing, versioned domain with retained original bytes and
an offline verifier. Decide separately whether Seed needs an audit log,
deterministic reconstruction, or re-execution of live effects.

### VOX-DRAFT-critique-model-O9 — Impulse's cancellation is more than a queued word naming an ID

**Rationale:** VOX-0001, “Vox and Impulse,” maps requests to words, replies
to completions, notifications to words with no wait, and cancel frames to
control words. The benefit is layering: Impulse keeps its vocabulary and
can gain carriers. VOX-D7 chooses simple withdrawal before execution for the
first carrier and does not interrupt a running handler.

**Objection:** These mappings do not yet preserve the semantics of a running
operation or a subscription. If control is served by an occupied data worker,
the cancellation cannot reach that handler in time; even a priority queue
does not free a worker. Vox need not implement Impulse's cancellation itself,
but an adapter must be able to deliver control independently and send multiple
correlated progress messages with bounded buffering (C2, C5).

**Evidence:** ORIGIN-0008, “One abstraction, two streams,” has notifications
keyed by the original request and safe-point cancellation during dispatch;
ORIGIN-D56 keeps cancel and unwatch on the read loop rather than dispatching
them behind work. VOX-D7 and VOX-D9 offer different primitives, while
VOX-0001 already calls for protected control traffic in “Security
Considerations.” The mismatch is a proposed integration gap, not a deficiency
in the Plan for not implementing Impulse yet.

**Severity:** medium

**Seed:** Keep Impulse's codec and stream path as the baseline. Compare an
opaque Impulse stream over Vox with a native adapter that has independent
control progress and explicit notification credits. Make watch, progress and
cancel under load a compatibility gate before replacing anything.

### VOX-DRAFT-critique-model-O10 — A common word does not require the same queue ABI and socket layout

**Rationale:** VOX-D14 takes fixed fields from CCWs and keeps them identical
over queues and streams, with different framing. VOX-0001, “Where Vox departs,”
lets routing select an endpoint independently of the program. One byte layout
reduces translators and can make a good reference if the carriers' needs align.

**Objection:** A shared ring needs publication/ownership rules, alignment and
local handles; a stream needs framing and negotiation and cannot resolve a
same-host region just because the fixed header arrived intact. For the chart,
moving compute to the holder, staging a bounded byte stream, and rejecting a
route without bulk support are observably different contracts. Hardening one
layout before trying those paths risks encoding the costs of one carrier in
another, without making the word more portable. Transparency of the calling
interface should not hide locality or transfer cost (C2, C5).

**Evidence:** VOX-0001, “The three things Vox carries,” makes region references
same-host in software; VOX-O7 leaves large stream payloads open and VOX-O11
leaves the reference fields open. “IBM z/OS 3.1: CCW Channel Program” describes
device-specific command codes and translation, copying and page fixing for
EXCP; a common submit abstraction need not mean unchanged submitted bytes.
VIRTIO negotiates features (§2.2), defines both split and packed rings
(§2.7–§2.8), and separates PCI, MMIO and channel transports (§4.1–§4.3).

**Severity:** medium

**Seed:** Specify the logical word independently of its binding. Compare a
common fixed prefix against a ring-native binding and a length-delimited
stream binding on the same calls. Give the scheduler explicit locality and
bulk capabilities, and test that an unsupported route rejects work before
execution rather than silently copying a large buffer.

### VOX-DRAFT-critique-model-O11 — A typed array header is not a portable raw-array layout

**Rationale:** VOX-0001, “Payload profiles” and “The encoding,” proposes a
compact raw block rather than per-element marshaling. VOX-O12 makes in-place
use a question for the carrier Plan. VOX-D13 gives scalar floats a precise
transport rule. This is a credible way to make charts cheaper to move.

**Objection:** Shape and type alone do not pick the byte order, packing and
element layout of the block. The scalar NaN rule also does not say whether
raw float arrays normalize NaNs or preserve all raw bits; applying the rule
everywhere could force a scan or copy that an in-place path would otherwise
avoid. Alignment cannot make a portable Lisp array view out of every mapped
buffer. The model needs to distinguish an interchange representation from an
opt-in native view, not assume the former makes the latter available (C4, C5).

**Evidence:** SPECOPS-0016, “An array header,” probes an octet body and a
redundant length checked against the dimensions; that is not a test of direct
specialized-array access. “CBOR Tags for Typed Arrays (RFC 8746),” §1, §2.1
and §3.1, offers both byte and dimension orders and expressly leaves the choice
of a deterministic form to the protocol using the tags. VOX-0001's encoding
description does not make that choice or say which local representations
qualify for a view.

**Severity:** medium

**Seed:** Start with the element types Seed actually sends. Specify portable
layout and exact byte count from shape and type; test an asymmetric matrix,
zero-sized arrays and scalar/array floating-point consistency. Separately
measure a borrowed view on a supported runtime against an ordinary copy;
expose the view's lifetime and a copy fallback rather than promising a native
array everywhere.

### VOX-DRAFT-critique-model-O12 — The production codec can wait; the independent reference should not

**Rationale:** VOX-D1 avoids a throwaway production walker and reuses the
recursive layer's bounds. VOX-D15 asks SpecOps to check minimal LEB128 and
truncation early, while preserving Vox's control over profile checks.
VOX-0002, “The codec's step,” adds golden encodings and a loopback carrier.

**Objection:** Waiting for a production parser also postpones feedback if no
independent artifact expresses the value and wire contract. A loopback can
agree with itself while disagreeing with a second implementation. Moreover,
post-conversion checks work only if the parser kept the evidence: a decoder
that reduces all NaNs to `:nan` cannot distinguish the canonical bit pattern
there or report the original bits on refusal as VOX-D13 intends. Resolving the
two named SpecOps questions is thus necessary for the proposed path but not
by itself sufficient. The risk is not only the delay acknowledged in the
Plan; it is using the dependency as the specification (C4, C5).

**Evidence:** SPECOPS-D154 sequences recursion after other demonstrations;
SPECOPS-0016, “A walker over a node, today,” demonstrates a limited existing
prototype, not a production codec. SPECOPS-0007, “IEEE float bits,” documents
the non-SBCL loss of NaN bits for the current interface. SPECOPS-D160 already
requires checks independent of a manifest for its converted writers, because
using the same manifest for both directions can reproduce the same mistake.

**Severity:** medium

**Seed:** Keep the no-production-walker option, but build a small hand-derived
corpus now, including independent refusals and cross-image contract cases.
Make SpecOps readiness a list of tested properties, including seeing float
bits before materialization, exact body consumption, and limit enforcement
before expensive conversion, not just a release number. Compare a minimal
reference and a restricted deterministic-CBOR binding on that corpus before
freezing the format; document any Lisp distinctions the latter would need
explicit tags for.

## What Held Up

- **Descriptor, bulk region, inline value.** The three-way split lets a small
  validated descriptor describe large work without hauling data through the
  caller. Batching known steps is useful independently of hardware: the
  liburing manual's “Why use linked requests?” and “Soft links vs hard links”
  show a close modern counterpart. They also show that ordering and error
  policy are explicit choices. Ordering alone does not let a later word
  consume an earlier word's freshly returned inline value; Cap’n Proto's
  “Time Travel! (Promise Pipelining)” is a better control for that workload
  than forcing all dependence into a linear batch. No need to add graphs
  until a workload demonstrates that need.
- **A closed data profile and failure as data.** Tree copies for Seed's mutable
  inputs, no evaluation, closed dispatch, and local rather than remote
  restarts are sound defaults. Keep the distinction between an immutable
  failure report and a caller's decision to retry; neither needs a live
  remote condition stack. Defer Instances until a real consumer beats the
  explicit-data-and-local-construction alternative.
- **Industry direction, narrowly.** Vox is aligned with an established
  direction, not predicting a return to one universal channel ISA. Linux
  links work in software, virtio reuses queue abstractions across buses, and
  AWS's “Nitro Cards for I/O” documents dedicated offload with *different*
  host interfaces for storage (NVMe) and networking (ENA). These are evidence
  for asynchronous descriptors, batching, isolated engines, and stable
  boundaries. They are not evidence that industry is converging on one
  application-level typed wire format, that Lisp language types replace
  application schemas, or that commodity Vox threads inherit mainframe
  isolation or throughput.

## Synthesis

**Before Seed relies on it:** Specify batch versus transaction and design for
an unknown outcome, then bound work and define who can make progress when a
worker, caller, or peer goes away. Put those cases in the worked executor and
the carrier suite. In-image execution remains a good start; a small two-process
copying experiment should test failure and authority before shared memory is
treated as proof of the common contract. Before an untrusted carrier ships,
make authority and buffer ownership enforceable. Before durable bytes ship,
settle the host-independent value model and verify it independently.

**Candidate next records:** A Foundation follow-up could specify admission,
execution and completion states and their tests. A Datum/Arrays comparison
could test a Vox binary subset against deterministic CBOR with explicit Lisp
tags on real Seed forms and charts. A carrier Plan could compare copied
sockets, cooperative and protected shared memory, and native ring binding
using the same logical words. Measure small-call tail latency, CPU and
allocation per request, bulk throughput, copies, and time to recover or
reclaim after a peer exits; report control latency while the data path is busy.
A separate vocabulary and storage Plan could demonstrate an old claim that
still verifies and an old event that can be interpreted without running it.

**Bearing on Psyche, not findings against it:** Architecture §5's lost-on-resume
restart and §8.8's delivery guarantees need the same distinction between link
delivery and committed effects. Basis's enforced revocation (§7.7) is stronger
than the commodity plan and should stay explicit. In §8.7–§8.9, preserving
locality and scheduling work near buffers matters more than matching one
software header to a hardware tag. Use §11's software reference to test
semantics across reset and bindings; do not make tag-number coincidence the
criterion of correctness. Psyche OS §8.3 can keep identical claim payload
bytes in storage and transit without freezing a transport envelope with them.
The strategy's §10.6 and §10.9 commodity milestone would be stronger framed
as eliminating bespoke *value* conversion between compatible endpoints, not
as eliminating vocabulary or version boundaries.

**Unexamined:** This critique does not rank carriers by measured performance,
claim a hardware advantage, choose a handshake, or design a distributed
transaction protocol. Whether Lisp-native interchange saves enough integration
work to justify its own encoding is still an empirical question: count the
adapters and version-specific code that survive two independently deployed
Seed releases, and measure against an existing typed encoding. Whether the
printed form should be an input format at all, and whether Instances can safely
do more than versioned explicit construction, need their own consumer and
cross-implementation evidence before they become design claims.
