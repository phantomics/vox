---
id:            VOX-DRAFT-foundation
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
  session:     Vox Survey revision and the plan for Vox's first implementation work
relates-to:
  - VOX-DRAFT-vox
  - SEED-0009
  - SEED-0026
  - SPECOPS-0010
  - SPECOPS-0012
  - SPECOPS-0013
  - SPECOPS-0016
  - ORIGIN-0006
decisions:
  - VOX-DRAFT-foundation-D1
  - VOX-DRAFT-foundation-D2
  - VOX-DRAFT-foundation-D3
  - VOX-DRAFT-foundation-D4
  - VOX-DRAFT-foundation-D5
  - VOX-DRAFT-foundation-D6
  - VOX-DRAFT-foundation-D7
  - VOX-DRAFT-foundation-D8
  - VOX-DRAFT-foundation-D9
  - VOX-DRAFT-foundation-D10
  - VOX-DRAFT-foundation-D11
  - VOX-DRAFT-foundation-D12
  - VOX-DRAFT-foundation-D13
  - VOX-DRAFT-foundation-D14
  - VOX-DRAFT-foundation-D15
  - VOX-DRAFT-foundation-D16
open-questions:
  - VOX-DRAFT-foundation-O1
  - VOX-DRAFT-foundation-O2
  - VOX-DRAFT-foundation-O3
  - VOX-DRAFT-foundation-O4
  - VOX-DRAFT-foundation-O5
cites:
  - title:    The Psyche Architecture — A Hardware Design Record for a Tagged Lisp Computing System
    locator:  ~/src/chat/PsycheArchitecture.md, §3.2, §3.8, §5, §11; O24, O25
    external: true
  - title:    Erlang/OTP efficiency guide
    locator:  erlang.org documentation, Efficiency Guide — processes (message passing copies terms between heaps) and binaries (reference-counted binaries over 64 bytes, shared between processes)
    external: true
  - title:    lparallel
    locator:  lparallel documentation — lparallel.queue and the kernel's worker threads
    external: true
  - title:    ChanL
    locator:  ChanL documentation — channels, bounded and unbounded, between threads
    external: true
  - title:    SBCL sb-concurrency
    locator:  SBCL manual, sb-concurrency — queues, mailboxes, and gates
    external: true
---

# Vox Foundation: Development Plan

This Plan builds Vox's first stage and its canonical codec. The first stage is
the one the Vox Survey ([VOX-DRAFT-vox](Survey.Vox.md)) and Seed's branch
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
change without a new version (VOX-DRAFT-vox, "The encoding"). Its decoding of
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
  that later carriers implement it unchanged, and one suite of tests checks
  every carrier against it.
- Vox's Datum codec is built once, on SpecOps's recursive manifests, canonical
  on writing and on reading, with golden encodings that outlive it.
- Vox's fixed structures are declared as SpecOps manifests in this
  repository, testing the manifest layer on a format of the program's own.

## Settled Decisions

### VOX-DRAFT-foundation-D1 — The in-image stage comes first; the codec is built on SpecOps's recursive manifests, with no walker

**Status:** Proposed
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
writes no walker of its own. This answers VOX-DRAFT-vox-O5, and SPECOPS-O65
from Vox's side.
**Alternatives:** A walker first, moved to recursive manifests later (not
taken: it would be written twice); a joint design of recursion now (not taken:
the steward chose to finish SpecOps's demonstrations first).

### VOX-DRAFT-foundation-D2 — Systems, tests, and dependencies

**Status:** Proposed
**Context:** Vox is a Common Lisp system meant as a reference for hardware,
and should load where SpecOps does. Its carriers need threads, locks, and
condition variables. SpecOps and Origin test with FiveAM and cl-hamcrest under
the Square layout.
**Decision:** The system `vox` holds the library and `vox/test` its tests,
which follow Square: their own package, helpers, and test files, a root suite
with runners, and `test-op` on `vox`. Threads, locks, and condition variables
come from bordeaux-threads, through its `bt2` interface. The codec's step adds
the SpecOps core, at release 0.3.0 or later, and Babel for UTF-8, as SpecOps's
WebAssembly module uses it (SPECOPS-D161). Nothing else is added without a
decision naming it.
**Alternatives:** SBCL's `sb-thread` directly, as Origin uses (not taken: it
would tie Vox to one implementation); SpecOps as a dependency from the start
(not taken: the first steps do not use it).

