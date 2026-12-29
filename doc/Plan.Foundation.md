---
id:            VOX-0002
title:         Vox Foundation Plan
genre:         Plan
scope:         project
project:       Vox
language:      en
status:        Accepted
authors:
  - Andrew Sengul
approved-by:   Andrew Sengul
reviewed:      2026-12-16
provenance:
  assistant:   claude-opus-5-5
  session:     Vox Survey revision and the plan for Vox's first implementation work; amended in answer to the critique of the model (VOX-0003); VOX-D2 amended to adopt lparallel's queues, after weighing ChanL and actor frameworks
relates-to:
  - VOX-0001
  - SEED-0009
  - SEED-0026
  - SPECOPS-0010
  - SPECOPS-0012
  - SPECOPS-0013
  - SPECOPS-0016
  - ORIGIN-0006
  - VOX-0003
decisions:
  - VOX-D1
  - VOX-D2
  - VOX-D3
  - VOX-D4
  - VOX-D5
  - VOX-D6
  - VOX-D7
  - VOX-D8
  - VOX-D9
  - VOX-D10
  - VOX-D11
  - VOX-D12
  - VOX-D13
  - VOX-D14
  - VOX-D15
  - VOX-D16
  - VOX-D17
  - VOX-D18
  - VOX-D19
  - VOX-D20
  - VOX-D21
  - VOX-D22
  - VOX-D23
open-questions:
  - VOX-O20
  - VOX-O21
  - VOX-O22
  - VOX-O23
  - VOX-O24
  - VOX-O44
cites:
  - title:    The Psyche Architecture — A Hardware Design Record for a Tagged Lisp Computing System
    locator:  ~/src/chat/PsycheArchitecture.md, §3.2, §3.8, §5, §11
    external: true
  - title:    Erlang/OTP efficiency guide
    locator:  erlang.org documentation, Efficiency Guide — processes (message passing copies terms between heaps) and binaries (reference-counted binaries over 64 bytes, shared between processes)
    external: true
  - title:    lparallel
    locator:  "lparallel 2.8.4 documentation and source — lparallel.queue (src/queue.lisp; src/vector-queue.lisp, push-vector-queue: a push to a full queue of fixed capacity waits with no timeout) and the kernel's worker threads"
    external: true
  - title:    ChanL
    locator:  ChanL documentation — channels, bounded and unbounded, between threads
    external: true
  - title:    "Sento (formerly cl-gserver)"
    locator:  "github.com/mdbergmann/cl-gserver, README and sento.asd at version 3.5.0 (2026-09-11): ask-s to an actor's own self deadlocks; (:handler-error . condition) replies; futures with fcompleted callbacks; the version history's fixes to lost and crossed replies and wedged workers"
    external: true
  - title:    cl-actors
    locator:  "github.com/naveensundarg/Common-Lisp-Actors, actors.lisp at commit fd08ce1 (2019-10-25): send starts a thread for each message; stop-actor calls destroy-thread"
    external: true
  - title:    SBCL sb-concurrency
    locator:  SBCL manual, sb-concurrency — queues, mailboxes, and gates
    external: true
  - title:    A Note on Distributed Computing
    locator:  "J. Waldo, G. Wyant, A. Wollrath, S. Kendall, Sun Microsystems Laboratories SMLI TR-94-29, November 1994; partial failure, and 'The Myth of Quality of Service' (request identifiers)"
    external: true
  - title:    "NFSv4.1 (RFC 8881)"
    locator:  "§2.10.6 Exactly Once Semantics, §2.10.6.1 Slot Identifiers and Reply Cache, §2.10.6.5 Persistence"
    external: true
  - title:    "gRPC: Deadlines"
    locator:  "grpc.io/docs/guides/deadlines/, 'Deadline Propagation'"
    external: true
  - title:    "gRPC: Status codes"
    locator:  "grpc.io/docs/guides/status-codes/ — a closed set of codes, with detail apart"
    external: true
  - title:    Sagas
    locator:  "H. Garcia-Molina and K. Salem, Proceedings of ACM SIGMOD 1987, pp. 249-259, doi:10.1145/38713.38742"
    external: true
  - title:    "IBM CICS TS 6.x: Synchronization points"
    locator:  "IBM Documentation, CICS TS 6.x, 'Synchronization points' (recoverable resources backed out; 'Nonrecoverable resources are never backed out')"
    external: true
  - title:    The Confused Deputy (or why capabilities might have been invented)
    locator:  "N. Hardy, ACM SIGOPS Operating Systems Review 22(4), October 1988, pp. 36-38, doi:10.1145/54289.871709"
    external: true
  - title:    "UTF-8, a transformation format of ISO 10646 (RFC 3629)"
    locator:  "§3: the prohibition of U+D800 to U+DFFF, and the decoder's duty to refuse invalid sequences"
    external: true
  - title:    "Concise Binary Object Representation (CBOR), RFC 8949"
    locator:  "§3.1 (major types 0 and 1: unsigned and negative integers, the negative as −1 − n); §4.2 Deterministically Encoded CBOR"
    external: true
  - title:    Apache Arrow Columnar Format
    locator:  "arrow.apache.org/docs/format/Columnar.html, 'Buffer Alignment and Padding'"
    external: true
---

# Vox Foundation: Development Plan

This Plan builds Vox's first stage and its canonical codec. The first stage is
the one the Vox Survey ([VOX-0001](Survey.Vox.md)) and Seed's branch
Survey ([SEED-0009](../../seed/doc/Survey.Branches.md)) both name: an abstract
CLOS protocol and in-process queues within one image, with payloads validated
against the Datum profile and copied, so that Seed's branches can call one
another, and run their effects, through Vox before anything is encoded. The
codec follows, built on SpecOps's recursive manifests
([SPECOPS-0012](../../specops/doc/Plan.RecursiveManifests.md)), with Vox's
fixed structures declared as SpecOps's Survey of them sketches
([SPECOPS-0016](../../specops/doc/Survey.VoxManifests.md)). Seed's Survey of
its interchange ([SEED-0026](../../seed/doc/Survey.Interchange.md)) gives the
order in which Seed needs each part. The Plan settles provisional answers to
several of the Survey's open questions; those that concern the encoding stay
revisable until data depends on them.

Before any of it was built, a critique of the model by three independent
critics (VOX-0003) found that the Plan fixed interfaces on a
carrier that cannot fail, and settled the canonical format in terms of one
implementation's types. The Plan was amended in answer before its third step:
a chain is an ordered batch, not a commit; a word's outcome may be unknown; an
operation declares its effect class, its payload's shape, and the authority it
requires; nested calls cannot deadlock the in-image carrier; Datum's values are
defined by the format, not by Lisp's types; and the encoding is specified
before it is coded. How a commit recovers is left open, for a Plan with Seed.

## Problem

Seed needs Vox now: its branches are to call one another through `grow` with
the semantics a call across images will have, and to queue their effects as
words carried out at commit (SEED-0009, "Effects as queued words"; SEED-O15;
SEED-O19). Seed asks first for the in-image stage, with payloads validated
against Datum and copied, then for Datum itself, symbols of registered
packages, and failures as conditions (SEED-0026, "Between Images: Vox"). None
of this needs an encoder, and all of it fixes interfaces that every later
carrier must keep.

The codec is different. Its type codes and canonical rules are the hardware's
format in draft, and once signed or stored data depends on them they cannot
change without a new version (VOX-0001, "The encoding"). Its decoding of
Datum trees is the use case SpecOps's recursive manifests wait for
(SPECOPS-D148), and SpecOps's recursion design waits in turn on how Vox's
first encoder is built (SPECOPS-0013, SPECOPS-O65). A codec written as a
walker now would be replaced when recursion arrives; one built on recursive
manifests must wait for SpecOps's release 0.3.0.

The forces are therefore: Seed's need, which is immediate and needs no
encoding; the codec's permanence, which argues for deciding its rules with
care; and the coupling with SpecOps, which argues for building the codec once,
on recursion.

## Goals

- Seed's branches can call one another, and run chains of effects, through a
  Vox carrier within one image, with the semantics a call across images will
  have: payloads validated and copied, symbols resolved and never interned,
  failures delivered as conditions.
- The protocol of words, endpoints, carriers, and completions is defined so
  that later carriers implement it without a change of interface — including
  the outcomes, such as a word whose fate is unknown, that the in-image carrier
  seldom produces — and one suite of tests, with faults injected, checks every
  carrier against it.
- An endpoint's operations declare their effect class, their payload's shape,
  and the authority they require, so that what an endpoint serves can be
  described, checked before a handler runs, and retried only where it is safe.
- Datum's values are defined by the format, and its encoding is specified
  before it is coded. The codec is built once, on SpecOps's recursive
  manifests, canonical on writing and on reading, with golden encodings derived
  from the specification and meant to outlive the implementation.
- Vox's fixed structures are declared as SpecOps manifests in this
  repository, testing the manifest layer on a format of the program's own.

## Settled Decisions

