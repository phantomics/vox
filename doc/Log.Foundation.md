---
id:            VOX-DRAFT-foundation-log
title:         Vox Foundation Development Log
genre:         Log
scope:         project
project:       Vox
language:      en
status:        Draft
provenance:
  assistant:   claude-opus-5-5
  session:     Implementation of the Vox Foundation Plan (VOX-0002), recorded step by step as its roadmap is carried out
relates-to:
  - VOX-0002
  - VOX-0001
decisions:
  - VOX-DRAFT-foundation-log-D1
  - VOX-DRAFT-foundation-log-D2
  - VOX-DRAFT-foundation-log-D3
  - VOX-DRAFT-foundation-log-D4
  - VOX-DRAFT-foundation-log-D5
  - VOX-DRAFT-foundation-log-D6
  - VOX-DRAFT-foundation-log-D7
  - VOX-DRAFT-foundation-log-D8
  - VOX-DRAFT-foundation-log-D9
  - VOX-DRAFT-foundation-log-D10
  - VOX-DRAFT-foundation-log-D11
  - VOX-DRAFT-foundation-log-D12
  - VOX-DRAFT-foundation-log-D13
  - VOX-DRAFT-foundation-log-D14
  - VOX-DRAFT-foundation-log-D15
  - VOX-DRAFT-foundation-log-D16
  - VOX-DRAFT-foundation-log-D17
  - VOX-DRAFT-foundation-log-D18
  - VOX-DRAFT-foundation-log-D19
---

# Vox Foundation: Development Log

This document chronicles the implementation of the Vox Foundation Plan
([VOX-0002](Plan.Foundation.md)), one roadmap step at a time, with what each
step built, the choices it made that the Plan left open, and how it was
verified. The first installment records step 1, the scaffold of the systems
and their tests; later steps are appended as dated updates, and the decisions
they make are recorded under Design Decisions.

## Problem

VOX-0002 settles what Vox's first stage is to be, but no code existed. Its
roadmap begins with a scaffold (VOX-D2): the system `vox` and its test system
`vox/test`, following the Square layout, with `test-op` on `vox`, and the
dependencies the amended VOX-D2 names — bordeaux-threads through its `bt2`
interface, and lparallel's queues. Every later step adds its files to this
scaffold, and its tests to this suite, so the scaffold should load from a clean
image, run its tests through `test-op`, and already check the behaviour of the
dependencies that the carrier will rely on.

## Design Decisions

Step 1 made no decision beyond those of VOX-0002. It follows VOX-D2 as
amended: the test system is the secondary system `vox/test`, the test package
is `vox-tests`, after Square's naming, and `vox` depends on bordeaux-threads
and lparallel from the start, so that the dependencies are loaded and their
behaviour tested before the carrier is written on them. The decisions
VOX-DRAFT-foundation-log-D1 to VOX-DRAFT-foundation-log-D5 below were made in
step 2, Datum in the image; VOX-DRAFT-foundation-log-D6 to
VOX-DRAFT-foundation-log-D9 in the first part of step 3, the protocol and
endpoints; VOX-DRAFT-foundation-log-D10 to VOX-DRAFT-foundation-log-D14 in its
second part, the in-image carrier; VOX-DRAFT-foundation-log-D15 and
VOX-DRAFT-foundation-log-D16 in its third, the carrier conformance suite; and
VOX-DRAFT-foundation-log-D17 and VOX-DRAFT-foundation-log-D18 in its fourth,
the fault-injecting carrier; and VOX-DRAFT-foundation-log-D19 in step 4, the
effects executor; each where VOX-0002 left a choice open or a reading to
settle.

### VOX-DRAFT-foundation-log-D1 — Until VOX-O20 is answered, complex numbers are refused and arrays that are not simple cross as simple copies

**Status:** Proposed
**Context:** VOX-D3 leaves complex numbers, and strings and vectors that are
not simple, to VOX-O20, whose question is open. VOX-D4 already copies strings
as simple strings and general vectors as simple vectors, and a string grown
with `vector-push-extend` has a fill pointer and is adjustable. The steward
agreed this interim answer before step 2 began.
**Decision:** A complex number is refused as outside the profile. A string, or
a general vector, that has a fill pointer, is adjustable, or is displaced, is
Datum: its active elements, up to its fill pointer, are checked, and
`copy-datum` copies them into a simple string of characters or a simple
vector. The answer is provisional until VOX-O20 is resolved, and the Spec of
the encoding (VOX-D23) states whichever answer is then taken.
**Alternatives:** Complex numbers as Datum (not taken now: the architecture
record's Datum names numbers without listing complex ones, and a kind added
now would enter the value model, VOX-D22, and the code table, VOX-D12, before
VOX-O20 decides it); refusing arrays that are not simple (not taken: the copy
is simple either way, and refusing would make a sender copy first what Vox
copies anyway); copying an array's storage past its fill pointer (not taken:
the inactive elements are not part of the value).

### VOX-DRAFT-foundation-log-D2 — Until the encoding is specified, depth, values, and octets are counted by a stand-in model

**Status:** Proposed
**Context:** VOX-D11 limits a value's depth, its "values in all, a string's
characters counting among them", and its octets, "counted as the payload's
size when encoded". But the encoding is specified only in roadmap step 5
(VOX-D23), and VOX-D11 does not say what depth counts or whether a string is a
value besides its characters. If it were, a string at the limit of 1,048,576
characters would exceed the limit on values by itself. The steward agreed the
outline of the octet count before step 2 began.
**Decision:** Depth counts lists and vectors: one enclosed by k others is at
depth k + 1, and is refused if that exceeds the limit; atoms, strings, and
`NIL` add none. Each atom, list, `NIL`, vector, and symbol descriptor counts as
one value, and a string counts as its characters, or one if it is empty, and
not once more for itself. A value's octets are one for its type, then: for an
integer, its magnitude in minimal LEB128 — the integer itself if it is not
negative, and −1 − n if it is (VOX-D12); for a ratio, the magnitude of its
numerator and its denominator, each in LEB128; four octets for a single float
and eight for a double; for a character, its UTF-8; for a string, the length of
its UTF-8 in LEB128 and then the UTF-8; for a keyword, its name so written; for
any other symbol or descriptor, its package's name and its own name so written;
for a list or vector, its count in LEB128 and then its elements. `T` and `NIL`
are one octet in all. A structure reached twice counts each time. The estimate
is the internal function `datum-octets`. The model is replaced by the Spec's
encoding when that is written, and the tests of the limits pin it so that the
change is seen.
**Alternatives:** A string counted as a value besides its characters (not
taken: one limit would then undercut another); octets counted by the storage
a Lisp implementation uses (not taken: it is implementation-defined, which is
what VOX-D22 refuses); no limit on octets until the codec exists (not taken:
VOX-D11 has the in-image stage refuse what the codec would).

### VOX-DRAFT-foundation-log-D3 — A symbol and its descriptor cross alike, and the receiver's registry decides which arrives

**Status:** Proposed
**Context:** VOX-D5 says that a descriptor "is never interned or resolved
automatically", and also that "a descriptor is written exactly as the symbol
it names, so the bytes do not depend on the sender's registry"; VOX-D22 makes
a symbol and its descriptor one value. A receiver between images therefore
cannot tell which the sender held, and VOX-D5's context requires that the
in-image carrier give the result a carrier between images would.
**Decision:** `copy-datum` treats a symbol and a descriptor alike. Each is
resolved by its names, under the receiver's registry, with `find-symbol`: it
arrives as the symbol if that resolves, and otherwise as a descriptor or a
refusal, as VOX-DRAFT-foundation-log-D4 says. "Never resolved automatically"
is read as: nothing turns a descriptor into a symbol but a crossing to a
receiver whose registry resolves it, and nothing is ever interned. A symbol's
names are those of its home package and of itself, so a symbol that a
registered package re-exports from an unregistered home package does not
resolve.
**Alternatives:** A descriptor always arriving as a descriptor (not taken: the
in-image carrier would then deliver what no carrier between images can, whose
receivers read the same bytes for both); resolving through any registered
package that exports the symbol (not taken: the wire carries one package's
name, and the home package is the only one a symbol itself names).

### VOX-DRAFT-foundation-log-D4 — `copy-datum` takes the receiver's registry and a policy for unresolved symbols; `check-datum` resolves only when given a registry

**Status:** Proposed
**Context:** VOX-D5 has the receiving endpoint's registry decide, and a symbol
that does not resolve fail closed unless the operation declares that its
payload accepts descriptors (VOX-D21), which shapes declare key by key. Step 2
has no endpoints or operations yet. VOX-D11 says that `check-datum` enforces
every limit "while it copies", and the Plan's table of files names both
`check-datum` and `copy-datum`.
**Decision:** `copy-datum` takes the value and the receiver's registry, which
it requires, and the keywords `:profile` and `:unresolved`. With `:unresolved
:refuse`, the default, a symbol that does not resolve signals
`datum-unresolved-symbol`, a `datum-error`; with `:descriptor`, it arrives as
a descriptor. Step 3's endpoint passes `:descriptor` only for an operation
whose payload accepts descriptors, and its check of the payload's shape refuses
a descriptor at a key that does not allow one. `check-datum` is the same walk
without the copy: it returns the value it was given, resolves symbols only if
given a registry, and otherwise accepts any interned symbol. The copying check
VOX-D11 describes is `copy-datum`.
**Alternatives:** A registry for the image, used by default (not taken: VOX-D5
refuses one registry for the image); descriptors accepted by default (not
taken: VOX-D5 fails closed); one function that copies or not by a flag (not
taken: the Plan names two, and a check that returns its input differs in use
from a copy).

### VOX-DRAFT-foundation-log-D5 — The canonical NaN is made through SBCL's interface; elsewhere a NaN is refused until a portable way exists

**Status:** Proposed
**Context:** VOX-D13 has `copy-datum` write a NaN as the codec would, one
quiet NaN of its format. Common Lisp offers no portable way to make a float
from its bits; VOX-D2 avoids tying Vox to one implementation; SpecOps's
portable float functions become a dependency only at the codec's step.
**Decision:** On SBCL, a NaN is recognized with `sb-ext:float-nan-p` and the
canonical one made with `sb-kernel:make-single-float` and
`sb-kernel:make-double-float`, from the bits `#x7FC00000` and
`#x7FF8000000000000`. On any other implementation, a NaN is recognized as a
float not equal to itself, and `copy-datum` refuses it as outside the profile
rather than deliver a NaN that is not canonical; `check-datum` accepts it. The
choice is revisited at the codec's step, when SpecOps's float functions, or the
codec's own, are available.
**Alternatives:** Copying the NaN unchanged elsewhere (not taken: the in-image
stage and the codec would deliver different values, which VOX-D13 forbids); a
dependency such as ieee-floats now (not taken: VOX-D2 adds nothing without a
decision, and the codec's step brings SpecOps's functions).