### VOX-DRAFT-foundation-D3 — Datum is checked against a profile, as a tree, within limits

**Status:** Proposed
**Context:** Seed asks that payloads be checked against Datum even when
nothing is encoded, catching closures, cycles, and unbounded depth
(SEED-0026, "Between Images: Vox"). The Survey's Datum is numbers, characters,
strings, keywords and symbols of registered packages, `T` and `NIL`, proper
lists, and general vectors, as trees, bounded in depth, length, and total size
(VOX-DRAFT-vox, "Payload profiles").
**Decision:** A profile is an object holding its limits. Checking a value
against the Datum profile accepts integers, ratios, single and double floats,
characters, strings, keywords, `T`, `NIL`, symbols of registered packages,
symbol descriptors (VOX-DRAFT-foundation-D5), proper lists, and general
vectors, and refuses everything else: functions, streams, structures and
instances, hash tables, improper lists, and specialized arrays other than
strings. Identity is checked only for conses, strings, and vectors; symbols,
characters, and numbers may occur any number of times. A cons reached twice
is refused, as structure shared like a graph's, and a cycle is refused
whatever it passes through. A string or vector reached twice, as a compiler
may make of two equal literal strings, is copied apart: each occurrence is
copied on its own, and counts against the limits each time
(VOX-DRAFT-foundation-D4). A value that passes is copied as a tree. A refusal
signals a `datum-error`, whose subclasses name its cause — a value outside the
profile, structure shared or circular, or a limit exceeded, with the limit's
kind — and the path to the offending element. Complex numbers and arrays that
are not simple are settled by VOX-DRAFT-foundation-O1.
**Alternatives:** A predicate without conditions (not taken: a refusal should
say what and where); accepting shared conses and copying them as a tree (not
taken: the receiver would see a different shape from the sender's, which the
Survey excludes until a later profile, VOX-DRAFT-vox-O6); refusing repeated
strings and vectors as repeated conses are (not taken: two equal literals may
be one object without the programmer's meaning it); passing a repeated string
or vector by reference to its first occurrence (deferred to
VOX-DRAFT-vox-O6: equal payloads would encode differently by the identity of
their parts, breaking canonical form; nested references could stand for a far
larger tree than they occupy; and every carrier would have to keep the
sharing. The space a repeated array would save belongs to exchange buffers,
which name one region from several words at no cost, and to content-addressed
array blocks, for the Arrays profile's Plan, after the content hash the
architecture record proposes for frozen arrays, cited, §3.2).

### VOX-DRAFT-foundation-D4 — Payloads are copied at submission, in the same pass that checks them

**Status:** Proposed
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
simple vectors.
**Alternatives:** Payloads declared immutable (not taken: unenforceable);
copying only on request (not taken: the in-image semantics would differ from
every other carrier's).

### VOX-DRAFT-foundation-D5 — Symbols resolve through the receiver's registry; others become descriptors; nothing is interned

**Status:** Proposed
**Context:** The Survey resolves keywords and symbols of registered packages,
and carries any other symbol as a descriptor of package and name, never
interned (VOX-DRAFT-vox-O3). Seed's forms need some symbols of other packages,
such as the Classic class a lens describes (SEED-O112). A carrier within one
image must give the result a carrier between images would.
**Decision:** Keywords, `T`, and `NIL` always resolve. Each endpoint keeps a
registry of the packages whose symbols it resolves. An external symbol of a
registered package crosses as itself; an internal symbol of a registered
package, or a symbol of any other package, crosses as a `symbol-descriptor`
holding its package's name and its own, which is itself Datum and is never
interned or resolved automatically. The receiving endpoint's registry decides,
so the in-image carrier applies it while it copies. An uninterned symbol is
refused. On the wire, a symbol other than a keyword is written as its
package's name and its own, and the receiver resolves it, with `find-symbol`,
only if the package is registered and the symbol is external in it, or makes a
descriptor; packages are named by their names, never their nicknames. This
answers VOX-DRAFT-vox-O3 provisionally.
**Alternatives:** Keywords only, as Impulse sends (not taken: names of classes
would lose their packages, SEED-O112); one registry for the image (not taken:
endpoints in one image may serve different peers); every symbol of a
registered package resolved, internal ones included (not taken: registering a
package would expose symbols its authors never exported, the registry "drawn
too wide" that SEED-O112 warns of).

### VOX-DRAFT-foundation-D6 — Words, endpoints, carriers, and completions are CLOS protocol classes; operations resolve through the endpoint's table

**Status:** Proposed
**Context:** The Survey's carriers, endpoints, and completion handling are
extensible families (VOX-DRAFT-vox, "Why the substrate fits"), and a name from
outside the image should select code only through a table the receiver keeps
(SEED-0026, "Security Considerations").
**Decision:** A word carries an identifier, an operation named by a keyword, a
Datum payload, a list of buffer references, and flags, the chain flag first
among them. An endpoint keeps an operation table from keywords to handlers,
filled by `define-operation`; a word whose operation is not in the serving
endpoint's table completes with a failure and runs nothing. A carrier connects
a submitting endpoint to a serving one through a queue pair. A completion
records the word it completes, a status, a result payload, and error detail.
The protocol's generic functions are what every carrier implements; the
in-image carrier is the first implementation.
**Alternatives:** Words as plists, as Seed's queued effects are today (not
taken: a word's fixed fields, and the checks made of them, need a defined
shape, which a plist does not give; a word still prints as a plist for
people, and Seed's effects convert to words where they are submitted);
operations resolved by `find-symbol` and `symbol-function` (not taken: a name
from outside would select arbitrary code).

### VOX-DRAFT-foundation-D7 — The submitting interface is `vox-submit`, `vox-await`, `vox-resolved-p`, and `vox-cancel`

**Status:** Proposed
**Context:** Submitting work and receiving its outcome are separate events on
every carrier: a word crosses a queue, an endpoint serves it in its own time,
and its peer may be slow, busy, or gone. Seed's first uses need a result to
continue — `grow` returns a branch's output — but its effects executor submits
a chain and need only learn whether it succeeded, and a caller that holds
several words in flight must be able to test one without blocking, give up
on one it no longer needs, and bound how long it waits, both for a place in a
full queue and for an answer. The architecture record designs completions as
futures, naming `vox-submit`, `vox-await`, `vox-resolved-p`, and `vox-cancel`
(cited, §5, O24), and a software completion object is the design the
candidate `FUTURE` type would implement.
**Decision:** `vox-submit` takes a word, or a chain of words, and an optional
timeout, and returns its completions as soon as the words are queued; if no
place opens in the submission queue within the timeout, it signals
`vox-timeout` and queues nothing. `vox-await` waits for a completion, with an
optional timeout, and returns its result or signals its failure.
`vox-resolved-p` tests a completion without waiting. `vox-cancel` withdraws a
word that has not started, which then completes with the status `:cancelled`;
a word already running finishes, and `vox-cancel` returns false. A timeout in
`vox-await` signals `vox-timeout`, with the restarts `wait-again` and `abort`,
and leaves the word pending.
**Alternatives:** Callbacks in place of awaiting (not taken: a callback runs on
a thread the caller does not control, and failures would reach it outside the
caller's handlers; callbacks can be built on completions where wanted); a
single blocking `vox-call` that submits and awaits at once (not taken as the
only form: it would serialize every caller's words, and chains, polling, and
cancellation need the completion; it is a convenience over `vox-submit` and
`vox-await`, which may be added).

### VOX-DRAFT-foundation-D8 — Failures cross as data; the caller's side signals them, with its own restarts

**Status:** Proposed
**Context:** The Survey leaves open whether a failure's restarts are the
caller's or the failing endpoint's (VOX-DRAFT-vox-O16, SEED-O108). A
condition object is local to its image and belongs to the Never profile. A
failure that crosses as data needs nothing held open, and any peer can take
part, as Impulse's answers do (ORIGIN-D24).
**Decision:** An error signalled by a handler is caught at the serving
endpoint and becomes a completion with the status `:failed` and error detail
that is Datum: the condition's class name as a symbol or descriptor, a
message, the operation, and the word's identifier. What the detail discloses
is decided by a generic function on the serving endpoint, whose default gives
the class name and the condition's printed message. `vox-await` on a failed
completion signals `vox-remote-error`, carrying the detail, with the restarts
`retry-submission`, `use-value`, and `abort` — the record's restarts (cited,
§5), with the standard `use-value` in place of `use-partial-result`, since a
failed word in this Plan returns no partial result. Retrying is the caller's
choice, and whether it is safe depends on the operation's effect class: a word
that only reads may be retried freely, but one whose effect accumulates may
have taken effect before it failed, and retrying it may repeat the effect.
Until words or operations declare their effect class (VOX-DRAFT-vox-O17),
`retry-submission` resubmits the word as it was, and the caller answers for
the consequence. This answers VOX-DRAFT-vox-O16 for the first carrier;
restarts held open by the failing endpoint may be added later.
**Alternatives:** Restarts held open by the failing endpoint, as Swank's
debugger holds them (not taken now: it holds resources for the wait and needs
a peer that understands restarts); both from the start (not taken: one is
enough for Seed's first use).

### VOX-DRAFT-foundation-D9 — The in-image carrier is a bounded queue pair served by the endpoint's workers

**Status:** Proposed
**Context:** The in-image carrier is the first stage of the record's staged
path, queue-mediated threads within one process (cited, §11), and the model
of the shared-memory carrier's queue pairs that follows it.
**Decision:** The in-image carrier holds a submission queue and a completion
queue between two endpoints. The serving endpoint runs a bounded set of worker
threads, one by default, which take words in order, run their handlers, and
write their completions; completions are delivered in the order words finish.
Tests may instead run a carrier in an immediate mode, in which a handler runs
on the submitting thread before `vox-submit` returns. A full submission queue
makes `vox-submit` wait, within the timeout it is given
(VOX-DRAFT-foundation-D7, VOX-DRAFT-foundation-O4).
**Alternatives:** A thread for every word (not taken: unbounded); immediate
mode only (not taken: it would hide the ordering and concurrency every later
carrier has).

### VOX-DRAFT-foundation-D10 — Chains are linear; a word that fails skips the words chained after it

**Status:** Proposed
**Context:** Command chaining runs the next CCW when one ends, and Seed's
effects are a chain carried out at commit (VOX-DRAFT-vox, "Vox words and
channel programs"). The Survey leaves open what chaining means
(VOX-DRAFT-vox-O19).
**Decision:** A chain is a list of words, each but the last carrying the chain
flag, submitted together and carried out in order on one worker, with no
return to the submitter between them. If a word fails or is cancelled, every
word chained after it completes with the status `:skipped`, naming the word
that ended the chain. Intermediate completions, chains held and resumed, and
graphs of dependent words (cited, O25) are later work. This answers
VOX-DRAFT-vox-O19 in part.
**Alternatives:** Continuing past a failed word (not taken: a chain's later
steps usually depend on its earlier ones, as Seed's effects do); chains left
to the caller (not taken: chaining is the channel model's saving of round
trips).

### VOX-DRAFT-foundation-D11 — The Datum profile's limits have defaults, and an endpoint may tighten them

**Status:** Proposed
**Context:** Everything Vox reads is bounded (VOX-DRAFT-vox, "Security
Considerations"), and SpecOps's recursive manifests bound depth at 64 by
default (SPECOPS-D142), after Cap'n Proto.
**Decision:** The Datum profile's defaults are a depth of 64; 65,536 elements
in a list or vector; 1,048,576 characters in a string; and 1,048,576 values in
all. An endpoint may set lower limits for what it receives; a higher limit is
a profile of its own, named as such. The defaults are provisional, to be
revised by measurement before the codec's format is frozen.
**Alternatives:** No defaults (not taken: an unbounded check is the failure a
limit prevents); the codec's limits only (not taken: the in-image stage must
refuse what the codec would refuse).

### VOX-DRAFT-foundation-D12 — Vox assigns provisional type codes now, on the layout of Psyche's tags

**Status:** Proposed
**Context:** The architecture record structures its 8-bit tag by the upper
nibble — heap-reference types, immediates and system types, instance headers —
but assigns no values, and reserves system-type subtypes for Vox word
descriptors and exchange-buffer tokens (cited, §3.2; VOX-DRAFT-vox-O1).
**Decision:** Vox assigns one-byte type codes for the value kinds of its
Survey's table, laid out on the record's nibbles: kinds the record treats as
immediates or system types under upper nibbles 8 to B, heap-reference kinds
under 0 to 7, and no codes under C to F, which hold instance headers. The
assignment is one table in Vox's source, later described in a Reference. It is
provisional, as format version 0, until the format is frozen, and is offered
to the architecture record for adoption. This answers VOX-DRAFT-vox-O1
provisionally.
**Alternatives:** Waiting for a joint assignment with the architecture record
(not taken: the codec needs codes, and a provisional table is the proposal);
codes unrelated to the record's layout (not taken: the software format is the
hardware's in draft).

### VOX-DRAFT-foundation-D13 — Floats are bit-exact; negative zero is kept; NaNs have one canonical form

**Status:** Proposed
**Context:** The Survey writes floats as their IEEE bits and leaves NaNs and
negative zero open (VOX-DRAFT-vox-O2). RISC-V canonicalizes NaNs and ARM
propagates their payloads (cited, §3.8); SpecOps keeps a NaN's payload on SBCL
only (SPECOPS-0016).
**Decision:** Single and double floats are written as their bits; a single
float is never widened. Negative zero and the infinities are kept. A NaN is
written as one quiet NaN of its width, whatever its payload, and a decoder
refuses any other NaN. A float of another format is refused unless the
implementation represents it as a single or double float. On an
implementation that cannot represent NaNs or infinities, a decoder that reads
one refuses it with the decoder's own condition, naming the value's bits,
rather than failing in the conversion from bits to a float. This answers
VOX-DRAFT-vox-O2 provisionally.
**Alternatives:** NaN payloads kept (not taken: implementations disagree, and
two NaNs of different bits would make one value two encodings); negative zero
folded to zero (not taken: Common Lisp distinguishes them).

### VOX-DRAFT-foundation-D14 — A word has one fixed-width layout on every carrier; frames differ by carrier

**Status:** Proposed
**Context:** A CCW is a fixed record. A word in a queue in shared memory is
read in place and may be patched, which needs fixed widths; a frame on a
stream suits LEB128 (VOX-DRAFT-vox-O13, SPECOPS-O63).
**Decision:** A word's and a completion's fixed parts are of fixed width,
read in place, the same on every carrier, with their variable parts — the
payload and any buffer references beyond the fixed part — following as bodies
whose lengths the fixed part gives. Frames carry words on streams, with LEB128
lengths, and a queue in shared memory holds words without frames. Datum
payloads use LEB128 throughout. The word's fields are settled with the codec
(VOX-DRAFT-foundation-O2, VOX-DRAFT-vox-O11). This answers VOX-DRAFT-vox-O13
provisionally.
**Alternatives:** LEB128 everywhere (not taken: a word could not be read or
patched in place); a different word layout for each carrier (not taken: a
word would change form as it crossed carriers).

### VOX-DRAFT-foundation-D15 — Canonical checks: Vox asks the layer for minimal LEB128 and truncation, and checks values itself

**Status:** Proposed
**Context:** A canonical decoder of untrusted input must refuse non-minimal
LEB128, bound integers' values, refuse fields cut short, refuse non-canonical
NaNs and unknown tags, intern nothing, and never continue past a failed check
(VOX-DRAFT-vox, "Vox and SpecOps"; VOX-DRAFT-vox-O14). A recursive read gives
values, not their encodings, so a non-minimal LEB128 cannot be seen after it.
**Decision:** Vox asks SpecOps to settle SPECOPS-O62, an option by which an
LEB128 field refuses a form longer than its value needs, and SPECOPS-O67, one
condition for every field cut short, with or before release 0.3.0. Vox's
conversion from the plists a read gives checks integers' values against its
limits, NaNs, symbols, and tags itself. Vox's decoder never uses `(:check nil)`
or the layer's `continue` and `use-value` restarts, and is never compiled at
`(safety 0)`. Until SPECOPS-O62 is settled, the codec is not used on
untrusted input. This answers VOX-DRAFT-vox-O14 provisionally.
**Alternatives:** Every check in Vox (not taken: minimal LEB128 can be checked
only as it is read, and every canonical format needs it); every check in the
layer (not taken: the profile's limits and its symbol rules are Vox's).

### VOX-DRAFT-foundation-D16 — Vox supplies the protocol and a worked effects executor; Seed adopts them and may take the executor over

**Status:** Proposed
**Context:** Seed's effects are Lisp data shaped like Vox words, run by an
executor at commit, and Seed asks whether the executor should already
implement the Vox carrier protocol (SEED-O19). Seed's own `grow` adapter is
Seed's code.
**Decision:** Vox's Plan delivers the protocol, the in-image carrier, and a
worked example of an effects executor: effects queued as words during an act
phase, submitted as a chain at commit, and discarded if the act fails, with a
test double of a branch. Seed's own Plan adopts them and writes the `grow`
adapter. Seed may later take the executor and adapter over; Vox's example then
remains as a historical artifact that Vox's own tests use.
**Alternatives:** The Seed adapter and executor in Vox's Plan, as its
acceptance test (not taken: the adapter is Seed's code); everything left to
Seed (not taken: the executor is the first test of chains).

## The system

The system's layout is indicative:

Table: The intended files of the system and what each holds.

| File | Holds |
|---|---|
| `vox.asd` | The systems `vox` and `vox/test` |
| `src/package.lisp` | The package `vox` |
| `src/conditions.lisp` | `datum-error` and its subclasses, `vox-remote-error`, `vox-timeout` |
| `src/datum.lisp` | Profiles and limits, `check-datum`, `copy-datum`, the registry, `symbol-descriptor` |
| `src/protocol.lisp` | Words, completions, endpoints, carriers, and their generic functions |
| `src/endpoint.lisp` | Operation tables, `define-operation`, failure detail |
| `src/in-image.lisp` | The in-image carrier: queue pairs, workers, immediate mode, chains |
| `src/examples/effects.lisp` | The worked effects executor (VOX-DRAFT-foundation-D16) |
| `src/codec/` | In the codec's step: manifests, encoder, decoder, printed form |
| `test/` | Square's package, helpers, and test files, and the carrier conformance suite |

### A sketch of use

The sketch below shows the intended interface, not code that exists:

```lisp
(defvar *prices* (make-endpoint :name :prices))
(defvar *desk*   (make-endpoint :name :desk))

(define-operation (*prices* :quote) (payload)
  (destructuring-bind (&key symbol) payload
    (list :symbol symbol :bid 101/4)))

(let* ((carrier (make-in-image-carrier :client *desk* :server *prices*))
       (done (vox-submit carrier (make-word :quote '(:symbol "ACME"))
                         :timeout 1)))
  (vox-await done :timeout 1))          ; => (:SYMBOL "ACME" :BID 101/4)
```

Description: Two endpoints are made: `*prices*`, which serves, and `*desk*`,
which submits. `*prices*` defines the operation `:quote` in its table. An
in-image carrier connects `*desk*` to `*prices*`; a word naming `:quote` with a
plist payload is submitted, waiting at most a second for a place in the
queue, its payload checked and copied under the registry of `*prices*`. The
completion is awaited with a timeout of one second, and its result is copied
back under the registry of `*desk*`.

### Testing every carrier alike

The tests of the protocol are written against the carrier's generic
functions, not the in-image carrier, so that each later carrier runs the same
suite: a **carrier conformance suite**. When the codec exists, a loopback
carrier that encodes every word and completion and decodes it again, within
one image, runs the suite too, showing that encoding changes nothing a carrier
delivers before any shared memory or socket exists.

## The codec's step

When SpecOps 0.3.0 is released, the codec is built on it
(VOX-DRAFT-foundation-D1):

- Vox's manifests for the frame, the word, the completion, the array header,
  and the Datum value, declared in this repository after SpecOps's probes
  (SPECOPS-0016), with the provisional codes of VOX-DRAFT-foundation-D12.
- The encoder, which chooses each node's tag from the value and writes the
  node through its manifest, since the layer chooses only by fields
  (SPECOPS-0010).
- The decoder, which reads through the recursive manifest, with the layer's
  limits set from the profile's, and converts the plists it reads into values,
  making the checks of VOX-DRAFT-foundation-D15.
- The printed form, written for people and read back through a hardened
  reader with evaluation disabled, after Impulse's codec (ORIGIN-0006), with
  round-trip tests binding it to the binary form.
- Golden encodings: a file of values, their canonical bytes, and their printed
  forms, under the format's version, meant to outlive the implementation as
  the reference for the Vox controller (cited, §11).
- The loopback carrier, running the carrier conformance suite.

## Scope and Non-Goals

- **Not in this Plan:** the Arrays profile; the shared-memory and socket
  carriers; the Instances profile and its decoder registry; authentication;
  intermediate completions, chains held and resumed, and graphs of dependent
  words; the Impulse carrier; the controller simulator. Each needs a Plan of
  its own, the Arrays profile and the shared-memory carrier first.
- **Exchange buffers** appear in this Plan only as buffer references a word
  carries and the in-image carrier passes through unchanged; their regions and
  ownership belong to the shared-memory carrier's Plan.
- **Seed's adoption** — the `grow` adapter and Seed's use of the executor — is
  Seed's work (VOX-DRAFT-foundation-D16).
- **Risks.** The codec waits on SpecOps's schedule. Provisional codes and limits
  may harden by use before they are reviewed; the format stays version 0, and
  no signed or stored data is written under it, until it is frozen. The
  in-image carrier may come to differ from later ones in ways the conformance
  suite does not catch; the loopback carrier narrows that before shared memory
  exists.

## Open Questions

### VOX-DRAFT-foundation-O1 — Are complex numbers and arrays that are not simple Datum?

The architecture record's Datum names numbers without listing complex ones,
and Common Lisp strings and vectors may have fill pointers or be displaced.
Should complex numbers be Datum, and should a string or vector that is not
simple cross as the simple copy of its active elements, or be refused?

### VOX-DRAFT-foundation-O2 — How are operations named on the wire?

Within one image an operation is a keyword resolved through the serving
endpoint's table. A fixed-width word (VOX-DRAFT-foundation-D14) could carry a
numeric code agreed between endpoints, or the operation's name in its
variable part. Which serves both the fixed layout and the hardware's
operations (VOX-DRAFT-vox-O11)?

### VOX-DRAFT-foundation-O3 — What may a failure's detail disclose by default?

The default detail gives a condition's class name and printed message
(VOX-DRAFT-foundation-D8). A message may reveal what the receiver should not
see (SEED-0026, "Security Considerations"). Should the default be the class
name alone, with messages disclosed only by an endpoint that chooses to?
Printing a message also runs the condition's report function, which may
itself signal an error, or loop, while the failure detail is being built. If
messages are disclosed, should the endpoint print them under a handler that
falls back to the class name, and within a bound on the message's length?

### VOX-DRAFT-foundation-O4 — What does a full submission queue do?

`vox-submit` waits when the queue is full (VOX-DRAFT-foundation-D9). Should it
instead fail at once, or should the queue grow? The shared-memory carrier's
queues are fixed in size, and the answer should be the same for every carrier.

### VOX-DRAFT-foundation-O5 — Which errors does an endpoint catch?

An endpoint turns a handler's errors into failures (VOX-DRAFT-foundation-D8).
Should it catch every serious condition, so that no handler can end a worker,
or only errors, leaving conditions such as exhausted storage to end the
worker and its carrier?

## Prior Art

Table: Prior systems and what this plan draws from each.

| System | What to draw from |
|---|---|
| IBM's channel subsystem | Words as descriptors carried out by another engine; command chaining; status apart from detail |
| Impulse (ORIGIN-0006) | Failures as data, every request answered; a hardened reader for the printed form; keyword-only symbols as the stricter alternative |
| Erlang/OTP | Messages copied between process heaps even within one node, so that no process shares another's data — except binaries over 64 bytes, which are reference-counted and shared between processes, a precedent for passing bulk data by reference as exchange buffers do |
| CICS syncpoint and re-frame's effects | Effects queued as data during a transaction and carried out at its commit, as Seed's executor does (SEED-0009) |
| NVMe and io_uring | Submission and completion queues as the carrier's shape |
| Cap'n Proto | A default limit of 64 on nesting, and a bound on the total data read |
| lparallel | Its queues, and a kernel of worker threads fed from a queue, as the in-image carrier's workers are |
| ChanL | Channels between threads, bounded or not, whose senders wait when a bounded channel is full, as a full submission queue makes `vox-submit` wait |
| SBCL's `sb-concurrency` | Lock-free queues and mailboxes on one implementation, a measure of what a portable carrier on `bt2` gives up |

## Roadmap

1. **Scaffold** (VOX-DRAFT-foundation-D2): the systems, packages, Square's test
   layout, and `test-op`.
2. **Datum in the image** (VOX-DRAFT-foundation-D3, VOX-DRAFT-foundation-D4,
   VOX-DRAFT-foundation-D5, VOX-DRAFT-foundation-D11): profiles and limits,
   `check-datum`, `copy-datum`, the registry and symbol descriptors, and their
   conditions, with tests of every refusal.
3. **The in-image carrier** (VOX-DRAFT-foundation-D6 to
   VOX-DRAFT-foundation-D10): words, endpoints and operation tables,
   completions, `vox-submit` and its companions, failures as data, chains,
   immediate mode, and the carrier conformance suite.
4. **The effects executor** (VOX-DRAFT-foundation-D16): the worked example and
   its test double, offered to Seed for adoption.
5. **SpecOps's recursion**, in SpecOps: its remaining demonstrations, then
   release 0.3.0, with SPECOPS-O62 and SPECOPS-O67 settled
   (VOX-DRAFT-foundation-D15).
6. **The codec** (VOX-DRAFT-foundation-D1, VOX-DRAFT-foundation-D12 to
   VOX-DRAFT-foundation-D15): manifests, encoder, decoder, printed form, golden
   encodings, and the loopback carrier.
7. **The next Plans:** the Arrays profile and the shared-memory carrier.