### VOX-D1 — The in-image stage comes first; the codec is built on SpecOps's recursive manifests, with no walker

**Status:** Accepted
**Context:** The in-image stage needs no encoder (Problem). SpecOps's
recursion is release 0.3.0, after its format demonstrations; the steward will
expedite SpecOps's remaining demonstrations, Lexter's formats and ELF, so that
recursion follows them ahead of Vox's codec work. A walker over one node's
manifest works today (SPECOPS-0016) but would be replaced, and the recursive
manifest brings the bounds a walker writes by hand into the layer
(SPECOPS-D141, SPECOPS-D142, SPECOPS-D145).
**Decision:** Vox's work proceeds in this order: the scaffold, Datum within
one image, and the in-image carrier, while SpecOps completes its
demonstrations and builds recursion; then the codec, built directly on
SpecOps 0.3.0, with Vox's Datum values as a test format of recursion. Vox
writes no walker of its own as a codec; the small walker kept as the
specification's test oracle (VOX-D23) is not one, and is
never used to carry words. What SpecOps must give the codec is stated as
tested properties, not as a release number, and a fallback is written if the
release slips or its recursion falls short of them (VOX-D23).
This answers VOX-O5, and SPECOPS-O65 from Vox's side.
**Alternatives:** A walker first, moved to recursive manifests later (not
taken: it would be written twice); a joint design of recursion now (not taken:
the steward chose to finish SpecOps's demonstrations first). The cost of
waiting is two projects held to one schedule; it is defensible because the
parts Seed needs first need no codec, and is bounded by the corpus and oracle
built now and the written fallback (VOX-O35).

### VOX-D2 — Systems, tests, and dependencies

**Status:** Accepted
**Context:** Vox is a Common Lisp system meant as a reference for hardware,
and should load where SpecOps does. Its carriers need threads, locks, and
condition variables, and queues between threads. SpecOps and Origin test with
FiveAM and cl-hamcrest under the Square layout. lparallel, on whose queues and
kernel the in-image carrier was modelled (Prior Art), is already loaded by
April and the steward's other systems, and depends only on Alexandria and
bordeaux-threads, whose older interface it uses and version 0.9 keeps beside
`bt2`. Its `lparallel.queue` gives a queue whose pop blocks, with a timed
`try-pop-queue`. But a queue of fixed capacity waits without limit when it is
full: it has no timed push, cannot admit several items at once or reserve a
place, and does not export the condition variable on which a waiter for space
would wait (cited, lparallel) — and VOX-D7 admits a chain's words and reserves
their completions' places whole, within a timeout. lparallel's kernel is a
pool shared by the image for parallel computation, whose tasks' errors are
transferred to their callers.
**Decision:** The system `vox` holds the library and `vox/test` its tests,
which follow Square: their own package, helpers, and test files, a root suite
with runners, and `test-op` on `vox`. Threads, locks, and condition variables
come from bordeaux-threads, through its `bt2` interface. The in-image
carrier's queues are lparallel's unbounded queues, from `lparallel.queue`, so
that no push ever waits. A carrier's bound is Vox's own count of admitted
words and reserved completions, kept under a lock and condition variable of
its own, which admits a word or a chain whole or not at all, within a timeout
(VOX-D7, VOX-D9). No queue of fixed capacity from lparallel is used. An
endpoint's workers are threads Vox makes with `bt2` and supervises itself
(VOX-D9, VOX-D19); lparallel's kernel, promises, and futures are not used. The
codec's step adds the SpecOps core, at release 0.3.0 or later, and Babel for
UTF-8, as SpecOps's WebAssembly module uses it (SPECOPS-D161). Nothing else is
added without a decision naming it.
**Alternatives:** SBCL's `sb-thread` directly, as Origin uses (not taken: it
would tie Vox to one implementation); SpecOps as a dependency from the start
(not taken: the first steps do not use it); a queue written for Vox on `bt2`,
as the first version of this decision implied by naming no other dependency
(not taken: it would rewrite a queue the steward's systems already load, and
the part lparallel lacks, admission, is Vox's to write either way);
lparallel's queues of fixed capacity as the carrier's bound (not taken: a
worker writing a completion to a full queue would wait without limit, the
stall of VOX-O33, and a chain could not be admitted whole); lparallel's kernel
as the endpoint's workers (not taken: its pool is the image's, and its handling
of a task's errors would stand between Vox and the failures as data of VOX-D8,
the supervisor of VOX-D9, and the inline calls of VOX-D19); ChanL's channels
(cited) (not taken: a sender on a full channel likewise waits without limit,
its `select` over several channels is nothing the carrier needs, and it is
less used than lparallel); an actor framework, such as Sento (cited) or
cl-actors (cited) (not taken: Sento is maintained and portable, but its
synchronous `ask-s` deadlocks an actor that calls itself, which VOX-D19 rules
out; a failure reaches the caller as a condition object, not as VOX-D8's data;
its futures are built around callbacks, which VOX-D7 declines; a message
carries no deadline or authority, and nothing reserves a completion's place;
when a worker is lost it requeues the rest of its batch, where VOX-D9 ends the
running word as `:unknown` and its chain as `:skipped`; it adds eight systems,
log4cl among them; it has a remoting and wire format of its own, beside the
exchange Vox is; and its mailbox, one inbox with replies to the sender, is not
the queue pair that models the shared-memory carrier, VOX-D9. cl-actors starts
a thread for every message sent, bounds no queue, stops an actor with
`destroy-thread`, and was last changed in 2019).

### VOX-D3 — Datum is checked against a profile, as a tree, within limits