### VOX-DRAFT-foundation-log-D6 — Shapes are type expressions after Impulse's describe schemas, and themselves Datum

**Status:** Proposed
**Context:** VOX-D21 has an operation declare its payload's shape — the keys
of a plist, each with a kind, whether it is required, and whether it may be a
symbol descriptor — and whether keys it does not name are refused or passed
through, and has `:describe` return the shapes. It gives no syntax; the Plan's
sketch writes `'(:symbol (string :required t))`. Impulse's describe schemas
already write each field as `(:key :type <type> …)`, with types such as
`(:or :string :null)` and `(:list :name)` (ORIGIN-0006). The steward agreed the
syntax below, and the answers to its four questions, before step 3 began.
**Decision:** A shape is a type expression. The atomic types are `:integer`,
`:ratio`, `:rational`, `:single-float`, `:double-float`, `:float`, `:number`,
`:character`, `:string`, `:keyword`, `:symbol`, `:descriptor`, `:boolean`,
`:null`, and `:any`; the compound types are `(:list T)`, `(:vector T)`,
`(:or T …)`, `(:member value …)`, compared by Datum's equality, and
`(:plist (field …) [:open t])`, whose fields are
`(key [:type T] [:required t] [:doc "…"])`, a field's type being `:any` if it
gives none. Any type may be the whole of a shape, not only a plist. `:symbol`
accepts any resolved symbol, keywords, `T`, and `NIL` among them. `:descriptor`
is a type, not a flag of a key, so that descriptors may be allowed anywhere,
within lists among them; symbols that do not resolve arrive as descriptors
only for an operation whose shape names `:descriptor`, and `:any` accepts any
Datum but a descriptor, so that the default still fails closed (VOX-D5). A
plist's keys are keywords, given once each, in any order; a list of odd length,
a key that is not a keyword, or a key given twice is malformed. A shape is
closed unless it says `:open t`. An absent key differs from one whose value is
`NIL`, which must be of the key's type. A shape is checked when its operation
is defined, and must itself be Datum. A mismatch names its reason — `:type`,
`:missing`, `:unexpected`, or `:malformed` — the keys and indices leading to
it, and the type expected, a plist shape summarized as `:plist`. Limits of
range and length, such as `(:integer :min 0 :max 255)`, are later work.
**Alternatives:** The sketch's form, a plist from keys to types (not taken:
Impulse's schemas already write fields as lists, and a list leaves room for
options); a flag on each key allowing a descriptor, as VOX-D21 words it (not
taken: a type serves every position, and a flag only a key's value); `:any`
accepting descriptors (not taken: an operation would accept them wherever its
shape had `:any`, without saying so); only a plist as the whole of a shape (not
taken: an operation taking a string or a list need not wrap it); limits of
range and length now (not taken: the profile bounds sizes already, and they are
easily added).

### VOX-DRAFT-foundation-log-D7 — Words are numbered by their submitters, their deadlines are moments of the image's clock, and the defaults are ten seconds and thirty minutes

**Status:** Proposed
**Context:** VOX-D17 has a word's identifier assigned by its submitting
endpoint, unique while that endpoint lives, and an effecting operation declare
for how long it remembers identifiers to suppress duplicates. VOX-D19 has each
word carry a deadline, an absolute time, or by default one the carrier gives.
Neither gives the default, nor says what a suppressed duplicate receives. The
steward agreed these answers before step 3 began.
**Decision:** A word's identifier is an integer, counted from 1 by each
submitting endpoint. Within one image a deadline is a moment of the image's
internal real time, made by `deadline-after`; how it is written on the wire is
settled with the word's fields (VOX-O11). A word whose submitter sets no
deadline is given one ten seconds after its submission
(`*default-deadline*`), so the words of a chain submitted at once share the one
window: a word not started by then is refused with `:deadline-exceeded`, and
those chained after it are skipped (VOX-D10); a submitter that needs longer,
such as a commit, sets its own. An effecting operation that declares
`:suppress-duplicates t` remembers identifiers for thirty minutes after the
word it ran completed (`*identifier-retention*`), or for the seconds it gives.
A duplicate receives the original's outcome, after NFSv4.1's reply cache: the
status and result of its completion, copied again, or, if the original is still
running, its outcome when it ends; so the record holds results, not only
identifiers. The record has no cap on its entries, since evicting one early
would break the promise silently; it is kept only for the operations that
promise it, and is built with the carrier, in the next part of step 3. A
completed word ends with the status `:succeeded`.
**Alternatives:** Identifiers of the carrier's or of the image (not taken:
VOX-D17 makes them the submitter's); deadlines as universal time (not taken:
its resolution is a second, and an image's clock can be set back); a default
deadline for each word of a chain from when it starts (not taken: a chain
would have no bound as a whole); a duplicate refused, or answered with a status
of its own (not taken: a retry after a lost completion needs the original's
result); a cap on the record, evicting the oldest (not taken now: a later
decision may add one, saying what an evicted duplicate receives).

### VOX-DRAFT-foundation-log-D8 — An operation's required authority is a token naming a right, which the word's authority grants by holding it

**Status:** Proposed
**Context:** VOX-D20 has `define-operation` declare the authority an operation
requires, a generic function authorize each word from its call context, and
the default authorize an operation that requires none. It does not say what a
requirement is, nor how the default decides one; VOX-D21 has `:describe` report
each operation's required authority. The steward agreed that a requirement is
a Datum token.
**Decision:** An operation's required authority is a Datum token naming a
right, such as `:trader`. The default `authorize` grants it when the word's
authority is that token, by Datum's equality, or is a list holding it; an
operation that requires none is authorized. `:describe` reports the token, so a
token names a right and is never a secret. An endpoint that authorizes
otherwise — by a session or bearer token checked against a service, or by the
object a word names — specializes `authorize` on its own class, and may declare
as an operation's requirement whatever token its method reads. An error
signalled while authorizing refuses the word with the code `:internal`: it did
not run.
**Alternatives:** A predicate as the requirement (not taken: a requirement
reported by `:describe` must be Datum); a secret token compared with what the
word presents (not taken: `:describe` would disclose it); a word's authority as
a single token only (not taken: a peer holding several rights would need a word
for each).

### VOX-DRAFT-foundation-log-D9 — An endpoint serves a word in a fixed order, and a failure's public detail names only what the caller sent

**Status:** Proposed
**Context:** VOX-D4 copies a payload at submission, under the receiver's
registry (VOX-D5); VOX-D20 authorizes before the payload's shape is checked;
VOX-D21 checks the payload after the Datum check and before the handler, and
the result before its completion is written, refusing a payload with
`:invalid-payload` and the path to its first mismatch; VOX-D8 makes the public
detail a code, the operation, and the word's identifier, and keeps the
condition's class name and message at the serving endpoint unless it discloses
them, printed under a handler and within a bound. The order of the checks, the
code of a result that does not match, and the bounds were left open; the
steward agreed that a result's mismatch is `:handler-error`, with its path as
diagnostic detail only.
**Decision:** At submission the serving endpoint looks the operation up,
refusing an unknown one with `:unknown-operation`, and copies the payload under
its own registry and profile, letting symbols that do not resolve arrive as
descriptors only if the operation's shape names `:descriptor` (VOX-DRAFT-foundation-log-D6);
a payload outside Datum is refused with `:invalid-payload`. When the word
starts, the endpoint refuses it if its deadline has passed
(`:deadline-exceeded`), if `authorize` declines it (`:unauthorized`), or if the
payload does not match its shape (`:invalid-payload`), in that order; then runs
the handler with the call context bound; then copies the result under the
submitter's registry and profile, and checks it against the result's shape. An
error from the handler, a result outside Datum or holding a symbol the
submitter does not resolve, and a result not of its shape each end the word
`:failed` with `:handler-error`. A refusal of the payload adds to its detail the
path, the reason — for the Datum check `:outside-profile`, `:cycle`, `:limit`
(with the kind of limit), or `:unresolved-symbol`, and for the shape that of
VOX-DRAFT-foundation-log-D6 — and the type expected, which describe what the
caller sent and the shapes `:describe` already reports. A failure's detail adds
nothing of the condition unless `disclose-failure` is true for it; then it adds
the class name, written with its package, and the printed message, printed
under standard syntax with `*print-length*` 16, `*print-level*` 4,
`*print-lines*` 8, and circularity detected, cut to 1,024 characters, with any
character that is not a Unicode scalar value replaced by U+FFFD, and replaced by
the class name if printing signals an error. A report function that loops
without printing is not bounded: disclosure is an endpoint's choice. The
endpoint keeps its latest 64 failures, with their conditions, through the
generic function `note-failure`, which an endpoint may specialize to log them
instead.
**Alternatives:** Authorizing before the payload is copied (not taken: VOX-D4
copies on the submitting thread, before the word starts; a word whose payload
is outside Datum is therefore refused as such even if it would not have been
authorized, which discloses nothing but what the caller sent); a result's
mismatch as `:internal` (not taken: the handler returned it, and
`:handler-error` says where to look); the path of a result's mismatch in the
public detail (not taken: it describes the server's value, not the caller's);
refusals kept with failures (not taken: a refusal describes what the caller
sent, and its detail says all of it).

### VOX-DRAFT-foundation-log-D10 — A worker resolves the submitter's completion itself, and admission counts places for words and for completions

**Status:** Proposed
**Context:** VOX-D7 admits a word only when a place is free for it in the
submission queue and a place is reserved for its completion, a chain whole or
not at all, within a timeout, and has the carrier move every completion into
the completion the submitter holds as soon as it is written. VOX-D9 names a
submission queue and a completion queue; VOX-D2 makes the bound Vox's own count.
Neither gives the capacities, says when a place is released, or what a
submission waits for when it is given no timeout. The steward agreed that a
worker resolves the completion object directly, to be revisited if testing
finds a fault in it, and the defaults below.
**Decision:** The in-image carrier has no completion queue: a worker, or
whatever ends a word, resolves the completion the submitter holds, once. The
completion queue is the carrier's count of places reserved for completions. A
submission place is held from admission until a worker takes the word's chain
from the queue, and a completion place until the word's completion is written.
A carrier has 256 places for words and 256 for completions by default, and a
chain limit of 64 (VOX-D10); one whose chain limit exceeds either capacity is
refused, since such a chain could never be admitted. A submission is admitted
before its payloads are copied, so a submitter waiting for places holds no
copies; a chain refused when it is received releases its places. `vox-submit`
waits for places at most its timeout, and never past its words' deadline when
it is given none; it then signals `vox-timeout` and queues nothing, with the
restarts `wait-again`, which waits another timeout or `*default-deadline*`
seconds, and `abort`, which abandons the submission and returns `NIL`.
**Alternatives:** A completion queue the submitter drains (not taken: VOX-D7
rules it out, and its stall was VOX-O33); a submission place held until the
word ends (not taken: a running word holds a completion place, which bounds
what is outstanding); copying before admission (not taken: copies would wait
with their submitters, unbounded by the carrier); an admission wait without
limit when no timeout is given (not taken: a word admitted after its deadline
would only be refused).

### VOX-DRAFT-foundation-log-D11 — An endpoint's workers serve every carrier it serves, and a lost worker replaces itself

**Status:** Proposed
**Context:** VOX-D9 has the serving endpoint run a bounded set of worker
threads, one by default, and its supervisor resolve the word a lost worker was
running as `:unknown`, the words chained after it as `:skipped`, and start a
replacement; VOX-D2 has Vox make and supervise the threads itself. It does not
say whose workers serve an endpoint that several carriers reach, when they
start and stop, or what becomes of words still queued when they stop. The
steward chose that the endpoint's workers are shared.
**Decision:** Each endpoint has one queue and its own workers, one by default
(`:workers` to `make-endpoint`), which serve the chains every in-image carrier
to it brings, each carrier keeping its own admission counts. The workers start
when a carrier first brings the endpoint a word, and `stop-endpoint` stops
them: words still queued are resolved `:cancelled`, since they did not start,
and each worker finishes the chain it is serving before it stops; a later
submission starts them again. A worker takes a chain whole and serves its words
in order. When serving ends abnormally — a condition that is not an error, or
a non-local exit from a handler — the worker resolves its word `:unknown` and
the rest of the chain `:skipped` as its stack unwinds, notes the cause as a
failure of the endpoint with the code `:internal`, and, as its last act,
starts its own replacement unless the endpoint is stopping: the supervisor is
the worker's own cleanup, so no thread watches the others. Immediate mode
serves each word on the submitting thread and starts no worker.
**Alternatives:** Workers for each carrier (not taken: an endpoint reached by
many carriers would have threads without bound, the alternative VOX-D9
declines); a supervising thread joined to the workers (not taken: the worker's
cleanup knows its word and its endpoint, and a supervisor would be one more
thread to lose); words still queued served before the workers stop (not taken:
stopping could then take as long as the queue).

### VOX-DRAFT-foundation-log-D12 — A chain is received whole, and a call reaching an endpoint already in it runs inline

**Status:** Proposed
**Context:** VOX-D10 makes a chain a list of words, each but the last carrying
the chain flag, admitted whole, and ended by any word that does not succeed;
VOX-D7 declines admitting a chain word by word, since a prefix the submitter
never meant to run alone would run. VOX-D19 runs a word inline when a handler
submits it to an endpoint already in its call context, and bounds its deadline
by the handler's; VOX-D20 has a word present a Datum authority. When a chain's
words are received, and what a call context's path holds, were left open; the
steward chose that a chain refused at receipt runs no word.
**Decision:** `vox-submit` takes a list as a chain and sets the chain flag on
each of its words but the last, clearing it on the last. A chain is received
whole when it is submitted: each word's payload and authority are copied as the
serving endpoint receives them, and if any word is refused there — its
operation unknown, its payload outside Datum, or its authority outside Datum,
refused as `:unauthorized` — that word is `:refused` and every other word of
the chain, before it or after, is `:skipped`, naming it; none runs. The checks
made when a word starts — its deadline, its authority, its payload's shape —
end the chain in order, as VOX-D10 has it. A word's call context records as its
path the path of the call that submitted it, if any, followed by the carrier's
submitting and serving endpoints not already in it; a word a handler submits to
a carrier whose serving endpoint is in that path is received and served at once
on the submitting thread, without admission, and its deadline is no later than
the handler's.
**Alternatives:** Running the words of a chain before the one refused at
receipt (not taken: the prefix the submitter never meant to run alone); chain
flags required of the submitter, and a chain with inconsistent flags refused
(not taken: the list already says which words are chained); an authority
outside Datum refused as `:invalid-payload` (not taken: it is not the payload,
and an authority that cannot be read grants nothing).

### VOX-DRAFT-foundation-log-D13 — A wait ends at the word's deadline, every word that does not succeed signals, and what did not run may be retried

**Status:** Proposed
**Context:** VOX-D7 has `vox-await` wait with an optional timeout and signal
`vox-timeout` with `wait-again` and `abort`; VOX-D19 ends a caller's wait at the
word's deadline in any case, and a handler's at its own; VOX-D8 signals
`vox-remote-error` for a word that failed, was refused, or ended unknown, with
`retry-submission`, `use-value`, and `abort`; VOX-D18 offers
`retry-submission` for a refused word and by effect class; VOX-D10 has a
skipped word name the word that ended its chain; VOX-D20 lets only a word's
submitter cancel it by default. They do not say how long a wait lasts with no
timeout, what `wait-again` waits for, what awaiting a cancelled or skipped word
does, or what detail those words carry. The steward agreed the answers below.
**Decision:** `vox-await` waits at most its timeout, and its first wait ends at
the word's deadline in any case; within a handler, no wait outlasts the
handler's own deadline. `wait-again` waits another timeout, or
`*default-deadline*` seconds if none was given, still bounded within a handler;
`abort` returns `NIL`, leaving the word to run and its result to be discarded.
Awaiting any word that did not succeed signals `vox-remote-error`.
`retry-submission` is offered for a word that is `:refused`, `:cancelled`, or
`:skipped`, since none of them ran, and otherwise as VOX-D18 has it; a retry
submits the same word again under its own identifier, with a fresh default
deadline if it set none. A cancelled, skipped, or unknown word's detail is its
operation and identifier, with no failure code, since none of them reports a
failure of the word; a skipped word's adds `:ended-by`, the identifier of the
word that ended its chain. `vox-cancel` asks the serving endpoint's generic
function `authorize-cancellation`, with a call context of the request and the
word's own, whose default lets only the word's submitter cancel it; a
cancellation it declines returns false.
**Alternatives:** A wait without limit when no timeout is given (not taken:
VOX-D19 ends it at the deadline); a cancelled or skipped word returning `NIL`
from `vox-await` (not taken: a caller awaiting a result would take `NIL` for
one); `retry-submission` only where VOX-D18 lists it (not taken: a cancelled or
skipped word is as surely unrun as a refused one); a failure code for each
status (not taken: the codes name failures, and VOX-D8 grows them only by
decision).

### VOX-DRAFT-foundation-log-D14 — A word is recorded for its duplicates when it starts, and a duplicate that outwaits its deadline is unknown

**Status:** Proposed
**Context:** VOX-DRAFT-foundation-log-D7 has a duplicate receive the original's
outcome, or, if the original is still running, its outcome when it ends, and
the record keep only words whose operations promise suppression. When a word
enters the record, what a refused one leaves there, and how long a duplicate
waits for a running original were left to the carrier's part.
**Decision:** An endpoint enters a word in its record, by its submitter and
identifier, when the word starts to be served, and records its outcome when it
ends; if the word is refused as it starts it did not run, and its entry is
removed, so the same word submitted again is served. If serving ends
abnormally, the entry records the outcome `:unknown`. A duplicate of a word
that has ended receives its status and result, copied afresh for the
submitter; one of a word still running waits for it, but no longer than its
own deadline, and then ends `:unknown`, since the original may by then have
taken effect. An entry is forgotten once its operation's retention has passed
since the word ended, when it is next looked up or when the endpoint purges its
record, at most once a second.
**Alternatives:** Entering a word when it is admitted (not taken: a word refused
before it runs would answer its corrections with its refusal); a duplicate of a
running word refused, or run again (not taken: the first gives the caller
nothing to act on, and the second is the duplicate the operation promised to
suppress); a duplicate waiting without limit (not taken: every word has a
deadline, VOX-D19).

### VOX-DRAFT-foundation-log-D15 — The word in a call context is the word as the serving endpoint received it

**Status:** Proposed
**Context:** VOX-D20 has the serving endpoint authorize each word from its call
context, and the conformance suite test apart the authorization of an
operation, of the object or session a word names, and of access to a buffer.
The authorizing generic function receives the context and the operation; the
object a word names is in its payload, and its buffers are a field of the word.
As the second part of step 3 left it, the context's word was the submitter's
own object, whose payload is the original that VOX-D4 copies, so that an
authorization method or a handler reading it read what the submitter could
still change, on another thread.
**Decision:** The word in a call context is the word as the serving endpoint
received it: a word of its own, with the submitter's identifier, operation,
and flags, the payload and authority as copied at receipt, its deadline as the
carrier gave it, and its own list of the buffer references, which pass through
unchanged. Authorization by session reads the context's authority; by object,
the received word's payload; by buffer, its buffer references. The completion
keeps the submitter's word, which a retry submits again.
**Alternatives:** The payload passed to the authorizing generic function as an
argument (not taken: VOX-D20 gives it the context and the operation, and the
buffers and the identifier would need arguments too); the payload and buffers
as fields of the context beside the submitter's word (not taken: the word
itself would still expose the submitter's payload); the submitter's word, read
with care (not taken: nothing would stop a method from reading the payload
that VOX-D4 exists to keep from it).

### VOX-DRAFT-foundation-log-D16 — The conformance suite is written once and defined for each carrier, in suites listed with the others

**Status:** Proposed
**Context:** VOX-0002's "Testing every carrier alike" writes the tests of the
protocol against the carrier's generic functions, so that each later carrier
runs the same suite, and names what it tests on worker threads. Square defines
the whole suite hierarchy in `test/helpers.lisp`, never scattered across test
files, and FiveAM has no suites parameterized by a value. The tests the second
part wrote for the in-image carrier were for the most part what every carrier
must pass.
**Decision:** The conformance tests are written once, each topic in a file of
its own, with `def-conformance-test`, which defines an ordinary FiveAM test for
each carrier listed in `*conformance-carriers*`, named for the carrier — such
as `in-image/a-chain-is-carried-out-in-order` — in that carrier's suite of the
topic, with `make-test-carrier` making that carrier for the test's body;
`in-conformance-topic` selects the topic of a file's tests as `in-suite` selects
a suite. Each carrier's suites — one for the carrier and one for each topic —
are listed in `test/helpers.lisp` with the rest of the hierarchy, so that a
carrier is added to the suite by an entry in `*conformance-carriers*` and its
suites. A carrier is made from the keywords `:client`, `:server`, `:capacity`,
`:completion-capacity`, and `:chain-limit`, the conformance suite assumes both
endpoints in the image that runs it, and its tests make their carriers'
endpoints with `with-test-endpoints` and stop them at the end. What only one
carrier does — the in-image carrier's defaults, named and parallel workers,
stopping, and immediate mode — is tested in that carrier's own suite.
**Alternatives:** One conformance suite run under a binding of the carrier to
test (not taken: only the carrier bound by default would run in `test-op`, and a
failure would not say which carrier failed); suites generated for each carrier
by a macro (not taken: the hierarchy would no longer be read from
`test/helpers.lisp`, as Square requires); a test defined by hand for each
carrier (not taken: the copies would drift apart).

### VOX-DRAFT-foundation-log-D17 — A carrier that can lose words reports a word it cannot take, ends a lost one unknown, and cancels what it never delivered

**Status:** Proposed
**Context:** VOX-D17 ends a word `:unknown` when it may have run and no
completion can say which, "on later carriers, when the carrier or the peer is
lost after the word was submitted", and leaves the restart that asks a peer
what became of it to those carriers' Plans. VOX-D7 signals `vox-timeout` when no
place opens, and queues nothing. Neither says how a carrier reports a word it
cannot take at all, when a word whose completion never arrives ends — its
completion place must be released, or the carrier stalls as VOX-O33 warns —
or what the words outstanding to a peer that ends become. The steward chose the
answers below.
**Decision:** A carrier that cannot take a word at all — its peer gone, or the
word lost before admission — signals `vox-unavailable` from `vox-submit`,
carrying the carrier, with the restarts `wait-again`, which tries the
submission again, and `abort`, which returns `NIL`; nothing is queued, and the
word did not run. A loss the carrier detects — a word or a completion lost in
transit, or its peer ended — ends each word concerned `:unknown` at once. A
carrier that can lose words also ends `:unknown` a word whose completion has
not arrived by its deadline and a grace the carrier sets, so that its place is
released even when no loss is detected; a completion arriving later is
discarded. The grace keeps a completion already on its way, such as that of a
word refused for its passed deadline a moment after it, from being taken for
lost. When the serving peer ends, the words the carrier knows it never
delivered end `:cancelled`, since they cannot have run, and those delivered
without a completion end `:unknown`; later submissions signal
`vox-unavailable`. These statuses carry no failure code, as
VOX-DRAFT-foundation-log-D13 has it.
**Alternatives:** `vox-timeout` for a word that cannot be taken (not taken: it
says the carrier is full, not that its peer is gone); a word that cannot be
taken resolved `:refused` with a new code `:unavailable` (not taken: the
serving endpoint did not decline it, and the codes grow only by decision); a
lost word ended only when a loss is detected (not taken: a silent loss would
hold its place for ever); a lost word ended at its deadline exactly (not
taken: completions on their way would be discarded); every outstanding word
`:unknown` when the peer ends (not taken: a word known never delivered is known
not to have run, and may be submitted again safely).

### VOX-DRAFT-foundation-log-D18 — The fault-injecting carrier is part of the library, wraps any carrier, and injects only the faults asked of it

**Status:** Proposed
**Context:** VOX-0002's "Testing every carrier alike" gives the conformance
suite a fault-injecting carrier, wrapping another, that drops, delays,
duplicates, and reorders words and completions, ends a peer, and loses a word
before admission and after its effect but before its completion, so that every
status of VOX-D17 is exercised. VOX-D16's worked effects executor is to
demonstrate a chain that fails partway, and Seed's tests of its own executor
will need partial failure too. The steward chose that the carrier be part of
the library, and that the conformance suite run through it injecting nothing.
**Decision:** `fault-carrier`, in `src/faults.lisp`, wraps any carrier and
forwards words through it, behaving as a carrier that can lose words, under
VOX-DRAFT-foundation-log-D17. It injects only the faults its function gives
for each word — a plist of `:refuse-admission`, `:drop-word`, `:lose-word`,
`:delay-word`, `:duplicate-word`, `:drop-completion`, `:lose-completion`,
`:delay-completion`, and `:duplicate-completion` — so that tests are
deterministic; a delay is seconds, or a function called first, such as a gate a
test opens, and reordering is made by delaying. `end-peer` ends its serving
peer. A word with no delay is forwarded on the submitting thread, so that
admission, its timeout, and inline calls behave as through the carrier it
wraps, and a completion that has arrived with no fault asked of it is delivered
before `vox-submit` returns; otherwise a thread of the fault carrier delivers
it. A completion delayed past the deadline and grace is discarded when it is
delivered. The conformance suite runs whole against the in-image carrier
wrapped in a fault carrier injecting nothing, the carrier `wrapped`, and its
topic `faults` wraps each carrier under test in a fault carrier and injects
each fault.
**Alternatives:** A fixture of Vox's test system only (not taken: Seed's tests
need it); faults chosen at random, with a seed (not taken: a failure should be
reproduced by reading the test); delays in seconds only (not taken: a test
would wait on time, which Square forbids, where it can wait on a gate).

