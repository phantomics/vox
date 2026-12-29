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
behaviour tested before the carrier is written on them. The decisions below
were made in step 2, Datum in the image, where VOX-0002 left a choice open or
a reading to settle.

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

- **Commit-pinned references for step 2.** The installment below names files
  and functions; references pinned to the commit that holds step 2 are added
  once the steward has made it.
- **Finding the system.** ASDF finds `vox` only when `vox.asd` is loaded by
  path, as the verification above does, until the repository is linked into
  Quicklisp's `local-projects`, as SpecOps, Origin, and Seed are.
- **VOX-O20.** Complex numbers and arrays that are not simple have an interim
  answer only (VOX-DRAFT-foundation-log-D1).
- **The stand-in count of octets** is replaced by the Spec's encoding at step 5
  (VOX-DRAFT-foundation-log-D2).
- **A canonical NaN on implementations other than SBCL** waits on the codec's
  step (VOX-DRAFT-foundation-log-D5).
- **Steps 3 and 4** of VOX-0002's roadmap: the in-image carrier and the effects
  executor.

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
or circular.

### `src/datum.lisp`

A `profile` holds a name and the six limits of VOX-D11, whose defaults are its
slots' initforms; `*datum-profile*` is the Datum profile, and `tighten-profile`
returns one of the same name with limits lowered, and refuses to raise one. A
`registry` holds the names of its packages, as `register-package` finds them,
so that a package registered by a nickname is held by its name; the list is
replaced, never altered, so a walk reads it without a lock. A
`symbol-descriptor` is a structure of two simple strings, the names of a
package and a symbol; `resolve-symbol` resolves names without interning, as
VOX-D5 has it.

One walk serves `check-datum` and `copy-datum`. It dispatches on the kind of
each value and refuses all others; it walks a list's conses iteratively, so
that a long list does not deepen the stack, and keeps the conses and vectors on
the path from the root in a table, so that a cycle is refused where it closes
while structure reached twice is walked, and copied, once for each occurrence.
Each value is charged against the limits on values and octets as it is met,
under VOX-DRAFT-foundation-log-D2, so that a refusal comes before the walk
has done more than the limits allow. A string's characters are checked as
Unicode scalar values as they are copied into a simple string; a NaN is copied
as the canonical one, under VOX-DRAFT-foundation-log-D5; symbols and
descriptors cross under the registry, under VOX-DRAFT-foundation-log-D3 and
VOX-DRAFT-foundation-log-D4. `datum-equal` is VOX-D22's equality, by kind,
with a symbol equal to its descriptor and every NaN of a format one value.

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
interface and run on SBCL only.

### Verification of step 2

Run with the command above, from a clean cache of compiled files: 55 tests,
195 checks, 100% pass, in 0.06 seconds of running; the library compiles
without warnings. A test first written with a function as an expected value
failed, because cl-hamcrest's `has-accessors` takes a function given as an
expected value for a matcher; that test compares the value with `eq` instead.

### Files of step 2

Table: Files added or changed in step 2, to be committed by the steward.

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
