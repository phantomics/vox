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
step 2, Datum in the image, and VOX-DRAFT-foundation-log-D6 to
VOX-DRAFT-foundation-log-D9 in the first part of step 3, the protocol and
endpoints, where VOX-0002 left a choice open or a reading to settle.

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
- **Commit-pinned references for the first part of step 3.** Its installment
  names files and functions; references pinned to the commit that holds it are
  added once the steward has made it.
- **The rest of step 3:** the in-image carrier, with admission, workers and
  their supervisor, chains, cancellation, deadlines given by default, nested
  calls, immediate mode, and the record of identifiers that suppresses
  duplicates (VOX-DRAFT-foundation-log-D7); then the carrier conformance suite,
  and its fault-injecting carrier. The carrier's part records the agreed
  reading of VOX-D7 and VOX-D9: a worker resolves the completion object the
  submitter holds directly, and the completion queue is the count of places
  reserved for completions, revisited if testing finds a fault in it.
- **Step 4** of VOX-0002's roadmap: the effects executor.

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
alternative without handling conditions. `shape-accepts-descriptors-p` says
whether a shape names `:descriptor`, which decides how a payload's unresolved
symbols cross.

### `src/protocol.lisp`

The vocabularies decided by VOX-D8, VOX-D17, and VOX-D18 —
`*terminal-statuses*`, `*failure-codes*`, `*effect-classes*` — and the defaults
of VOX-DRAFT-foundation-log-D7, `*default-deadline*` and
`*identifier-retention*`. Deadlines are made by `deadline-after` and tested by
`deadline-passed-p`. A `word` holds its identifier, assigned when it is
submitted, its operation, a keyword, its payload, buffer references, deadline,
authority, and flags, and prints as a plist within bounds of length and depth,
so that a payload not yet checked, even a circular one, can be printed. A
`completion` holds the word, the status, the result, the effect class, and the
detail, with a lock and condition variable; `resolve-completion` resolves it
once and wakes its waiters, and returns false to any later writer, so that a
cancellation and a worker finishing cannot both resolve one word. A
`call-context` holds the submitting endpoint, the authority, the deadline, the
endpoints the call has passed through, and the word, and `vox-context` returns
the one bound while a handler runs.

### `src/endpoint.lisp`

An `endpoint` holds its name, a keyword, its registry and profile, its
operation table, its latest failures, and the counter that numbers the words it
submits. The table is a list replaced under a lock, never altered, so that
workers read it without one, as a registry is read. `make-operation` checks
every declaration — the effect class, the shapes, the required authority, and
duplicate suppression, which only an effecting operation may declare — and
`define-operation` installs the operation it makes, replacing one of the same
name. Every endpoint serves `:describe` from the start, a safe operation that
may be neither redefined nor removed, and which declares its own result's
shape; it returns the endpoint's name and each operation's declarations in
order of name, omitting those not declared.

`authorize`, `disclose-failure`, and `note-failure` are generic functions an
endpoint may specialize on its own class, with the defaults of
VOX-DRAFT-foundation-log-D8 and VOX-DRAFT-foundation-log-D9. The serving path
is two functions, which every carrier will call: `receive-payload`, on the
submitting thread, and `serve-word`, when the word starts, which returns the
status, the result, the detail, and the effect class, for the carrier to
resolve the completion with. An error the handler signals is caught with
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
shape; and a condition that is not an error passing through.

### Verification of the first part

Run with the command above, from a clean cache of compiled files: 107 tests,
429 checks, 100% pass; the library and its tests compile without warnings. As a
check of the tests themselves, the suite `protocol` was run once in an image in
which the default `authorize` granted everything, plist shapes matched
anything, and `:boolean` was not a type: 21 of its checks failed.

### Files of the first part

Table: Files added or changed in the first part of step 3, to be committed by the steward.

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