### VOX-DRAFT-foundation-log-D19 — The effects executor is a system of its own, with one carrier for each transaction, and its commit returns a report

**Status:** Proposed
**Context:** VOX-D16 has Vox supply a worked example of an effects executor:
effects queued as words during an act phase, submitted as a chain at commit,
and discarded if the act fails, with a test double of a branch; it demonstrates
a chain whose third word fails after the first two have taken effect, what its
completions report, how the application reconciles it, and that
`retry-submission` is offered only where VOX-D18 allows. Seed's design snapshots
`of-state` on entry to a transaction and restores it if the act fails
(SEED-0009, "Transactions"). VOX-D2 names the systems `vox` and `vox/test`;
VOX-0002's table of files puts the executor in `src/examples/effects.lisp`. A
chain goes through one carrier to one endpoint (VOX-D10). How the example
loads, what an act phase may queue, and how a commit reports were left open;
the steward chose the answers below.
**Decision:** The executor is the secondary system `vox/examples`, which adds
no dependency, in the package `vox.effects`; Vox's tests depend on it, and Seed
loads it to adopt the executor. `with-transaction` takes a carrier and,
optionally, a place holding the branch's state, which it copies as a tree on
entry; it binds a fresh queue of effects and runs the act phase. If the act
phase unwinds, the queue is discarded and the place restored, and no effect
runs; if it returns, the queued words are submitted as one chain, and
`with-transaction` returns the act phase's value and the commit's report. A
transaction has one carrier: `queue-effect` refuses an effect for another while
acting, failing the act phase, since effects spread over several endpoints need
a coordinator (VOX-O44). `queue-effect` checks and copies the payload when it is
queued, so that a payload outside Datum fails the act phase and later changes to
the act phase's data do not reach the effect. A transaction begun within
another's act phase joins it: its effects commit with the enclosing
transaction's, and its unwinding discards only its own. The commit awaits each
completion within its word's deadline and returns a report, never signalling
for a chain that did not succeed whole: an outcome for each effect, read from
its completion as it stands — so that one whose wait ended is reported
outstanding until it arrives — or unsubmitted, if the submission was abandoned
at admission, whose `vox-timeout` or `vox-unavailable` reaches the caller with
its restarts. The report says which effects were applied, which ended the
chain, which were skipped, which are outstanding, and whether a retry is
allowed for each, as `retry-allowed-p`, now exported, decides. The worked
example reconciles from the report by recording in the branch's state the
operations not known to have been applied; it undoes nothing.
**Alternatives:** The executor in the system `vox` (not taken: the library
would carry an example); one chain for each carrier, submitted in turn (not
taken: a coordinator in all but name, with no recovery between chains); a
condition signalled for a partial commit (not taken: partial application is an
outcome to reconcile, and a signal invites unwinding past it); a commit that
returns its completions at once (not taken: the report would say nothing until
read again, and Seed's commit needs to know what was applied); copying the
payload only at submission (not taken: the act phase may change its data after
queueing, and a payload outside Datum would be found only after the act phase
had committed).

## Implementation

### `vox.asd`

Defines the two systems. `vox` reads its sources from `src/`, serially, and
depends on bordeaux-threads and lparallel; its `test-op` runs that of
`vox/test`, which depends on `vox`, FiveAM, and `hamcrest/fiveam`, loads its
files from `test/` in Square's order — package, helpers, then the test files —
and calls the runner in its own `test-op`
(`vox.asd:vox/test@317e36d`). Both carry version 0.0.1.

### `src/package.lisp`

Defines the package `vox`, which uses only `cl` and, in step 1, exports nothing
(`src/package.lisp:vox@317e36d`).

### `test/package.lisp` and `test/helpers.lisp`

The package `vox-tests` uses `cl` and `vox`, imports FiveAM's operators and
cl-hamcrest's `assert-that` explicitly, and exports only the two runners. The
helpers define the root suite `vox` and its first child, `systems`, and the
runners in Square's form — run, explain, and return the status
(`test/helpers.lisp:run-all-tests@317e36d`,
`test/helpers.lisp:run-suite@317e36d`) — with `run-all-tests` taking
`:skip-slow`, which runs the suites listed as fast. No suite is slow yet.

### `test/test-systems.lisp`

Four tests pin what VOX-D2 adopts. bordeaux-threads's `bt2` package is present,
with the threads, locks, and condition variables the carriers need, which an
older bordeaux-threads, before version 0.9, would lack
(`test/test-systems.lisp:bt2-provides-the-carriers-primitives@317e36d`). An
unbounded lparallel queue gives its items back in order; accepts a thousand
pushes without being full, so that a carrier's bound is Vox's own admission
count, not the queue's
(`test/test-systems.lisp:lparallel-unbounded-queue-is-never-full@317e36d`); and,
empty, returns from a timed pop at its timeout with no item, which is how a
worker waiting for words will notice a deadline or a stop
(`test/test-systems.lisp:lparallel-timed-pop-returns-at-its-timeout@317e36d`).
These are tests of a dependency's behaviour, kept so that an upgrade that
changed it would be caught before the carrier is.

## Verification

Run from the repository's root, with Quicklisp loaded:

```text
sbcl --non-interactive --eval '(asdf:load-asd (truename "vox.asd"))' \
     --eval '(ql:quickload :vox/test)' --eval '(asdf:test-system :vox)'
```

Result at commit `317e36d`, on SBCL 2.3.4, with bordeaux-threads 0.9.1,
lparallel 2.8.4, FiveAM from Quicklisp's 2023-06-18 dist, and the phantomics
cl-hamcrest fork at commit `72aa9de`: 4 tests, 13 checks, 100% pass. The
systems compile without warnings when loaded afresh.

## Files

Table: Files added in step 1, in commit `317e36d`.

| File | Action | Description |
|------|--------|-------------|
| `vox.asd` | **New** | The systems `vox` and `vox/test` |
| `src/package.lisp` | **New** | The package `vox` |
| `test/package.lisp` | **New** | The test package `vox-tests` |
| `test/helpers.lisp` | **New** | The suite hierarchy and the runners |
| `test/test-systems.lisp` | **New** | Tests of the dependencies VOX-D2 adopts |
| `doc/Log.Foundation.md` | **New** | This Log |

## Outstanding Work

- **Finding the system.** ASDF finds `vox` only when `vox.asd` is loaded by
  path, as the verification above does, until the repository is linked into
  Quicklisp's `local-projects`, as SpecOps, Origin, and Seed are.
- **VOX-O20.** Complex numbers and arrays that are not simple have an interim
  answer only (VOX-DRAFT-foundation-log-D1).
- **The stand-in count of octets** is replaced by the Spec's encoding at step 5
  (VOX-DRAFT-foundation-log-D2).
- **A canonical NaN on implementations other than SBCL** waits on the codec's
  step (VOX-DRAFT-foundation-log-D5).
- **Conformance between images.** The conformance suite assumes both endpoints
  in the image that runs it (VOX-DRAFT-foundation-log-D16); a carrier between
  two processes needs a way to run the serving side in the other.
- **Completions resolved directly** (VOX-DRAFT-foundation-log-D10) found no
  fault under the conformance suite or the fault-injecting carrier; they stay
  open to revision when a carrier between processes is built.
- **Asking a peer what became of a word** of unknown outcome is left, as
  VOX-D17 has it, to the carriers that can lose words, and their Plans.
- **Commit-pinned references for step 4.** Its installment names files and
  functions; references pinned to the commit that holds it are added once the
  steward has made it.
- **Seed's adoption** of the protocol and the executor, and its `grow` adapter,
  are Seed's work, in a Plan of its own (VOX-D16), as is how a commit recovers
  (VOX-O44).
- **Step 5** of VOX-0002's roadmap: the Spec of the encoding and its corpus, with
  the walker kept as its oracle (VOX-D22, VOX-D23, VOX-D12), written while
  SpecOps builds recursion.

## Update 2026-12-29 — Step 2: Datum in the image

Step 2 builds Datum within one image (VOX-D3, VOX-D4, VOX-D5, VOX-D11,
VOX-D22): profiles and their limits, checking and copying as one walk,
registries and symbol descriptors, Datum's equality, and the conditions that
name each refusal, with tests of every refusal. It makes the decisions
VOX-DRAFT-foundation-log-D1 to VOX-DRAFT-foundation-log-D5.

### `src/conditions.lisp`

`datum-error` carries the path to the offending element — the indices from the
value's root, through lists, vectors, and strings — and the element itself.
Its subclasses name the cause: `datum-outside-profile`; `datum-cycle`;
`datum-limit-exceeded`, with the kind of limit and its value in the profile
applied; and `datum-unresolved-symbol`, with the names of the package and the
symbol. A report describes the offending element by its type, or a
character by its code point, and never prints the element, which may be large
or circular (`src/conditions.lisp:datum-error@cd4ccf6`,
`src/conditions.lisp:describe-offender@cd4ccf6`).

### `src/datum.lisp`

A `profile` holds a name and the six limits of VOX-D11, whose defaults are its
slots' initforms (`src/datum.lisp:profile@cd4ccf6`); `*datum-profile*` is
the Datum profile, and `tighten-profile` returns one of the same name with
limits lowered, and refuses to raise one
(`src/datum.lisp:tighten-profile@cd4ccf6`). A `registry` holds the names of
its packages, as `register-package` finds them, so that a package registered by
a nickname is held by its name; the list is replaced, never altered, so a walk
reads it without a lock (`src/datum.lisp:register-package@cd4ccf6`). A
`symbol-descriptor` is a structure of two simple strings, the names of a
package and a symbol (`src/datum.lisp:symbol-descriptor@cd4ccf6`);
`resolve-symbol` resolves names without interning, as VOX-D5 has it
(`src/datum.lisp:resolve-symbol@cd4ccf6`).

One walk serves `check-datum` and `copy-datum`
(`src/datum.lisp:check-datum@cd4ccf6`, `src/datum.lisp:copy-datum@cd4ccf6`).
It dispatches on the kind of each value and refuses all others
(`src/datum.lisp:walk-value@cd4ccf6`); it walks a list's conses iteratively, so
that a long list does not deepen the stack, and keeps the conses and vectors on
the path from the root in a table, so that a cycle is refused where it closes
while structure reached twice is walked, and copied, once for each occurrence
(`src/datum.lisp:walk-list@cd4ccf6`). Each value is charged against the limits
on values and octets as it is met, under VOX-DRAFT-foundation-log-D2, so that
a refusal comes before the walk has done more than the limits allow
(`src/datum.lisp:charge@cd4ccf6`, `src/datum.lisp:datum-octets@cd4ccf6`). A
string's characters are checked as Unicode scalar values as they are copied
into a simple string (`src/datum.lisp:walk-string@cd4ccf6`); a NaN is copied
as the canonical one, under VOX-DRAFT-foundation-log-D5
(`src/datum.lisp:canonical-nan@cd4ccf6`); symbols and descriptors cross under
the registry, under VOX-DRAFT-foundation-log-D3 and
VOX-DRAFT-foundation-log-D4 (`src/datum.lisp:cross-symbol@cd4ccf6`).
`datum-equal` is VOX-D22's equality, by kind, with a symbol equal to its
descriptor and every NaN of a format one value
(`src/datum.lisp:datum-equal@cd4ccf6`).

### Tests

The suite `datum` has five child suites, one to a file. `datum-values` tests
each kind accepted and each refused — functions, streams, structures,
instances, hash tables, packages, pathnames, complex numbers, improper lists,
specialized and multidimensional arrays, uninterned symbols, and surrogates
alone and in strings — with the path each refusal names, and cycles through a
list's cdr, its car, and vectors. `datum-copying` tests that a copy shares no
structure with its original, copies structure reached twice apart, makes
simple strings and vectors of base strings and arrays that are not simple, and
writes every NaN as the canonical one. `datum-symbols` tests resolution under a
registry: `T`, `NIL`, and keywords always; an external symbol of a registered
package as itself; refusal by default and descriptors where accepted
otherwise; descriptors resolving like their symbols; no package found by its
nickname; and nothing interned. `datum-limits` tests each limit at and past
its default or a tightened value, structure reached twice counting twice, and
the estimate of octets case by case. `datum-equality` tests VOX-D22's equality
kind by kind. The tests of NaNs and infinities name them through SBCL's
interface and run on SBCL only. Among them, pinned to commit `cd4ccf6`:
`test/test-datum-values.lisp:datum-refuses-a-cycle-through-a-car@cd4ccf6`,
`test/test-datum-copying.lisp:copy-makes-structure-reached-twice-two-copies@cd4ccf6`,
`test/test-datum-symbols.lisp:crossing-never-interns@cd4ccf6`,
`test/test-datum-limits.lisp:octets-are-estimated-by-type-count-and-content@cd4ccf6`,
and `test/test-datum-equality.lisp:a-symbol-and-its-descriptor-are-one-value@cd4ccf6`.

### Verification of step 2

Run with the command above, from a clean cache of compiled files, at commit
`cd4ccf6`: 55 tests,
195 checks, 100% pass, in 0.06 seconds of running; the library compiles
without warnings. A test first written with a function as an expected value
failed, because cl-hamcrest's `has-accessors` takes a function given as an
expected value for a matcher; that test compares the value with `eq` instead.

### Files of step 2

Table: Files added or changed in step 2, in commit `cd4ccf6`.

| File | Action | Description |
|------|--------|-------------|
| `vox.asd` | Modified | The new source and test files |
| `src/package.lisp` | Modified | Exports Datum's names |
| `src/conditions.lisp` | **New** | `datum-error` and its subclasses |
| `src/datum.lisp` | **New** | Profiles, registries, descriptors, checking, copying, equality |
| `test/package.lisp` | Modified | Matchers imported; the packages the tests of symbols cross |
| `test/helpers.lisp` | Modified | The suites of Datum; a registry factory and value builders |
| `test/test-datum-values.lisp` | **New** | Kinds accepted and refused, cycles, structure reached twice |
| `test/test-datum-copying.lisp` | **New** | Copies, simple strings and vectors, NaNs |
| `test/test-datum-symbols.lisp` | **New** | Registries, descriptors, resolution without interning |
| `test/test-datum-limits.lisp` | **New** | The limits, tightening, and the estimate of octets |
| `test/test-datum-equality.lisp` | **New** | Datum's equality |
| `doc/Log.Foundation.md` | Modified | This installment, step 1's pinned references, and five decisions |

## Update 2026-12-30 — Step 3, first part: the protocol and endpoints

Step 3 of VOX-0002's roadmap, the in-image carrier, is carried out in four
parts, as the steward agreed: the protocol and endpoints; the carrier itself,
with admission, workers and their supervisor, chains, cancellation, deadlines,
nested calls, and immediate mode; the carrier conformance suite; and its
fault-injecting carrier. This first part builds what every carrier uses and no
carrier is needed to test (VOX-D6, VOX-D8, VOX-D17 to VOX-D21): words,
completions, and call contexts; endpoints and their operation tables, with
`define-operation`, effect classes, payload and result shapes, required
authority, and `:describe`; authorization; failures as data; and the serving
path, from receiving a payload to copying a result back. It makes the decisions
VOX-DRAFT-foundation-log-D6 to VOX-DRAFT-foundation-log-D9. The Plan's
indicative layout puts payload shapes in `src/endpoint.lisp`; they have a file
of their own, `src/shape.lisp`, since the shape language is used apart from
endpoints.

### `src/shape.lisp`

The shape language of VOX-DRAFT-foundation-log-D6. `check-shape` checks that a
shape is Datum and a well-formed type expression, signalling `invalid-shape`
with a sentence saying what is wrong; `match-shape` returns a value that
matches and otherwise signals `shape-mismatch`, with the reason, the path of
keys and indices, the type expected, and the value found. Matching returns the
first mismatch as data rather than signalling it, so that `(:or …)` tries each
alternative without handling conditions
(`src/shape.lisp:check-shape@78c7b3a`, `src/shape.lisp:match-shape@78c7b3a`,
`src/shape.lisp:match@78c7b3a`). `shape-accepts-descriptors-p` says whether a
shape names `:descriptor`, which decides how a payload's unresolved symbols
cross (`src/shape.lisp:shape-accepts-descriptors-p@78c7b3a`).

### `src/protocol.lisp`

The vocabularies decided by VOX-D8, VOX-D17, and VOX-D18 —
`*terminal-statuses*`, `*failure-codes*`, `*effect-classes*` — and the defaults
of VOX-DRAFT-foundation-log-D7, `*default-deadline*` and
`*identifier-retention*`. Deadlines are made by `deadline-after` and tested by
`deadline-passed-p`. A `word` holds its identifier, assigned when it is
submitted, its operation, a keyword, its payload, buffer references, deadline,
authority, and flags, and prints as a plist within bounds of length and depth,
so that a payload not yet checked, even a circular one, can be printed
(`src/protocol.lisp:word@78c7b3a`). A `completion` holds the word, the status,
the result, the effect class, and the detail, with a lock and condition
variable; `resolve-completion` resolves it once and wakes its waiters, and
returns false to any later writer, so that a cancellation and a worker
finishing cannot both resolve one word
(`src/protocol.lisp:resolve-completion@78c7b3a`). A `call-context` holds the
submitting endpoint, the authority, the deadline, the endpoints the call has
passed through, and the word, and `vox-context` returns the one bound while a
handler runs (`src/protocol.lisp:call-context@78c7b3a`).

### `src/endpoint.lisp`

An `endpoint` holds its name, a keyword, its registry and profile, its
operation table, its latest failures, and the counter that numbers the words it
submits. The table is a list replaced under a lock, never altered, so that
workers read it without one, as a registry is read. `make-operation` checks
every declaration — the effect class, the shapes, the required authority, and
duplicate suppression, which only an effecting operation may declare — and
`define-operation` installs the operation it makes, replacing one of the same
name (`src/endpoint.lisp:make-operation@78c7b3a`,
`src/endpoint.lisp:define-operation@78c7b3a`). Every endpoint serves
`:describe` from the start, a safe operation that may be neither redefined nor
removed, and which declares its own result's shape; it returns the endpoint's
name and each operation's declarations in order of name, omitting those not
declared (`src/endpoint.lisp:describe-endpoint@78c7b3a`).

`authorize`, `disclose-failure`, and `note-failure` are generic functions an
endpoint may specialize on its own class, with the defaults of
VOX-DRAFT-foundation-log-D8 and VOX-DRAFT-foundation-log-D9
(`src/endpoint.lisp:authorize@78c7b3a`,
`src/endpoint.lisp:failure-detail@78c7b3a`). The serving path is two
functions, which every carrier will call: `receive-payload`, on the submitting
thread, and `serve-word`, when the word starts, which returns the status, the
result, the detail, and the effect class, for the carrier to resolve the
completion with (`src/endpoint.lisp:receive-payload@78c7b3a`,
`src/endpoint.lisp:serve-word@78c7b3a`). An error the handler signals is caught with
`handler-case`, and any other condition passes through `serve-word`, for the
carrier's supervisor to treat as the end of its worker (VOX-D9).

### Tests of the first part

The suite `protocol` has four child suites, one to a file. `shapes` tests each
type, well-formed and malformed shapes, `:symbol`, `:keyword`, and `:any`
against symbols and descriptors, lists, vectors, `:or`, and `:member` by Datum's
equality, and plist shapes — fields in any order, required keys, closed and
open shapes, malformed plists, an absent key against `NIL`, and the paths of
nested mismatches. `words` tests words' fields and printing, deadlines,
completions resolved once, and the vocabularies against those decided.
`operations` tests endpoints, `define-operation` and the checks of its
declarations, duplicate suppression, redefinition and removal, `:describe` and
its description, and word identifiers. `serving` serves words on the test's own
thread through the helper `serve-now`, as a carrier will on its workers: the
Plan's sketch end to end; copies of payloads and results; each refusal, with
the handler shown not to have run; authorization by token, by an endpoint's own
method, and by one that signals; the call context a handler reads; failures
with public detail only, the failures an endpoint keeps, disclosure and its
bounds; results outside Datum, unresolved at the submitter, or not of their
shape; and a condition that is not an error passing through. Among them, pinned
to commit `78c7b3a`:
`test/test-shapes.lisp:a-mismatch-names-the-keys-and-indices-leading-to-it@78c7b3a`,
`test/test-words.lisp:a-completion-is-resolved-once@78c7b3a`,
`test/test-operations.lisp:describe-reports-every-operations-declarations@78c7b3a`,
and
`test/test-serving.lisp:an-unresolved-symbol-is-refused-unless-the-shape-accepts-descriptors@78c7b3a`.

### Verification of the first part

Run with the command above, from a clean cache of compiled files, at commit
`78c7b3a`: 107 tests,
429 checks, 100% pass; the library and its tests compile without warnings. As a
check of the tests themselves, the suite `protocol` was run once in an image in
which the default `authorize` granted everything, plist shapes matched
anything, and `:boolean` was not a type: 21 of its checks failed.

### Files of the first part

Table: Files added or changed in the first part of step 3, in commit `78c7b3a`.

| File | Action | Description |
|------|--------|-------------|
| `vox.asd` | Modified | The new source and test files |
| `src/package.lisp` | Modified | Exports the protocol's, endpoints', and shapes' names |
| `src/conditions.lisp` | Modified | `invalid-shape` and `shape-mismatch`; an interned symbol described as such |
| `src/shape.lisp` | **New** | The shape language: checking shapes, matching values |
| `src/protocol.lisp` | **New** | Vocabularies and defaults, deadlines, words, completions, call contexts |
| `src/endpoint.lisp` | **New** | Operations, endpoints, `define-operation`, `:describe`, authorization, failure detail, serving |
| `test/package.lisp` | Modified | Matchers of plists; the internals the tests reach |
| `test/helpers.lisp` | Modified | The suites of the protocol; endpoints and `serve-now` for the tests |
| `test/test-shapes.lisp` | **New** | The shape language |
| `test/test-words.lisp` | **New** | Words, deadlines, completions, call contexts |
| `test/test-operations.lisp` | **New** | Endpoints, operation tables, `:describe` |
| `test/test-serving.lisp` | **New** | Serving a word: refusals, authorization, failures, results |
| `doc/Log.Foundation.md` | Modified | This installment, step 2's pinned references, and four decisions |

## Update 2026-12-30 — Step 3, second part: the in-image carrier

The second part of step 3 builds the in-image carrier (VOX-D7, VOX-D9, VOX-D10,
VOX-D17 to VOX-D20): the protocol every carrier implements, with `vox-submit`,
`vox-await`, `vox-resolved-p`, and `vox-cancel`; admission; the endpoint's
workers and their supervisor; chains; cancellation; deadlines given by default
and propagated; nested calls run inline; immediate mode; and the record that
suppresses duplicates. It makes the decisions VOX-DRAFT-foundation-log-D10 to
VOX-DRAFT-foundation-log-D14, of which the steward chose five points before it
began: shared workers, a chain refused at receipt running no word, the default
capacities, waits ending at the word's deadline, and retries offered for words
that did not run.

### `src/carrier.lisp`

The protocol every carrier implements: the class `carrier`, holding its
submitting and serving endpoints, and the generic functions `vox-submit` and
`cancel-word`. Awaiting is the same on every carrier, since each moves an
outcome into the completion the submitter holds: `vox-resolved-p` tests it,
`vox-cancel` asks its carrier to withdraw its word, and `vox-await` waits for
it within the bounds of VOX-DRAFT-foundation-log-D13 and returns the result,
or signals `vox-timeout` or `vox-remote-error` with the caller's restarts. The
restart `retry-submission` is offered only where `retry-allowed-p` finds it
safe, by status and effect class (`src/carrier.lisp:vox-await@18ce166`,
`src/carrier.lisp:deliver@18ce166`, `src/carrier.lisp:retry-allowed-p@18ce166`).

### `src/in-image.lisp`

The class `in-image-carrier` and `make-in-image-carrier`, with the capacities of
VOX-DRAFT-foundation-log-D10. `vox-submit` sets a chain's flags, makes an entry
for each word — its identifier, its deadline bounded by the calling handler's,
its completion, and its call context with the path of
VOX-DRAFT-foundation-log-D12 — and then either serves the chain at once on the
submitting thread, in immediate mode or for a call reaching an endpoint already
in the caller's path, or admits it whole, receives it, and pushes it onto the
serving endpoint's queue as one item
(`src/in-image.lisp:vox-submit@18ce166`,
`src/in-image.lisp:admit-or-time-out@18ce166`). `receive-chain` copies each
payload and authority as the serving endpoint receives them, and refuses the
chain whole if one is refused (`src/in-image.lisp:receive-chain@18ce166`).
`run-chain` serves a chain's words in order through `run-entry`, skips the
words after one that does not succeed, and, if serving ends abnormally,
resolves the word it was serving `:unknown` and the rest `:skipped` as the
stack unwinds (`src/in-image.lisp:run-chain@18ce166`). `finish` resolves a
completion and releases its completion place, once, so that a cancellation and
a worker cannot both end one word; the state of each entry — queued, running,
cancelled, done — changes under the carrier's lock
(`src/in-image.lisp:finish@18ce166`). The endpoint's workers take chains from
its queue (`src/in-image.lisp:worker-loop@18ce166`) and replace themselves
when lost (`src/in-image.lisp:worker-main@18ce166`); `stop-endpoint` cancels
what is queued, stops the workers after their current chains, and leaves the
endpoint ready to start them again (`src/in-image.lisp:stop-endpoint@18ce166`).

### Changes to the protocol and endpoints

A completion now records its carrier, the word's deadline, and the carrier's
entry for it. A word's chain flag is set by the carrier. An endpoint has, beside
its table, a worker count, its queue and workers, and its record of replies,
kept under a lock of its own: `serve-word-once` serves a word as `serve-word`
does, but where its operation suppresses duplicates, records the word when it
starts and answers its duplicates from the record, as
VOX-DRAFT-foundation-log-D14 has it (`src/endpoint.lisp:serve-word-once@18ce166`). `authorize-cancellation` is a generic
function of the endpoint, beside `authorize`. `outcome-detail` gives the detail
of a word that ended without a failure code. `vox-timeout` and
`vox-remote-error` join the conditions, the latter carrying the completion, the
status, and the detail.

### Tests of the second part

The suite `in-image` has seven child suites, one to a file, every test run on
worker threads but the one of immediate mode, and every endpoint stopped when
its test ends, by the helper `with-test-endpoints`. Handlers are held at gates,
queues through which the test lets them pass or learns that they have started,
each wait bounded by seconds so that a failing test cannot hang; no test sleeps
but one, of retention, whose subject is the passing of time. `submitting`
tests the Plan's sketch on a worker, identifiers and default deadlines, remote
errors and the restarts offered by status and effect class, retries under the
word's identifier, `use-value` and `abort`, timeouts with `wait-again` and
`abort`, waits ending at the word's deadline, and words refused for a deadline
passed in the queue. `admission` tests the default capacities, a full carrier
timing out and queueing nothing, waiting for a place to open, a chain admitted
whole or not at all, the restarts of a submission, many more unawaited words
than places passing through in turn, and the chain limit. `chains` tests order,
flags, a failed or refused word ending its chain, and a chain refused at
receipt running no word. `cancellation` tests withdrawing a queued word, a
running or ended word kept, a cancelled word ending its chain, and an endpoint
declining a cancellation. `nesting` tests a handler calling its own endpoint, a
cycle between two endpoints, a call graph across three with calls in flight
together, deadlines and paths inherited, and a handler's wait ending at its own
deadline, each endpoint with one worker. `workers` tests a worker lost to a
storage condition and to a non-local exit, each replaced, two workers serving
at once, stopping an endpoint, and immediate mode. `duplicates` tests a
duplicate answered from the record, suppression only where promised, submitters
kept apart, a refused word not recorded, a duplicate of a running word and one
outwaiting its deadline, retention, and a retry that does not run the word
again. Among them, pinned to commit `18ce166`:
`test/test-admission.lisp:a-chain-is-admitted-whole-or-not-at-all@18ce166`,
`test/test-chains.lisp:a-chain-refused-at-receipt-runs-no-word@18ce166`,
`test/test-nesting.lisp:a-cycle-between-two-endpoints-does-not-deadlock@18ce166`,
`test/test-workers.lisp:a-lost-worker-ends-its-word-unknown-and-is-replaced@18ce166`,
and
`test/test-duplicates.lisp:a-duplicate-of-a-running-word-receives-its-outcome-when-it-ends@18ce166`.

### Verification of the second part

Run with the command above, from a clean cache of compiled files, at commit
`18ce166`: 152 tests,
545 checks, 100% pass, in under two seconds; the library and its tests compile
without warnings. The suite `in-image` passed 30 runs in one image, leaving no
thread but the main one, and 240 more in six images run at once. A first run
under load found one test reading a nested handler's call context before the
nested word had run; the test now awaits it. As a check of the tests
themselves, the suite was run in an image whose chains never skipped, whose
cancellation never withdrew a word, and whose endpoints suppressed no
duplicates: each change failed between 7 and 12 checks.

### Files of the second part

Table: Files added or changed in the second part of step 3, in commit `18ce166`.

| File | Action | Description |
|------|--------|-------------|
| `vox.asd` | Modified | The new source and test files |
| `src/package.lisp` | Modified | Exports the carriers', the submitting interface's, and the in-image carrier's names |
| `src/conditions.lisp` | Modified | `vox-timeout` and `vox-remote-error` |
| `src/protocol.lisp` | Modified | A completion's carrier, deadline, and entry; the chain flag set by the carrier |
| `src/endpoint.lisp` | Modified | Workers and the queue; the record of replies and `serve-word-once`; `authorize-cancellation`; `outcome-detail` |
| `src/carrier.lisp` | **New** | The carrier protocol, `vox-await`, `vox-resolved-p`, `vox-cancel`, and the restarts |
| `src/in-image.lisp` | **New** | The in-image carrier: admission, receipt, chains, workers, stopping, cancellation |
| `test/package.lisp` | Modified | The internals the new tests reach |
| `test/helpers.lisp` | Modified | The suites of the carrier; endpoints stopped after each test, gates, and waits for outcomes |
| `test/test-submitting.lisp` | **New** | Submitting, awaiting, remote errors, restarts, timeouts |
| `test/test-admission.lisp` | **New** | Places for words and completions, whole chains, timeouts |
| `test/test-chains.lisp` | **New** | Order, flags, chains ended, chains refused at receipt |
| `test/test-cancellation.lisp` | **New** | Withdrawing words, and who may |
| `test/test-nesting.lisp` | **New** | Inline calls, cycles, call graphs, inherited deadlines |
| `test/test-workers.lisp` | **New** | Lost workers and their replacements, shared workers, stopping, immediate mode |
| `test/test-duplicates.lisp` | **New** | Duplicate suppression |
| `doc/Log.Foundation.md` | Modified | This installment, the first part's pinned references, and five decisions |

## Update 2026-12-30 — Step 3, third part: the carrier conformance suite

The third part of step 3 makes the tests the second part wrote for the in-image
carrier into the carrier conformance suite of VOX-0002's "Testing every carrier
alike", written against the carrier's generic functions and run against every
carrier listed for it, so far the in-image carrier alone; adds what the Plan
asks of it that the second part had not tested, the authorization of
operations, sessions, objects, and buffers apart, and abandoned completions;
and, to make authorization by object possible, gives a call context the word as
the serving endpoint received it. It makes the decisions
VOX-DRAFT-foundation-log-D15 and VOX-DRAFT-foundation-log-D16. The
fault-injecting carrier is the fourth part.

### The suite and its definition

`test/helpers.lisp` lists the carriers in `*conformance-carriers*`
(`test/helpers.lisp:*conformance-carriers*@5f35a6c`), and the suite `carriers`
holds, for each, a suite `conformance-<carrier>` with one child
for each of the eight topics — `submitting`, `admission`, `chains`,
`cancellation`, `nesting`, `workers`, `authorization`, and `duplicates` — and
the in-image carrier's own suite, `in-image`. `def-conformance-test` and
`in-conformance-topic` define the tests, and `make-test-carrier` makes the
carrier under test, as VOX-DRAFT-foundation-log-D16 has it
(`test/helpers.lisp:def-conformance-test@5f35a6c`,
`test/helpers.lisp:make-test-carrier@5f35a6c`). The tests of the
second part's seven files are now conformance tests, the same tests with their
carriers made by `make-test-carrier`; a test that named the in-image carrier's
worker thread now asks only that a handler run on another thread than its
submitter's, or on the same thread as the handler that called it inline.
The in-image carrier's defaults, its named worker, two workers serving at once,
stopping an endpoint, and immediate mode moved to `test/test-in-image.lisp`.
`with-test-endpoints` takes a `:class`, for endpoints that specialize
`authorize` or `authorize-cancellation`.

### New conformance tests

`authorization` tests an operation authorized by its required token, a session
authorized by the endpoint whatever the operation, an account named in the
payload authorized under one authority and operation, and buffer references
authorized apart from the operation, each by an endpoint of its own class
deciding one of them; and that the word an authorization method reads is the
word as received, its payload and authority copies
(`test/test-authorization.lisp:an-object-a-word-names-is-authorized-apart-from-its-operation@5f35a6c`,
`test/test-authorization.lisp:the-word-authorized-is-the-word-as-received@5f35a6c`). `admission` adds
completions abandoned with `abort` from `vox-await`, ten of them through a
carrier of two places, each word running and ending as it would have
(`test/test-admission.lisp:abandoned-completions-hold-no-places@5f35a6c`).

### Changes to the carrier

`receive-chain` now makes, with `received-word`, the word as the serving
endpoint receives it, and the call context and `serve-word-once` are given it
in place of the submitter's word, as VOX-DRAFT-foundation-log-D15 has it
(`src/in-image.lisp:received-word@5f35a6c`,
`src/in-image.lisp:receive-chain@5f35a6c`).

### Verification of the third part

Run with the command above, from a clean cache of compiled files, at commit
`5f35a6c`: 159 tests,
of which 47 are conformance tests run against the in-image carrier, 575 checks,
100% pass; the library and its tests compile without warnings. The suite
`carriers` passed 240 runs in six images run at once, leaving no thread but the
main one in each. As a check of the definition, a second carrier was listed in
a scratch image — the in-image carrier with a `cancel-word` that never withdraws
a word — with its suites, and the conformance files loaded again: of its 133
checks, the 6 of the two tests of withdrawal failed, and the in-image carrier's
passed. As a check of the new test, an image whose call context held the
submitter's word failed it.

### Files of the third part

Table: Files added or changed in the third part of step 3, in commit `5f35a6c`.

| File | Action | Description |
|------|--------|-------------|
| `vox.asd` | Modified | The new test files |
| `src/in-image.lisp` | Modified | `received-word`; the received word in the call context and served |
| `src/protocol.lisp` | Modified | The call context's word documented as the word received |
| `test/helpers.lisp` | Modified | The suite `carriers`, the in-image carrier's conformance suites, `*conformance-carriers*`, `def-conformance-test`, `in-conformance-topic`, `make-test-carrier`, `make-test-endpoint` |
| `test/test-submitting.lisp` | Modified | Conformance tests; a handler on another thread |
| `test/test-admission.lisp` | Modified | Conformance tests; abandoned completions |
| `test/test-chains.lisp` | Modified | Conformance tests |
| `test/test-cancellation.lisp` | Modified | Conformance tests |
| `test/test-nesting.lisp` | Modified | Conformance tests; an inline call on its caller's thread |
| `test/test-workers.lisp` | Modified | Conformance tests of a lost worker; the rest moved |
| `test/test-duplicates.lisp` | Modified | Conformance tests |
| `test/test-authorization.lisp` | **New** | Authorization of operations, sessions, objects, and buffers, apart |
| `test/test-in-image.lisp` | **New** | The in-image carrier's own: defaults, named and parallel workers, stopping, immediate mode |
| `doc/Log.Foundation.md` | Modified | This installment, the second part's pinned references, and two decisions |

## Update 2026-12-30 — Step 3, fourth part: the fault-injecting carrier

The fourth part of step 3 builds the conformance suite's fault-injecting
carrier, and with it completes step 3 of VOX-0002's roadmap. It makes the
decisions VOX-DRAFT-foundation-log-D17 and VOX-DRAFT-foundation-log-D18, all
five of whose questions the steward answered before it began: the carrier's
place in the library, the condition for a word that cannot be taken, when a
word whose completion never arrives ends, what a peer's end does, and the
conformance suite run through the carrier injecting nothing. With it, every
status of VOX-D17 is reached through the carrier under test: success; `:failed`
and `:refused`, from handlers and from a word delayed past its deadline;
`:cancelled`, by cancellation and by a peer's end; `:skipped`, in chains; and
`:unknown`, from every kind of loss.

### `src/faults.lisp`

The class `fault-carrier` and `make-fault-carrier`, wrapping a carrier, with a
function giving each word's faults and a grace of one second by default
(`src/faults.lisp:fault-carrier@0c59a70`).
`vox-submit` signals `vox-unavailable` for a word refused admission or a
carrier whose peer has ended, with its restarts (`src/faults.lisp:signal-unavailable@0c59a70`);
otherwise it makes a completion and a record for each word, numbering it as its
submitter would and giving it a deadline as the carrier it wraps would
(`src/faults.lisp:submit-with-faults@0c59a70`). A word dropped ends `:unknown` at once; a word lost is
ended `:unknown` by a timer at its deadline and grace; a delayed word is
delivered by a courier thread unless it was cancelled or the peer ended
meanwhile (`src/faults.lisp:deliver-delayed@0c59a70`); and any other is forwarded on the submitting
thread (`src/faults.lisp:forward-records@0c59a70`), delivered twice if asked. Each completion is
delivered at once if it has arrived and no fault is asked of it, and otherwise
by a watcher thread that applies the faults of its completion and the deadline
and grace (`src/faults.lisp:watch-record@0c59a70`). `cancel-word` withdraws a word not yet delivered,
or asks the carrier it wraps to withdraw one delivered; `end-peer` ends the
peer as VOX-DRAFT-foundation-log-D17 has it
(`src/faults.lisp:cancel-word@0c59a70`, `src/faults.lisp:end-peer@0c59a70`). The state of each record — held,
delivered, lost, cancelled, ended — changes under the carrier's lock.
`vox-unavailable` joins the conditions.

### The suite

`*conformance-carriers*` lists a second carrier, `wrapped`: the in-image
carrier wrapped in a fault carrier injecting nothing, made by
`make-wrapped-carrier`, with its suites. A ninth topic, `faults`, in
`test/test-faults.lisp`, wraps the carrier under test in a fault carrier and
tests: a word lost before admission, and the restarts of `vox-unavailable`; a
word dropped in transit, never running, and the retries offered by effect
class; a word lost silently, ending at its deadline and grace; a completion
dropped after its word ran, no retry offered for an effecting word; a retry of
such a word whose operation suppresses duplicates, receiving the recorded
outcome without running it again; a completion lost silently; a completion
arriving after the deadline and grace, discarded; a word delivered twice,
running twice or once by its operation's promise; a completion delivered twice;
words and completions reordered, each reaching its own word; a word delayed
past its deadline, refused without running; a delayed completion received by
waiting again; a chain whose middle completion is lost, reporting what ran; a
word withdrawn before it is delivered; and a peer's end, cancelling what was
not delivered and leaving what was `:unknown`. Among them, pinned to commit
`0c59a70`:
`test/test-faults.lisp:a-retried-word-of-unknown-outcome-runs-once-where-duplicates-are-suppressed@0c59a70`,
`test/test-faults.lisp:a-word-lost-silently-ends-unknown-at-its-deadline@0c59a70`,
and
`test/test-faults.lisp:when-the-peer-ends-undelivered-words-are-cancelled-and-delivered-unknown@0c59a70`.

### Tidying

`admit-or-time-out`'s limit on its wait became the function `admission-limit`,
and lines past a hundred characters in the sources, the tests, and the
headers of four test files were wrapped.

### Verification of the fourth part

Run with the command above, from a clean cache of compiled files, at commit
`0c59a70`: 238 tests,
of which 63 are conformance tests run against each of the two carriers, 802
checks, 100% pass, in about four seconds, most of it the timeouts and
deadlines the tests wait out; the library and its tests compile without
warnings. The suite `carriers` passed 240 runs in six images run at once,
leaving no thread but the main one once the graces of the last runs had passed.
As a check of the tests, an image whose fault carrier ended every word of a
peer's end `:unknown` failed the tests of the peer's end and of withdrawal
before delivery, and one whose endpoints suppressed no duplicates failed the
tests of the retried word of unknown outcome and of the word delivered twice.

### Files of the fourth part

Table: Files added or changed in the fourth part of step 3, in commit `0c59a70`.

| File | Action | Description |
|------|--------|-------------|
| `vox.asd` | Modified | The new source and test files |
| `src/package.lisp` | Modified | Exports the fault-injecting carrier's names and `vox-unavailable` |
| `src/conditions.lisp` | Modified | `vox-unavailable` |
| `src/faults.lisp` | **New** | The fault-injecting carrier and `end-peer` |
| `src/in-image.lisp` | Modified | `admission-limit` |
| `src/endpoint.lisp`, `src/protocol.lisp` | Modified | Lines wrapped |
| `test/helpers.lisp` | Modified | The carrier `wrapped` and its suites; the topic `faults`; descriptions wrapped |
| `test/test-faults.lisp` | **New** | Faults injected around the carrier under test |
| `test/test-admission.lisp`, `test/test-cancellation.lisp`, `test/test-duplicates.lisp`, `test/test-submitting.lisp`, `test/test-serving.lisp` | Modified | Headers and lines wrapped |
| `doc/Log.Foundation.md` | Modified | This installment, the third part's pinned references, and two decisions |

## Update 2026-12-31 — Step 4: the effects executor

Step 4 builds VOX-D16's worked effects executor, the last step before Seed may
rely on Vox: VOX-0002's roadmap asks that steps 1 to 4 be done and the suite
pass with faults injected, and both now hold. It makes the decision
VOX-DRAFT-foundation-log-D19, whose four questions the steward answered before
it began, and exports `retry-allowed-p` from `vox`, so that the executor's
report can say which effects may be retried without reaching into the library.

### `src/examples/effects.lisp`

The system `vox/examples` and the package `vox.effects`. `with-transaction`
runs an act phase with a fresh queue, snapshotting a place holding the branch's
state, and on its return submits the queue as one chain through `commit`; on
its unwinding it discards the queue and restores the place; within another
transaction it joins it. `queue-effect` refuses an effect outside an act phase
or for another carrier, and checks and copies the payload. `commit` awaits each
completion within its deadline and makes a `commit-report` of one
`effect-outcome` for each effect, whose status is read from its completion as it
stands; `report-applied`, `report-ended-by`, `report-skipped`,
`report-outstanding`, `report-unsubmitted`, and `report-complete-p` read the
report, and `effect-retry-allowed-p` says whether an effect may be retried.

The worked example follows. `make-notes-services` makes an endpoint serving
`:store`, effecting and suppressing duplicates; `:index`, idempotent; and
`:notify`, effecting, each with a payload's shape, keeping what each has done,
and any of them made to fail as a service that is down. `notes-branch`, the
test double of a Seed branch, holds a plist of state, as `of-state` is;
`post-note` adds a note in an act phase that queues its three effects, fails on
an empty note, and reconciles from the report by recording the operations not
known to have been applied.

### Tests

The suite `effects`, in `test/test-effects.lisp`, runs the executor through an
in-image carrier, wrapped in a fault carrier where a test injects faults. It
tests: effects running only once the act phase returns; a note posted, its
effects reported applied; a failed act phase restoring the state and running no
effect; effects refused outside an act phase, for another carrier, or with a
payload outside Datum, the last two failing the act phase; a payload copied when
queued; an empty transaction; a transaction within another joining it, and
failing alone. Then VOX-D16's demonstration: a chain whose third effect,
`:notify`, fails after `:store` and `:index` took effect — the report, the
services' records, the branch keeping its note and recording `:notify`
unapplied, and no retry offered for the effecting word; an idempotent `:index`
failing, `:notify` skipped, and a retry applying the index once its service is
up; the store's completion lost after it ran, its outcome unknown while the
effects after it ran, and a retry receiving the recorded outcome without storing
the note twice; an effect whose wait ended reported outstanding, and complete
once its completion arrived; and a chain the carrier could not take, abandoned,
every effect unsubmitted and recorded unapplied.

### Verification of step 4

Run with the command above, from a clean cache of compiled files: 252 tests,
862 checks, 100% pass; the library, the example, and the tests compile without
warnings. The suites `effects` and `carriers` passed 180 runs together in six
images run at once, leaving no thread but the main one once the graces of the
last runs had passed. As a check of the tests, an image whose `queue-effect` did
not copy the payload failed the test of copying, and one whose commit did not
await its completions failed nine of the fourteen tests.

### Files of step 4

Table: Files added or changed in step 4, to be committed by the steward.

| File | Action | Description |
|------|--------|-------------|
| `vox.asd` | Modified | The system `vox/examples`; the test system depends on it and loads the new test file |
| `src/package.lisp` | Modified | Exports `retry-allowed-p` |
| `src/examples/effects.lisp` | **New** | The effects executor, its reports, and the worked example of a branch of notes |
| `test/package.lisp` | Modified | Uses `vox.effects` |
| `test/helpers.lisp` | Modified | The suite `effects` |
| `test/test-effects.lisp` | **New** | The executor and VOX-D16's demonstration |
| `doc/Log.Foundation.md` | Modified | This installment, step 3's last pinned references, and one decision |
