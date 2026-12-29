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
---

# Vox Foundation: Development Log

This document chronicles the implementation of the Vox Foundation Plan
([VOX-0002](Plan.Foundation.md)), one roadmap step at a time, with what each
step built, the choices it made that the Plan left open, and how it was
verified. The first installment records step 1, the scaffold of the systems
and their tests; later steps are appended as dated updates.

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

Step 1 makes no decision beyond those of VOX-0002. It follows VOX-D2 as
amended: the test system is the secondary system `vox/test`, the test package
is `vox-tests`, after Square's naming, and `vox` depends on bordeaux-threads
and lparallel from the start, so that the dependencies are loaded and their
behaviour tested before the carrier is written on them.

## Implementation

### `vox.asd`

Defines the two systems. `vox` reads its sources from `src/`, serially, and
depends on bordeaux-threads and lparallel; its `test-op` runs `vox/test`'s.
`vox/test` depends on `vox`, FiveAM, and `hamcrest/fiveam`, loads its files
from `test/` in Square's order — package, helpers, then the test files — and
its `test-op` calls the runner `run-all-tests`. Both carry version 0.0.1.

### `src/package.lisp`

Defines the package `vox`, which uses only `cl` and exports nothing yet. Step
2 adds Datum's names to it, and `src/conditions.lisp` and `src/datum.lisp`
beside it, as the Plan's table of files has them.

### `test/package.lisp` and `test/helpers.lisp`

The package `vox-tests` uses `cl` and `vox`, imports FiveAM's operators and
cl-hamcrest's `assert-that` explicitly, and exports only the runners
`run-all-tests` and `run-suite`. The helpers define the root suite `vox` and
its first child, `systems`, and the two runners in Square's form — run, explain,
and return the status — with `run-all-tests` taking `:skip-slow`, which runs
the suites listed as fast. No suite is slow yet.

### `test/test-systems.lisp`

Four tests pin what VOX-D2 adopts. bordeaux-threads's `bt2` package is
present, with the threads, locks, and condition variables the carriers need,
which an older bordeaux-threads, before version 0.9, would lack. An unbounded
lparallel queue gives its items back in order; accepts a thousand pushes
without being full, so that a carrier's bound is Vox's own admission count,
not the queue's; and, empty, returns from a timed pop at its timeout with no
item, which is how a worker waiting for words will notice a deadline or a stop.
These are tests of a dependency's behaviour, kept so that an upgrade that
changed it would be caught before the carrier is.

## Verification

Run from the repository's root, with Quicklisp loaded:

```text
sbcl --non-interactive --eval '(asdf:load-asd (truename "vox.asd"))' \
     --eval '(ql:quickload :vox/test)' --eval '(asdf:test-system :vox)'
```

Result on SBCL 2.3.4, with bordeaux-threads 0.9.1, lparallel 2.8.4, FiveAM from
Quicklisp's 2023-06-18 dist, and the phantomics cl-hamcrest fork at commit
`72aa9de`: 4 tests, 13 checks, 100% pass. The systems compile without warnings
when loaded afresh. `(vox-tests:run-suite :systems)` runs the one child suite.

## Files

Table: Files added in step 1, to be committed by the steward.

| File | Action | Description |
|------|--------|-------------|
| `vox.asd` | **New** | The systems `vox` and `vox/test` |
| `src/package.lisp` | **New** | The package `vox` |
| `test/package.lisp` | **New** | The test package `vox-tests` |
| `test/helpers.lisp` | **New** | The suite hierarchy and the runners |
| `test/test-systems.lisp` | **New** | Tests of the dependencies VOX-D2 adopts |
| `doc/Log.Foundation.md` | **New** | This Log |

## Outstanding Work

- **Commit-pinned references.** Code references in this Log are to be pinned
  to the commit that holds each step; step 1's are added once the steward has
  committed it.
- **Finding the system.** ASDF finds `vox` only when `vox.asd` is loaded by
  path, as the verification above does, until the repository is linked into
  Quicklisp's `local-projects`, as SpecOps, Origin, and Seed are.
- **Steps 2 to 4** of VOX-0002's roadmap: Datum within the image, the in-image
  carrier, and the effects executor.