**Status:** Accepted
**Context:** Seed asks that payloads be checked against Datum even when
nothing is encoded, catching closures, cycles, and unbounded depth
(SEED-0026, "Between Images: Vox"). The Survey's Datum is numbers, characters,
strings, keywords and symbols of registered packages, `T` and `NIL`, proper
lists, and general vectors, as trees, bounded in depth, length, and total size
(VOX-0001, "Payload profiles").
**Decision:** A profile is an object holding its limits. Checking a value
against the Datum profile accepts integers, ratios, single and double floats,
characters, strings, keywords, `T`, `NIL`, symbols of registered packages,
symbol descriptors (VOX-D5), proper lists, and general vectors, as Datum's
value model defines them (VOX-D22), and refuses everything
else: functions, streams, structures and instances, hash tables, improper
lists, specialized arrays other than strings, and characters that are not
Unicode scalar values, with any string that holds one. A cycle is refused
whatever it passes through. A cons, string, or vector reached twice without a
cycle — as `append` shares its last argument, and a compiler may make one
object of two equal literals — is copied apart: each occurrence is copied on
its own, and counts against the limits each time (VOX-D4), which also bounds
the expansion of a heavily shared structure. Symbols, characters, and numbers
may occur any number of times. A value that passes is copied as a tree, with a
NaN written as the codec would write it (VOX-D13). A refusal signals a
`datum-error`, whose subclasses name its cause — a value outside the profile, a
cycle, or a limit exceeded, with the limit's kind — and the path to the
offending element. Complex numbers and arrays that are not simple are settled
by VOX-O20.
**Alternatives:** A predicate without conditions (not taken: a refusal should
say what and where); refusing a cons reached twice, as the first version of
this decision did (not taken: ordinary code and the file compiler share conses
the programmer never meant to share, and a receiver loses that sharing as it
loses a shared string's; refusing it was a ground accepted for strings and
refused for conses, VOX-O38); refusing repeated strings
and vectors as well (not taken: two equal literals may be one object without
the programmer's meaning it); passing a repeated cons, string, or vector by
reference to its first occurrence (deferred to VOX-O6: equal payloads would
encode differently by the identity of their parts, breaking canonical form;
nested references could stand for a far larger tree than they occupy; and
every carrier would have to keep the sharing. The space a repeated array would
save belongs to exchange buffers, which name one region from several words at
no cost, and to content-addressed array blocks, for the Arrays profile's Plan,
after the content hash the architecture record proposes for frozen arrays,
cited, §3.2); accepting any Lisp character (not taken: UTF-8 cannot encode a
surrogate, so the in-image stage would accept what the codec must refuse,
VOX-O37).

### VOX-D4 — Payloads are copied at submission, in the same pass that checks them

**Status:** Accepted
**Context:** Within one image a payload would share structure with its
sender, and branches change their input destructively, so a receiving branch
could corrupt its caller's data in the image where a call across images never
would (SEED-0009, "Copy semantics within one image"). Common Lisp cannot
enforce a declaration of immutability.
**Decision:** The in-image carrier copies every payload when a word is
submitted, and every result when a completion is written, with `copy-datum`,
which checks the value against the profile as it copies it. Sender and
receiver never share structure, and a value refused by the check is never
partly delivered. Strings are copied as simple strings, and general vectors as
simple vectors. The payload's copy is made on the submitting thread and the
result's on the serving worker, once per word of a chain, so what a copy may
cost is bounded by the profile's limit on size (VOX-D11), not only by its
counts.
**Alternatives:** Payloads declared immutable (not taken: unenforceable);
copying only on request (not taken: the in-image semantics would differ from
every other carrier's).

### VOX-D5 — Symbols resolve through the receiver's registry; others become descriptors; nothing is interned

**Status:** Accepted
**Context:** The Survey resolves keywords and symbols of registered packages,
and carries any other symbol as a descriptor of package and name, never
interned (VOX-O3). Seed's forms need some symbols of other packages,
such as the Classic class a lens describes (SEED-O112). A carrier within one
image must give the result a carrier between images would.
**Decision:** `T` and `NIL` always resolve, and a keyword resolves to the
receiver's keyword of that name if its image has one. Each endpoint keeps a
registry of the packages whose symbols it resolves. An external symbol of a
registered package crosses as itself; an internal symbol of a registered
package, or a symbol of any other package, crosses as a `symbol-descriptor`
holding its package's name and its own, which is itself Datum and is never
interned or resolved automatically. The receiving endpoint's registry decides,
so the in-image carrier applies it while it copies. An uninterned symbol is
refused. On the wire, a symbol other than a keyword is written as its
package's name and its own, and a descriptor is written exactly as the symbol
it names, so the bytes do not depend on the sender's registry. The receiver
resolves a symbol with `find-symbol`, never `intern` — a keyword in the keyword
package, any other only if its package is registered and the symbol is external
in it — and packages are named by their names, never their nicknames. A symbol
that does not resolve, a keyword the receiver lacks among them, fails closed:
the word is refused before its handler runs, unless the operation declares that
its payload accepts descriptors (VOX-D21), in which case the
symbol arrives as a descriptor. A payload's meaning therefore depends on the
receiver's registry, and a log that must reproduce that meaning records the
registry under which each entry was decoded, or keeps descriptors only. This
answers VOX-O3 provisionally.
**Alternatives:** Keywords only, as Impulse sends (not taken: names of classes
would lose their packages, SEED-O112); one registry for the image (not taken:
endpoints in one image may serve different peers); every symbol of a
registered package resolved, internal ones included (not taken: registering a
package would expose symbols its authors never exported, the registry "drawn
too wide" that SEED-O112 warns of); an unresolved symbol always delivered as a
descriptor, as the first version of this decision had it (not taken: a handler
written for a symbol receives a descriptor and fails, or misbehaves, without
saying why, VOX-O34); a keyword the receiver lacks
interned on receipt (not taken: it is the unbounded growth of a table that
nothing collects, Erlang's atom table).

### VOX-D6 — Words, endpoints, carriers, and completions are CLOS protocol classes; operations resolve through the endpoint's table

**Status:** Accepted
**Context:** The Survey's carriers, endpoints, and completion handling are
extensible families (VOX-0001, "Why the substrate fits"), and a name from
outside the image should select code only through a table the receiver keeps
(SEED-0026, "Security Considerations").
**Decision:** A word carries an identifier (VOX-D17), an
operation named by a keyword, a Datum payload, a list of buffer references, a
deadline (VOX-D19), an authority (VOX-D20),
and flags, the chain flag first among them. An endpoint keeps an operation
table from keywords to handlers, filled by `define-operation`, which also
records each operation's effect class (VOX-D18), its
payload's shape (VOX-D21), and the authority it requires; a
word whose operation is not in the serving endpoint's table is refused and
runs nothing. A carrier connects a submitting endpoint to a serving one
through a queue pair. A completion records the word it completes, a status, a
result payload, the operation's effect class, and error detail. The protocol's
generic functions are what every carrier implements; the in-image carrier is
the first implementation.
**Alternatives:** Words as plists, as Seed's queued effects are today (not
taken: a word's fixed fields, and the checks made of them, need a defined
shape, which a plist does not give; a word still prints as a plist for
people, and Seed's effects convert to words where they are submitted);
operations resolved by `find-symbol` and `symbol-function` (not taken: a name
from outside would select arbitrary code).

### VOX-D7 — The submitting interface is `vox-submit`, `vox-await`, `vox-resolved-p`, and `vox-cancel`

**Status:** Accepted
**Context:** Submitting work and receiving its outcome are separate events on
every carrier: a word crosses a queue, an endpoint serves it in its own time,
and its peer may be slow, busy, or gone. Seed's first uses need a result to
continue — `grow` returns a branch's output — but its effects executor submits
a chain and need only learn whether it succeeded, and a caller that holds
several words in flight must be able to test one without blocking, give up
on one it no longer needs, and bound how long it waits, both for a place in a
full queue and for an answer. The architecture record designs completions as
futures, naming `vox-submit`, `vox-await`, `vox-resolved-p`, and `vox-cancel`
(cited, §3.2, §5), and a software completion object is the design the
candidate `FUTURE` type would implement.
**Decision:** `vox-submit` takes a word, or a chain of words, and an optional
timeout, and returns its completions as soon as the words are admitted. A word
is admitted only when a place is free for it in the submission queue and a
place is reserved for its completion; a chain is admitted whole, only when
places are free for all its words and their completions, or not at all. If no
such places open within the timeout, `vox-submit` signals `vox-timeout` and
queues nothing. The carrier moves every completion into the completion object
the submitter holds as soon as it is written, whether or not anyone awaits it,
so a worker never waits for a reader, and an unawaited completion holds no
place that admission needs. `vox-await` waits for a completion, with an
optional timeout, and returns its result or signals its failure.
`vox-resolved-p` tests a completion without waiting. `vox-cancel` withdraws a
word that has not started, which then completes with the status `:cancelled`;
a word already running finishes, and `vox-cancel` returns false. Only the
endpoint that submitted a word may cancel it (VOX-D20). A
timeout in `vox-await` signals `vox-timeout`, with the restarts `wait-again`
and `abort`; `abort` abandons the completion — the word is not withdrawn,
unless the caller cancels it, and its result is discarded when it arrives.
**Alternatives:** Callbacks in place of awaiting (not taken: a callback runs on
a thread the caller does not control, and failures would reach it outside the
caller's handlers; callbacks can be built on completions where wanted); a
single blocking `vox-call` that submits and awaits at once (not taken as the
only form: it would serialize every caller's words, and chains, polling, and
cancellation need the completion; it is a convenience over `vox-submit` and
`vox-await`, which may be added); a completion queue bounded with an eviction
status, which a completion reports when it was dropped unread (not taken: the
in-image carrier needs no queue the submitter must drain, and a reserved place
cannot be exhausted, VOX-O33); chains admitted word by
word (not taken: a chain cut off partway by a full queue would run a prefix the
submitter never meant to run alone).

### VOX-D8 — Failures cross as data; the caller's side signals them, with its own restarts

**Status:** Accepted
**Context:** The Survey leaves open whether a failure's restarts are the
caller's or the failing endpoint's (VOX-O16, SEED-O108). A
condition object is local to its image and belongs to the Never profile. A
failure that crosses as data needs nothing held open, and any peer can take
part, as Impulse's answers do (ORIGIN-D24).
**Decision:** An error signalled by a handler is caught at the serving endpoint
and becomes a completion with the status `:failed`. Its error detail is Datum:
a public failure code, the operation, and the word's identifier. The code comes
from a closed vocabulary, after gRPC's status codes — provisionally
`:unknown-operation`, `:invalid-payload`, `:unauthorized`,
`:deadline-exceeded`, `:call-cycle`, `:handler-error`, and `:internal` — which
grows only by decision, so that a remote caller can act on a failure without
parsing a class name. The condition's class name and printed message are
diagnostic detail, kept by the serving endpoint and disclosed only by an
endpoint that chooses to, through a generic function whose default discloses
nothing more; one that discloses prints the message under a handler that falls
back to the class name if printing signals, and within a bound on the message's
length. This answers VOX-O22. A word refused before it runs
(VOX-D17) carries the same detail, with the code of its
refusal. `vox-await` on a completion that failed, was refused, or ended with
its outcome unknown signals `vox-remote-error`, carrying the detail and the
status, with the restarts `retry-submission`, `use-value`, and `abort` — the
record's restarts (cited, §5), with the standard `use-value` in place of
`use-partial-result`, since a failed word in this Plan returns no partial
result. Retrying is the caller's choice, and `retry-submission` is offered only
where the operation's effect class makes it safe (VOX-D18); a
carrier never retries by itself. This answers VOX-O16 for the first carrier;
restarts held open by the failing endpoint may be added later.
**Alternatives:** Restarts held open by the failing endpoint, as Swank's
debugger holds them (not taken now: it holds resources for the wait and needs
a peer that understands restarts); both from the start (not taken: one is
enough for Seed's first use); the condition's class name and printed message
as the public default, as the first version of this decision had it, or the
class name alone, as VOX-O22 sketched (not taken: a class name can itself
disclose an implementation's internals, and printing a message runs code that
may signal or loop while the detail is built, VOX-O39);
`retry-submission` offered for every failure, with the caller answering for a
repeated effect, as the first version had it (not taken: an effecting word may
have changed state before it failed, so the restart readily offered is the
unsafe one, VOX-O25).

### VOX-D9 — The in-image carrier is a bounded queue pair served by the endpoint's workers

**Status:** Accepted
**Context:** The in-image carrier is the first stage of the record's staged
path, queue-mediated threads within one process (cited, §11), and the model
of the shared-memory carrier's queue pairs that follows it.
**Decision:** The in-image carrier holds a submission queue and a completion
queue between two endpoints. The serving endpoint runs a bounded set of worker
threads, one by default, which take words in order, run their handlers, and
write their completions; completions are delivered in the order words finish. A
word a handler submits within the call it serves runs as
VOX-D19 says, so that nested calls cannot exhaust the workers.
A full submission queue makes `vox-submit` wait, within the timeout it is given
(VOX-D7, VOX-O23). An endpoint catches every `error` a handler signals and
turns it into a failure (VOX-D8). A condition that is not an error, such as
exhausted storage, or a non-local exit that leaves the handler, ends the
worker; the endpoint's supervisor then resolves the word that worker was
running with the status `:unknown`, since it may have partly run, and the words
chained after it as `:skipped` (VOX-D10), and starts a replacement worker. This
answers VOX-O24. Tests may instead run a carrier in an immediate mode, in which
a handler runs on the submitting thread before `vox-submit` returns; immediate
mode is for functional tests only, and is never evidence that a carrier makes
progress, which the conformance suite tests on worker threads.
**Alternatives:** A thread for every word (not taken: unbounded); immediate
mode only (not taken: it would hide the ordering and concurrency every later
carrier has, and is the one mode in which nested calls cannot deadlock,
VOX-O27); catching every serious condition (not taken: a
handler that has exhausted storage leaves its worker in no state to continue).

### VOX-D10 — Chains are linear, ordered batches; a word that does not succeed skips the words chained after it

**Status:** Accepted
**Context:** Command chaining runs the next CCW when one ends, and Seed's
effects are a chain carried out at commit (VOX-0001, "Vox words and
channel programs"). The Survey leaves open what chaining means
(VOX-O19). CICS's syncpoint, which Seed's executor follows, is not its
queueing but its recovery: changes to recoverable resources are committed or
backed out together, and a commit that fails is retried, while nonrecoverable
resources are never backed out (cited, IBM CICS TS 6.x: Synchronization
points). A chain of words, which runs forward only, has none of that
(VOX-O25).
**Decision:** A chain is an ordered batch, not a transaction. It is a list of
words, each but the last carrying the chain flag, admitted whole (VOX-D7) and
carried out in order on one worker, with no return to the submitter between
them; a carrier bounds a chain's length, at 64 words by default, and refuses a
longer one. If a word fails, is refused or cancelled, or ends with its outcome
unknown, every word chained after it completes with the status `:skipped`,
naming the word that ended the chain. Nothing is undone: the words before it
have taken effect, as their completions say, and the word that ended the chain
may have changed state before it signalled. A caller that submits a chain of
effects reads its completions to learn what was applied, and reconciles it
itself, or through a commit whose recovery is still to be designed
(VOX-O44). A chained word cannot use an earlier word's result:
buffer references pass through unchanged. Intermediate completions, chains
held and resumed, and graphs of dependent words (cited, §5) are later work.
This answers VOX-O19 in part.
**Alternatives:** Continuing past a failed word (not taken: a chain's later
steps usually depend on its earlier ones, as Seed's effects do); chains left
to the caller (not taken: chaining is the channel model's saving of round
trips); a policy chosen for each chain — sever, continue, or compensate — and
compensating words run in reverse when a later one fails, after *Sagas*
(cited) (deferred to VOX-O44: compensation is a commit
protocol, which belongs with Seed's).

### VOX-D11 — The Datum profile's limits have defaults, and an endpoint may tighten them

**Status:** Accepted
**Context:** Everything Vox reads is bounded (VOX-0001, "Security
Considerations"), and SpecOps's recursive manifests bound depth at 64 by
default (SPECOPS-D142), after Cap'n Proto.
**Decision:** The Datum profile's defaults are a depth of 64; 65,536 elements
in a list or vector; 1,048,576 characters in a string; 1,048,576 values in
all, a string's characters counting among them; an integer of at most 4,096
bits, each of a ratio's two integers held to it; and 16,777,216 octets in all,
counted as the payload's size when encoded, characters by their UTF-8 octets
and integers by theirs, so that what crosses is bounded by what it costs and
not only by how many parts it has. `check-datum` enforces every limit while it
copies, and the codec's read budget is set from the same size. An endpoint may
set lower limits for what it receives; a higher limit is a profile of its own,
named as such. The defaults are provisional, to be revised before the codec's
format is frozen by measuring live bytes, allocation, and the latency of
status under mixed bulk and control traffic, not only messages a second.
**Alternatives:** No defaults (not taken: an unbounded check is the failure a
limit prevents); the codec's limits only (not taken: the in-image stage must
refuse what the codec would refuse); counts alone, as the first version of
this decision had them (not taken: a million strings of a million characters
each passed every count, and an integer is one value however large,
VOX-O30); exchange buffers for the in-image carrier, so
that bulk data is not copied (deferred: they belong to the shared-memory
carrier's Plan, and a limit on size keeps in-image payloads small until then).

### VOX-D12 — Vox assigns provisional type codes on the layout of Psyche's tags, with one integer kind

**Status:** Accepted
**Context:** The architecture record structures its 8-bit tag by the upper
nibble — heap-reference types, immediates and system types, instance headers —
but assigns no values, and reserves system-type subtypes for Vox word
descriptors and exchange-buffer tokens (cited, §3.2; VOX-O1).
**Decision:** Vox assigns one-byte type codes for the value kinds of Datum's
value model (VOX-D22), laid out on the record's nibbles:
kinds the record treats as immediates or system types under upper nibbles 8 to
B, heap-reference kinds under 0 to 7, and no codes under C to F, which hold
instance headers. An integer is one kind with two codes, one for integers that
are not negative and one for negative integers, each followed by a magnitude in
minimal LEB128, the negative code writing −1 − n as CBOR's major type 1 does
(cited, RFC 8949), so that every integer has exactly one encoding whatever its
size and whatever an implementation's fixnum range. The codes are assigned in
the specification of the encoding (VOX-D23), once the value
model is closed, and are one table in Vox's source. The mapping from wire codes
to Psyche's tag families is a second table, in the promised Reference, so that
each can change without the other; whether a value is a fixnum or a bignum is
decided where it is materialized, by the image or hardware that holds it. The
codes are provisional, as format version 0, until the format is frozen, and
are offered to the architecture record for adoption; if the record declines
them or assigns differently, the software format keeps its codes under its own
version and the mapping table records the difference. This answers VOX-O1
provisionally.
**Alternatives:** Waiting for a joint assignment with the architecture record
(not taken: the codec needs codes, and a provisional table is the proposal);
codes unrelated to the record's layout (not taken: the software format is the
hardware's in draft); a fixnum code and a bignum code chosen by the value's
Lisp type, as the Survey's table had them (not taken: the fixnum range is
implementation-defined, so one value would have two encodings across
implementations, VOX-O29); two integer kinds split at a
boundary the format fixes (not taken: one kind needs no boundary, and the
split adds a rule without adding information); integer kinds of fixed widths,
8, 16, 32, and 64 bits (not taken: a Lisp integer has no width, so the width
would carry nothing a receiver keeps, and widths belong to element types in the
Arrays profile; minimal LEB128 already writes small integers in one or two
octets); a length prefix in the first octet, as CBOR's or QUIC's integers have,
in place of LEB128 (not taken now: SpecOps reads LEB128, and VOX-D14 uses it
throughout; kept in view, since a hardware parser finds a length in the first
octet easier than a loop over octets).

### VOX-D13 — Floats are bit-exact; negative zero is kept; NaNs have one canonical form

**Status:** Accepted
**Context:** The Survey writes floats as their IEEE bits and leaves NaNs and
negative zero open (VOX-O2). RISC-V canonicalizes NaNs and ARM propagates their
payloads (cited, §3.8); SpecOps keeps a NaN's payload on SBCL only
(SPECOPS-0016).
**Decision:** Single and double floats are written as their bits; a single
float is never widened. Negative zero and the infinities are kept. A NaN is
written as one quiet NaN of its width, whatever its payload, and a decoder
refuses any other NaN; `copy-datum` writes a NaN the same way, so that the
in-image stage and the codec deliver the same value (VOX-D3). A float of
another format is refused unless the implementation represents it as a single
or double float. On an implementation that cannot represent NaNs or infinities,
a decoder that reads one refuses it with the decoder's own condition, naming
the value's bits, rather than failing in the conversion from bits to a float.
This answers VOX-O2 provisionally.
**Alternatives:** NaN payloads kept (not taken: implementations disagree, and
two NaNs of different bits would make one value two encodings); negative zero
folded to zero (not taken: Common Lisp distinguishes them).

### VOX-D14 — A word has one fixed-width layout on every carrier; frames differ by carrier

**Status:** Accepted
**Context:** A CCW is a fixed record. A word in a queue in shared memory is
read in place and may be patched, which needs fixed widths; a frame on a
stream suits LEB128 (VOX-O13, SPECOPS-O63).
**Decision:** A word's and a completion's fixed parts are of fixed width,
read in place, the same on every carrier, with their variable parts — the
payload and any buffer references beyond the fixed part — following as bodies
whose lengths the fixed part gives. Frames carry words on streams, with LEB128
lengths, and a queue in shared memory holds words without frames. Datum
payloads use LEB128 throughout. The logical word — its fields and what each
means — is specified apart from any binding of it to bytes, and the fixed part
reserves room for a version and for the length of an extension. The width
stays provisional, and nothing is fixed by use, until the word's fields are
listed (VOX-O21, VOX-O11), the deadline and authority among them
(VOX-D19, VOX-D20), and the shared-memory
carrier's Plan has designed its queue's entry, with which the width is then
settled; that Plan compares one fixed layout with a binding native to its ring
and a length-delimited binding on streams, on the same calls. This answers
VOX-O13 provisionally.
**Alternatives:** LEB128 everywhere (not taken: a word could not be read or
patched in place); a different word layout for each carrier (not taken now: a
word would change form as it crossed carriers; the shared-memory carrier's
Plan weighs it again against one layout, since a common logical word does not
require a common binding, VOX-O36); fixing the width now
(not taken: the reason for fixed widths belongs to a carrier not yet designed,
and the width of a fixed record is what cannot grow without a new version).

### VOX-D15 — Canonical checks: Vox asks the layer for minimal LEB128 and truncation, and checks values itself

**Status:** Accepted
**Context:** A canonical decoder of untrusted input must refuse non-minimal
LEB128, bound integers' values, refuse fields cut short, refuse non-canonical
NaNs and unknown tags, intern nothing, and never continue past a failed check
(VOX-0001, "Vox and SpecOps"; VOX-O14). A recursive read gives
values, not their encodings, so a non-minimal LEB128 cannot be seen after it.
**Decision:** Vox asks SpecOps to settle SPECOPS-O62, an option by which an
LEB128 field refuses a form longer than its value needs, and SPECOPS-O67, one
condition for every field cut short, with or before release 0.3.0. Vox's
conversion from the plists a read gives checks itself: integers' sizes against
its limits; NaNs; ratios, whose denominator must exceed one and share no factor
with the numerator; symbols; tags; and strings, which must be UTF-8 in its
shortest form, of Unicode scalar values only, with no sequence cut short
(cited, RFC 3629) — a rule of the format, checked by Vox, not a behaviour left
to Babel. The decoder then re-encodes the value it read and compares the result
with its input, octet for octet, which refuses any form the encoder would not
produce without listing each; this checks the canonical form of the bytes just
read, within one implementation, and is not a test of how another receiver
materializes the value. Vox's decoder never uses `(:check nil)` or the layer's
`continue` and `use-value` restarts, and is never compiled at `(safety 0)`.
Until SPECOPS-O62 is settled, the codec is not used on untrusted input. This
answers VOX-O14 provisionally.
**Alternatives:** Every check in Vox (not taken: minimal LEB128 can be checked
only as it is read, and every canonical format needs it); every check in the
layer (not taken: the profile's limits and its symbol rules are Vox's); UTF-8
left to Babel, which refuses malformed input today (not taken: that is a
dependency's behaviour, untested in SpecOps's probes, not a rule of the format,
VOX-O37).

### VOX-D16 — Vox supplies the protocol and a worked effects executor; Seed adopts them and may take the executor over

**Status:** Accepted
**Context:** Seed's effects are Lisp data shaped like Vox words, run by an
executor at commit, and Seed asks whether the executor should already implement
the Vox carrier protocol (SEED-O19). Seed's own `grow` adapter is Seed's code.
**Decision:** Vox's Plan delivers the protocol, the in-image carrier, and a
worked example of an effects executor: effects queued as words during an act
phase, submitted as a chain at commit, and discarded if the act fails, with a
test double of a branch. The executor's contract says that the chain is an
ordered batch (VOX-D10): discarding the queue undoes the act phase only, before
any effect runs, and once the chain is submitted nothing is undone. The example
demonstrates a chain whose third word fails after the first two have taken
effect — what its completions report, how the application reconciles it, and
that `retry-submission` is offered only for the words whose effect class allows
it (VOX-D18) — so that it does not teach a recovery it cannot
supply. How a commit recovers is VOX-O44. Seed's own Plan
adopts them and writes the `grow` adapter. Seed may later take the executor and
adapter over; Vox's example then remains as a historical artifact that Vox's
own tests use.
**Alternatives:** The Seed adapter and executor in Vox's Plan, as its
acceptance test (not taken: the adapter is Seed's code); everything left to
Seed (not taken: the executor is the first test of chains).

### VOX-D17 — A word's outcome may be unknown, and its identifier suppresses duplicates where an operation promises it

**Status:** Accepted
**Context:** On every carrier after the first, the commonest bad outcome is
that the caller cannot know what happened: a word may have run, partly run, or
never arrived, and a caller that has lost the connection sees the same evidence
in each case. The statuses VOX-D7 to VOX-D10 name each assert what happened,
and the interfaces are fixed on a carrier that cannot lose a word
(VOX-O26). Retrying until a word succeeds is the design
whose requests are processed "two, three, four, or more times" until request
identifiers are added to the protocol (cited, A Note on Distributed
Computing), and even idempotent writes need exactly-once execution when a
delayed original can overtake its own retry (cited, NFSv4.1, §2.10.6).
**Decision:** A word passes through these states: submitted, when it is
admitted to the carrier (VOX-D7); refused, when the serving endpoint has
declined it without running it — its operation unknown, its payload not of the
operation's shape, its authority insufficient, its deadline already past, or
its call a cycle that cannot run inline; accepted, when the serving endpoint
has taken it to run; and ended, with a terminal status. The terminal statuses
are success, `:failed`, `:refused`, `:cancelled`, `:skipped`, and `:unknown`. A
word is `:refused` only when it is known not to have run, so that it may be
corrected and submitted again; it is `:unknown` when it may have run, wholly
or in part, and no completion can say which — on the in-image carrier, when
the worker running it is lost (VOX-D9), and on later carriers, when the
carrier or the peer is lost after the word was submitted. `:unknown` is
distinct from `:failed`, which reports that the word ran and failed. A word's
identifier is assigned by the submitting endpoint and is unique among the
words that endpoint has submitted while it lives. A serving endpoint
suppresses a second word with the same identifier from the same submitter only
where the operation declares that it does, with how long identifiers are
remembered (VOX-D18); Vox does not require every operation to
promise it, and an endpoint that does across its own restarts keeps the record
of what it ran consistent with the effect. A restart that asks the serving
endpoint what became of a word whose outcome is unknown belongs to the carriers
that can lose words, and their Plans.
**Alternatives:** An outcome that cannot be known folded into `:failed` (not
taken: a caller would retry an effecting word that ran); exactly-once execution
for every operation, after NFSv4.1's sessions (not taken: it needs a durable
reply cache at every serving endpoint, which not every service can keep);
leaving the request's lifecycle to the socket carrier's Plan (not taken: the
statuses are part of the interface this Plan fixes, and "Handlers do not
change" holds only if the outcomes they report are named from the start).

### VOX-D18 — Operations declare their effect class, and a retry follows it

**Status:** Accepted
**Context:** Origin's ladder of effects — safe, idempotent, effecting —
decides which requests may be retried, replayed, or issued automatically
(SEED-O109; VOX-O17). VOX-D8 offered `retry-submission` on every failure, and
warned that retrying a word whose effect accumulates may repeat it; a failed
word may have changed state before it signalled, and its chain's earlier words
have taken effect (VOX-D10). The restart the caller is readily offered was the
unsafe one, and the decision on effect classes was to follow the carrier
protocol instead of being made with it (VOX-O25).
**Decision:** `define-operation` declares an operation's effect class:
`:safe`, for an operation that changes nothing; `:idempotent`, for one that
has its effect once however often it runs; or `:effecting`. An operation that
declares none is `:effecting`. An effecting operation may further declare that
its endpoint suppresses duplicates of a word's identifier, and for how long
(VOX-D17). The serving endpoint's table holds the class, and
a completion carries it. `vox-remote-error` offers `retry-submission` for a
word that was refused, since it did not run; for a safe or idempotent word; and
for an effecting word whose operation suppresses duplicates, which is
resubmitted under its own identifier. It is not offered for any other
effecting word that failed, or whose outcome is unknown: the caller uses
`use-value` or `abort`, or a recovery the operation's own vocabulary supplies.
No carrier retries a word by itself. A log of payloads replays only what is
safe to repeat. This answers VOX-O17.
**Alternatives:** The class carried by each word (not taken: the submitter
would assert the safety of code it does not run; the serving endpoint knows
what its operation does); the restart always offered, with the caller
answering for a repeated effect (not taken: VOX-D8's first version, the
unsafe default); classes deferred until a carrier can lose words (not taken:
the conformance suite would fix the restarts first).

### VOX-D19 — A handler's call to its own endpoint runs inline, every word has a deadline, and a call cycle is refused

**Status:** Accepted
**Context:** Seed's branches call one another through `grow` from inside their
handlers, as content branches call the clipboard and history branches
(SEED-0009, "Clipboard and history as branches"), and `grow` reaches the
in-image carrier first (SEED-0009, "Interlinks via Vox"). With one worker, a
handler that submits a word served by its own endpoint and awaits it waits on a
word queued behind itself; two endpoints that call each other deadlock both;
more workers only raise the number of waits needed to exhaust them. The wait
ends only at a timeout, reported as slowness, with the word left to run after
its caller has gone. A channel program ran on an engine that never called back
into its submitter; a handler is Lisp that submits and awaits
(VOX-O27). Nothing bounds how long a handler runs, and no
caller's deadline reaches the handler; gRPC carries a deadline with each call
and propagates it to the calls it makes (cited, gRPC: Deadlines).
**Decision:** Each word carries a deadline, an absolute time the submitter
sets, or by default one the carrier gives, and, for a word a handler submits,
no later than the deadline of the word that handler serves. A handler reads its
word's deadline from its call context (VOX-D20), and
`vox-await` in a handler waits no longer than it. A word whose deadline has
passed before it starts is refused with the code `:deadline-exceeded` (VOX-D8).
A carrier does not interrupt a running handler, which Common Lisp cannot do
safely; a handler past its deadline is expected to stop, and its caller's wait
ends at the deadline in any case. A word's call context records the endpoints
its call has passed through. When a handler submits a word to a carrier served
by an endpoint already in its call context — its own endpoint, or one that
called it — the word runs at once on the submitting thread, with the same
checks and copies as on a worker, and its completion is resolved before
`vox-submit` returns, so that a call within one image can never wait for a
worker its own call holds. A carrier between images, which cannot run the word
on the submitting thread, refuses such a word with the code `:call-cycle`
instead of letting it wait. The conformance suite tests nested calls, calls in
a cycle between two endpoints, and call graphs across several endpoints and
carriers, on worker threads.
**Alternatives:** A waiting worker serving other words of its endpoint's queue
(not taken: handlers would run nested in one another's stacks, each seeing its
endpoint mid-call, without the call context's knowledge of why); workers that
submit but never await, or rejecting nested calls in the first release (not
taken: Seed's `grow` needs the result of the call it makes); a rule for sizing
worker pools by how endpoints nest (not taken: it lowers the odds of a deadlock
without removing it); deadlock detection by a supervisor (not taken: in one
image the call context makes it unnecessary, and between images refusal reports
the cause at once).

### VOX-D20 — A word carries authority, and the serving endpoint decides each operation's authority in a call context

**Status:** Accepted
**Context:** An operation table answers what can run, not for whom or on which
object. An endpoint that serves several peers holds the union of the authority
its handlers need, and a word that arrives with no authority of its own makes
the endpoint a confused deputy, a program acting with "authority stemming
from two sources" (cited, The Confused Deputy). Authenticating a carrier
(VOX-O9) answers who is connected, not whether this peer may invoke this
operation on this object, and a word relayed by another endpoint loses even
that (VOX-O31). The architecture record's word carries
"references and capabilities" (cited, §5), and the operating system's plans
realize them before Psyche as tokens and file descriptors (VOX-0001,
"Carriers"). The word's fixed fields are settled with the codec (VOX-D14), so a
field added later is a change of format.
**Decision:** A word has a field for authority: a Datum value the submitter
presents, such as a token, and later a reference to a capability; it is empty
in the in-image stage unless the submitter supplies one. For each word, the
serving endpoint builds a call context: the submitting endpoint as the carrier
names it, the word's authority, its deadline, and the endpoints the call has
passed through (VOX-D19). The context is bound while the
handler runs and is read with `vox-context`. `define-operation` may declare
the authority an operation requires. Before the payload's shape is checked, the
endpoint calls an authorization generic function with the context and the
operation; a word it does not authorize is refused with the code
`:unauthorized`. The default authorizes an operation that declares no
requirement. Cancelling a word is authorized in the same way, and by default
only its submitter may cancel it (VOX-D7). The conformance suite tests the
decisions apart: an operation, the object or session a word names, access to a
buffer, and cancellation.
**Alternatives:** Authority taken from the carrier's authentication alone (not
taken: the confused deputy); the authority field left to the socket carrier's
Plan (not taken: the word's layout is fixed with the codec, and handlers
written now would assume the endpoint's authority); capabilities now (not
taken: their form waits on the operating system's capability service and
VOX-O15; the field is the place they will occupy).

### VOX-D21 — Operations declare the shape of their payloads, checked before the handler runs

**Status:** Accepted
**Context:** Under the Datum profile a program's types do not cross: they are
taken apart into keyword lists and rebuilt by code written for each operation.
Vox fixes the syntax of the plist and left its schema — which keys, which kinds
of value, which are required — to each handler, unchecked; the sketch's
`destructuring-bind (&key symbol)` gives `NIL` for a missing key without
complaint and signals an implementation's internal error for a misspelt one.
VOX-0001 says that "a receiver validates meaning, against its own vocabulary,
and that check is the guarantee", but nothing gave a vocabulary a definition, a
place, or a check (VOX-O32). Impulse requires every
service to answer `describe`, and Seed's branches are to answer one too, with
their operations' input specs and effect classes (SEED-0009, "A mandatory
`describe`"; SEED-0026, "Vocabularies and Formats"; SEED-O118).
**Decision:** `define-operation` may declare its payload's shape: the keys of a
plist, each with the kind of value it takes — a Datum kind, a list or vector
of one, or a nested shape — whether it is required, and whether it may be a
symbol descriptor (VOX-D5); and whether keys the shape does not name are
refused, as they are by default, or passed through, as a shape declared open
allows, for operations that must accept newer peers. An operation may declare
its result's shape too. The serving endpoint checks a payload against its
operation's shape after the Datum check and before the handler runs, and
refuses one that does not match with the code `:invalid-payload` and the path
to the first mismatch; it checks a result before writing its completion. An
operation that declares no shape takes any Datum, as before. Every endpoint
serves the operation `:describe`, which returns, as Datum, its operations'
names, effect classes, required authority, and shapes. Datum gives one syntax
and exact values at every boundary between Lisp images; the shapes are where
each operation's schema is declared and checked.
**Alternatives:** Shapes left to handlers (not taken: the first version of
this Plan, which moved the per-interface schema into plists nothing declares);
a schema language from outside Lisp, such as JSON Schema or Protocol Buffers
(not taken: a shape should itself be Datum, written beside the handler);
types as CLOS classes carried whole (not taken now: that is the Instances
profile, which follows Arrays and makes the class its own codec; shapes serve
plists until then); closed shapes only (not taken: an upgrade would need a
new operation for every added key).

### VOX-D22 — Datum's values and their equality are defined by the format, not by an implementation's types

**Status:** Accepted
**Context:** VOX-0001 promises that "Equal values encode to identical bytes",
so that payloads are comparable, hashable, and replayable, and that canonical
bytes outlive their writers in signed claims ("The encoding"). But "equal" was
not defined: Lisp's `equal` compares vectors by identity and its `equalp`
folds `3` with `3.0`. Which integers are fixnums is implementation-defined, so
a code chosen by the value's Lisp type gave one integer two encodings
(VOX-O29). A Common Lisp character need not be a Unicode
scalar value, and Babel encodes a lone surrogate it then refuses to decode, so
the in-image stage accepted what the codec cannot carry; the in-image copy kept
a NaN's payload that the codec rewrites; and a rational on the wire could be
written in more than one form (VOX-O37).
**Decision:** Datum's values are defined in the format's own terms. An integer
is one kind whatever its size; fixnum and bignum are representations an
implementation chooses, not kinds (VOX-D12). A ratio is an integer numerator
and an integer denominator greater than one, sharing no factor. A float is a
single or double float, as VOX-D13 writes it. A character is a Unicode scalar
value — a code point from 0 to #x10FFFF other than the surrogates #xD800 to
#xDFFF — and a string is a sequence of them, written as UTF-8 in its shortest
form. Symbols are as VOX-D5 has them, a symbol and its descriptor being one
value. Two Datum values are equal when they are of the same kind and, for
integers and ratios, numerically equal; for floats, of the same format and,
after a NaN is made canonical, of the same bits, so that `3` is not `3.0` and
`0.0` is not `-0.0`; for characters, the same code point; for strings, the same
characters; for symbols, the same package name and name; and for lists and
vectors, of the same length with equal elements in order. Equal values encode
to identical bytes, and identical bytes decode to equal values, on every
implementation. The in-image stage enforces the same model (VOX-D3).
**Alternatives:** Lisp's `equal` or `equalp` as the definition (not taken:
neither is the relation the bytes keep); a value model left to the codec's
implementation (not taken: the controller in FPGA logic, the Annals' verifiers,
and the hosted languages must agree with the bytes without running this
library); any character an implementation has (not taken: UTF-8 cannot carry a
surrogate).

### VOX-D23 — The encoding is specified before it is coded, and tested against a corpus derived by hand

**Status:** Accepted
**Context:** A file of encodings produced by an implementation records what it
does, mistakes included; it is not a document against which the
implementation can be found wrong, and a loopback carrier can agree with itself
while disagreeing with a second implementation. The readers that must agree
with Vox's bytes are not all this library: the Vox controller, the Annals'
verifiers, and the hosted languages' bindings. Built through SpecOps's macro
layer, the reference's behaviour at the edges is partly SpecOps's, and a
decoder that reads every NaN as `:nan`, as SpecOps's interface does on
implementations other than SBCL, cannot check the canonical bits. And the codec
waits on release 0.3.0, coordinated so far by the steward's sequencing alone,
with no fallback written (VOX-O35).
**Decision:** Before the codec is coded, a Spec of the Datum encoding, in
Compass's `Spec` genre with the requirement language of RFC 2119, states
Datum's value model (VOX-D22), its type codes (VOX-D12), the
canonical rules for writing and reading (VOX-D13, VOX-D15), and the limits
(VOX-D11). The golden encodings are derived from the Spec, not from the code.
Now, while SpecOps builds recursion, a corpus is derived from the Spec by hand:
encodings, and refusals — overlong, surrogate, and truncated UTF-8;
non-minimal LEB128; non-canonical NaNs; ratios not in lowest terms; an integer
past its limit — and cases of contract between images, such as one payload
read under two registries. A small walker over one node's manifest, written as
the Spec's executable reading, is kept beside the codec as a differential
oracle, never as a codec (VOX-D1). SpecOps's readiness for the codec is stated
as properties tested in Vox's suite: a float's bits visible before it is
converted, a body consumed exactly, limits enforced before costly conversion,
and SPECOPS-O62 and SPECOPS-O67 settled. When recursion lands, the walker and
the recursive manifest are compared on payloads at VOX-D11's limits, and the
codec is declared done only when the comparison is recorded. If release 0.3.0
has not arrived when Seed first needs a carrier between images, or its
recursion fails those properties, the steward decides between waiting and
building the format's first codec on the walker, which the Spec and corpus
make possible either way. Before the format is frozen, a minimal reference is
compared with a restricted deterministic-CBOR binding on the corpus and on real
Seed forms and charts, with any Lisp distinctions the latter needs written as
explicit tags.
**Alternatives:** The golden file as the reference (not taken: it would
record the implementation's mistakes as the format); a production walker now
(not taken: VOX-D1); adopting deterministic CBOR outright (not taken before
the comparison: Datum's symbols, ratios, and characters would need tags of
their own).

## The system

The system's layout is indicative:

Table: The intended files of the system and what each holds.

| File | Holds |
|---|---|
| `vox.asd` | The systems `vox` and `vox/test` |
| `src/package.lisp` | The package `vox` |
| `src/conditions.lisp` | `datum-error` and its subclasses, `vox-remote-error`, `vox-timeout`, the public failure codes |
| `src/datum.lisp` | Profiles and limits, `check-datum`, `copy-datum`, the registry, `symbol-descriptor`, Datum's equality |
| `src/protocol.lisp` | Words, completions, statuses, call contexts, endpoints, carriers, and their generic functions |
| `src/endpoint.lisp` | Operation tables, `define-operation`, effect classes, payload shapes, authorization, `:describe`, failure detail |
| `src/in-image.lisp` | The in-image carrier: queue pairs, workers and their supervisor, nested calls, deadlines, immediate mode, chains |
| `src/examples/effects.lisp` | The worked effects executor (VOX-D16) |
| `src/codec/` | In the codec's step: manifests, encoder, decoder, printed form |
| `test/` | Square's package, helpers, and test files, the carrier conformance suite, and its fault-injecting carrier |

### A sketch of use

The sketch below shows the intended interface, not code that exists:

```lisp
(defvar *prices* (make-endpoint :name :prices))
(defvar *desk*   (make-endpoint :name :desk))

(define-operation (*prices* :quote
                    :effect :safe
                    :payload '(:symbol (string :required t))
                    :result '(:symbol string :bid rational))
    (payload)
  (destructuring-bind (&key symbol) payload
    (list :symbol symbol :bid 101/4)))

(let* ((carrier (make-in-image-carrier :client *desk* :server *prices*))
       (done (vox-submit carrier (make-word :quote '(:symbol "ACME"))
                         :timeout 1)))
  (vox-await done :timeout 1))          ; => (:SYMBOL "ACME" :BID 101/4)
```

Description: Two endpoints are made: `*prices*`, which serves, and `*desk*`,
which submits. `*prices*` defines the operation `:quote` in its table,
declaring it safe, its payload a plist with a required string under `:symbol`
and no other key, and its result a plist of a string and a rational. An
in-image carrier connects `*desk*` to `*prices*`; a word naming `:quote` with a
plist payload is submitted, waiting at most a second for a place in the queue,
its payload checked and copied under the registry of `*prices*` and checked
against the operation's shape before the handler runs. A payload of `(:symbl
"ACME")` would be refused with the code `:invalid-payload`, naming the key,
instead of reaching the handler. The completion is awaited with a timeout of
one second, and its result is copied back under the registry of `*desk*`.

### Testing every carrier alike

The tests of the protocol are written against the carrier's generic
functions, not the in-image carrier, so that each later carrier runs the same
suite: a **carrier conformance suite**. When the codec exists, a loopback
carrier that encodes every word and completion and decodes it again, within
one image, runs the suite too, showing that encoding changes nothing a carrier
delivers before any shared memory or socket exists.

The in-image carrier cannot lose a word, deliver one twice, or outlive its
peer, and a suite that ran only on it would certify the interfaces against the
one case that never fails. The suite therefore has a **fault-injecting
carrier**, wrapping another, that drops, delays, duplicates, and reorders
words and completions, ends a peer, and loses a word before admission and
after its effect but before its completion, so that every status of
VOX-D17 is exercised and each later carrier is held to it
before its interfaces are frozen. The suite also tests, on worker threads and
never in immediate mode: nested calls, calls in a cycle, and call graphs across
several endpoints and carriers (VOX-D19); a worker lost in a
handler (VOX-D9); unawaited and abandoned completions, and chains that do not
fit (VOX-D7); retries by effect class (VOX-D18); and
authorization of operations, objects, buffers, and cancellation apart
(VOX-D20).

## The codec's step

The Spec of the encoding and its corpus come first, written while SpecOps
builds recursion (VOX-D23). When SpecOps 0.3.0 is released,
and has the properties that decision lists, the codec is built on it (VOX-D1):

- Vox's manifests for the frame, the word, the completion, the array header,
  and the Datum value, declared in this repository after SpecOps's probes
  (SPECOPS-0016), with the provisional codes of VOX-D12.
- The encoder, which chooses each node's tag from the value and writes the
  node through its manifest, since the layer chooses only by fields
  (SPECOPS-0010); an integer's code from its sign alone (VOX-D12).
- The decoder, which reads through the recursive manifest, with the layer's
  limits set from the profile's, and converts the plists it reads into values,
  making the checks of VOX-D15, its re-encoding check among them.
- The printed form, written for people and read back through a hardened
  reader with evaluation disabled, after Impulse's codec (ORIGIN-0006), with
  what it reads checked against the Datum profile afterwards, as Impulse
  validates after reading (ORIGIN-D30), and round-trip tests binding it to the
  binary form. Until a consumer needs more, no carrier reads the printed form;
  it is read back for people and tests.
- Golden encodings: a file of values, their canonical bytes, and their printed
  forms, under the format's version, derived from the Spec and its corpus and
  meant to outlive the implementation as the reference for the Vox controller
  (cited, §11).
- The walker kept as the Spec's oracle, and the recorded comparison of it with
  the recursive manifest at VOX-D11's limits.
- The loopback carrier, running the carrier conformance suite.

## Scope and Non-Goals

- **Not in this Plan:** the Arrays profile; the shared-memory and socket
  carriers; the Instances profile and its decoder registry; authentication;
  how a commit recovers (VOX-O44); intermediate completions,
  chains held and resumed, and graphs of dependent words; the Impulse carrier;
  the controller simulator. Each needs a Plan of its own, the Arrays profile
  and the shared-memory carrier first. The shared-memory carrier's Plan
  follows a threat model of that carrier, written first, since the rule that
  a sender may not write a buffer until its completion is enforced on Psyche
  by a principal above both peers and in software by nothing yet
  (VOX-O28); its Plan names the mechanism that enforces it
  and its price, or says what a compromised peer can reach, and fails closed
  or falls back to copying where the guarantee cannot be had.
- **Exchange buffers** appear in this Plan only as buffer references a word
  carries and the in-image carrier passes through unchanged; their regions and
  ownership belong to the shared-memory carrier's Plan.
- **Seed's adoption** — the `grow` adapter and Seed's use of the executor — is
  Seed's work (VOX-D16).
- **Risks.** The codec waits on SpecOps's schedule; the Spec, its corpus, and a
  written fallback bound the wait (VOX-D23). Provisional
  codes, widths, and limits may harden by use before they are reviewed; the
  format stays version 0, and no signed or stored data is written under it,
  until it is frozen. The in-image carrier may come to differ from later ones
  in ways the conformance suite does not catch; the fault-injecting carrier and
  the loopback carrier narrow that before shared memory exists, and a small
  carrier between two processes, copying every payload, should test failure and
  authority before shared memory is taken as proof of the common contract.
  Operations' shapes and effect classes are declared by their authors and can
  be wrong; the suite checks that they are enforced, not that they are true.

## Open Questions

### VOX-O20 — Are complex numbers and arrays that are not simple Datum?

The architecture record's Datum names numbers without listing complex ones,
and Common Lisp strings and vectors may have fill pointers or be displaced.
Should complex numbers be Datum, and should a string or vector that is not
simple cross as the simple copy of its active elements, or be refused?

### VOX-O21 — How are operations named on the wire?

Within one image an operation is a keyword resolved through the serving
endpoint's table. A fixed-width word (VOX-D14) could carry a
numeric code agreed between endpoints, or the operation's name in its
variable part. Which serves both the fixed layout and the hardware's
operations (VOX-O11)?

### VOX-O22 — What may a failure's detail disclose by default?

The default detail gives a condition's class name and printed message
(VOX-D8). A message may reveal what the receiver should not
see (SEED-0026, "Security Considerations"). Should the default be the class
name alone, with messages disclosed only by an endpoint that chooses to?
Printing a message also runs the condition's report function, which may
itself signal an error, or loop, while the failure detail is being built. If
messages are disclosed, should the endpoint print them under a handler that
falls back to the class name, and within a bound on the message's length?

**Resolution:** 2026-12-27 — resolved: VOX-D8 makes stable public failure
codes the default, with class names and messages kept local unless the
endpoint discloses them.

### VOX-O23 — What does a full submission queue do?

`vox-submit` waits when the queue is full (VOX-D9). Should it
instead fail at once, or should the queue grow? The shared-memory carrier's
queues are fixed in size, and the answer should be the same for every carrier.

**Resolution:** 2026-12-27 — resolved: VOX-D7 keeps the timed wait, and adds
reserved completion space and whole-chain admission.

### VOX-O24 — Which errors does an endpoint catch?

An endpoint turns a handler's errors into failures (VOX-D8).
Should it catch every serious condition, so that no handler can end a worker,
or only errors, leaving conditions such as exhausted storage to end the
worker and its carrier?

**Resolution:** 2026-12-27 — resolved: VOX-D9 catches every error; other serious
conditions end the worker, and its word ends as :unknown.

### VOX-O44 — How does a commit recover when a chain of effects fails partway?

A chain is an ordered batch (VOX-D10): when a word fails, the words before it
have taken effect and nothing is undone. Seed's transaction stage undoes only
the act phase, by snapshotting `of-state` and discarding the queue before any
effect runs (SEED-0009, "Transactions"), and the executor's chain begins after
that (VOX-D16). The critique of the model offers alternatives for a commit, not
one recommendation (VOX-O25): keep writes that must agree
within one recoverable resource or transaction, and write a notification as a
durable intent in that same transaction, delivered separately with duplicates
suppressed; pair each effect with a compensating word, run in reverse order
when a later one fails (cited, *Sagas*); or make effects idempotent and retry
them to completion from a durable queue, as CICS retries a failed commit —
with a policy chosen for each chain, to sever, continue, or compensate, and a
coordinator for effects that span endpoints. Which does Seed's executor adopt,
whose code holds it, Vox's or Seed's, and what must Vox's protocol add for it?
A Plan written with Seed would answer.

## Prior Art

Table: Prior systems and what this plan draws from each.

| System | What to draw from |
|---|---|
| IBM's channel subsystem | Words as descriptors carried out by another engine; command chaining; status apart from detail. Not its availability, which came from path management, reconnection, and dedicated processors that a carrier does not have |
| Impulse (ORIGIN-0006) | Failures as data, every request answered; a hardened reader for the printed form; keyword-only symbols as the stricter alternative |
| Erlang/OTP | Messages copied between process heaps even within one node, so that no process shares another's data — except binaries over 64 bytes, which are reference-counted and shared between processes, a precedent for passing bulk data by reference as exchange buffers do |
| CICS syncpoint and re-frame's effects | Effects queued as data during a transaction and carried out at its commit, as Seed's executor does (SEED-0009). Not CICS's recovery — recoverable resources backed out together and a failed commit retried — which a chain does not have (VOX-D10; VOX-O44) |
| NVMe and io_uring | Submission and completion queues as the carrier's shape |
| Cap'n Proto | A default limit of 64 on nesting, and a bound on the total data read |
| lparallel | Its unbounded queues, which the in-image carrier uses, with Vox's own admission as the bound (VOX-D2); its kernel of worker threads fed from a queue, the model of an endpoint's workers, which Vox writes itself |
| Sento | An actor framework, maintained and portable, with futures, mailboxes, and workers that restart: not adopted (VOX-D2), but the faults its versions 3.4.4 to 3.5.0 fixed — replies lost or crossed between concurrent waiters, a sentinel leaked by a spurious wakeup, a worker wedged by a handler that unwound — are cases for the carrier conformance suite |
| ChanL | Channels between threads, bounded or not, whose senders wait when a bounded channel is full, as a full submission queue makes `vox-submit` wait |
| SBCL's `sb-concurrency` | Lock-free queues and mailboxes on one implementation, a measure of what a portable carrier on `bt2` gives up |
| Remote procedure call, and *A Note on Distributed Computing* | What Vox's words are on any carrier but the first: calls to another process, whose partial failure belongs in the interface, and whose retries need request identifiers (VOX-D17) |
| NFSv4.1's sessions | Exactly-once execution through a reply cache kept by slot and sequence, and persisted only where the server promises it: duplicate suppression as a promise an operation makes, not a property of every call |
| gRPC | Deadlines carried with a call and propagated to the calls it makes (VOX-D19); a closed set of status codes, with detail apart (VOX-D8) |
| *Sagas* | Compensating actions run in reverse, one of the alternatives for a commit (VOX-O44) |
| *The Confused Deputy* and capability systems | Authority carried with a request, not held by the program that serves it (VOX-D20) |
| CBOR's deterministic encoding | One integer kind for each sign, written in the shortest form, and the rules a protocol must state for equality (VOX-D12, VOX-D22); the binding the Spec is compared with (VOX-D23) |

## Roadmap

1. **Scaffold** (VOX-D2): the systems, packages, Square's test
   layout, and `test-op`.
2. **Datum in the image** (VOX-D3, VOX-D4, VOX-D5, VOX-D11,
   VOX-D22): profiles and limits, `check-datum`,
   `copy-datum`, the registry and symbol descriptors, Datum's equality, and
   their conditions, with tests of every refusal.
3. **The in-image carrier** (VOX-D6 to VOX-D10, VOX-D17 to
   VOX-D21): words, endpoints and operation tables, effect
   classes, payload shapes and `:describe`, call contexts, authorization, and
   deadlines; completions and their statuses, `vox-submit` and its companions,
   failures as data, chains, nested calls, the supervisor, immediate mode, and
   the carrier conformance suite with its fault-injecting carrier.
4. **The effects executor** (VOX-D16): the worked example and
   its test double, with a chain that fails partway, offered to Seed for
   adoption. Before Seed relies on Vox, steps 1 to 4 are done and the suite
   passes with faults injected: what a chain is, what an unknown outcome is,
   what bounds work, and who can make progress when a worker, caller, or peer
   goes away are settled and tested.
5. **The Spec of the encoding and its corpus** (VOX-D22,
   VOX-D23, VOX-D12): written in Vox alongside step 6, with
   the walker kept as its oracle.
6. **SpecOps's recursion**, in SpecOps: its remaining demonstrations, then
   release 0.3.0, with SPECOPS-O62 and SPECOPS-O67 settled (VOX-D15) and the
   properties of VOX-D23 tested, or the fallback that decision
   names.
7. **The codec** (VOX-D1, VOX-D12 to VOX-D15, VOX-D23):
   manifests, encoder, decoder, printed form, golden encodings, and the
   loopback carrier. Before durable bytes are written, the value model is
   settled and verified independently: golden encodings from the Spec, checked
   by more than one implementation and under differing registries, and the
   comparison with deterministic CBOR recorded.
8. **The next Plans:** a Plan for commit, with Seed (VOX-O44);
   the Arrays profile, which surveys Apache Arrow (cited) and adopts its
   alignment and buffer layout unless a measured reason argues otherwise; and
   the shared-memory carrier, after its threat model and a small carrier
   between two processes that copies every payload. Before an untrusted carrier
   ships, authority and buffer ownership are enforceable.
