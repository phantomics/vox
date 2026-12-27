# Brief: an independent critique of the Vox model

## The task

Write a Compass critique — an `Eval` with `subtype: critique` — of the Vox
model, as the Vox repository's accepted documents describe and plan it. Find
its weak points: where its reasoning fails, where its design will break, where
better alternatives exist, and what it has not considered. Ground every
objection in evidence.

You are asked to criticize the model independently. The target documents were
written by the steward with an LLM assistant, in a design discussion you do
not have and should not seek. Form your own view from the documents, the
sources they cite, and whatever else you find; do not assume their claims are
correct because they are written down.

## The target

The Vox repository, `~/src/lisp/vox`, at commit
`bcf28afc23cd7ffd3c49aa67b4901639ceebb3c0` (`bcf28af`, "assign
doc/Plan.Foundation"). Read the documents as they are at that commit; if the
working tree has moved on, use `git show bcf28af:<path>`.

- **VOX-0001**, `doc/Survey.Vox.md` — *Vox: Channel Programs and Data Exchange
  Between Lisp Images*, Survey, Accepted. The model: Vox words after IBM's
  channel command words, the payload profiles, the canonical encoding, the
  relations to SpecOps, Impulse, and Seed, carriers, completions, and security.
  Its open questions are `VOX-O1` to `VOX-O19`; eight carry resolutions
  pointing to the Plan.
- **VOX-0002**, `doc/Plan.Foundation.md` — *Vox Foundation Plan*, Plan,
  Accepted. Its decisions `VOX-D1` to `VOX-D16` and open questions `VOX-O20`
  to `VOX-O24`.

**Scope:** the model as VOX-0001 describes it, and VOX-0002's accepted
decisions. The Psyche architecture record's own Vox model (below) is context
and evidence, not a target; where a finding would bear on it, say so in the
Synthesis.

## The steward's rationale

The steward's case for the model, as he wrote it, is below. A finding's
`**Rationale:**` must state the target's own case fairly — this, and the
decision record that made the choice — before its `**Objection:**`.

> The statuses are in place and the assignment is done for the two existing
> documents. At this point, could it make sense to plan an Eval.Critique of the
> Vox model as outlined? It could be useful to scrutinize the proposed model
> and consider all of its possible weak points. To summarize my rationale for
> the Vox model: I chose the IBM CCW pattern because it was designed as an
> autonomous I/O framework for a computer system designed to offer high
> throughput with the best possible reliability and availability. CCWs
> implement the kind of declarative programming that makes Lisp powerful as a
> communications protocol, so I concluded that a Lisp-based adaptation of the
> model would be a natural fit. Vox's eventual goal is to serve as a utility
> within the Psyche computer architecture, a next-generation Lisp machine
> designed to offer security and efficiency through hardware-involved
> correctness. The Vox words serve this model by allowing multiple Lisp images
> running on this system to exchange typed Lisp data in a regular format. This
> also serves to elide translation barriers within the system. Conventional
> distributed application systems involve much serialization between modules
> using JSON, CSV, protocol buffers and more transported over TCP/IP. Psyche's
> system would replace all these serialization schemes with a single format
> and protocol that preserves types in transit. There is a translation
> barrier, so to speak, between internal Lisp image data and Vox (the format on
> the wire is not the same as the format of heap data) but the translation is
> deterministic and works the same way for all Lisp data compared to
> conventions like designing bespoke JSON formats for every API connecting
> modules in a conventional cloud application. What would make Vox work for
> Psyche would also make it an asset to Seed, for use as an interchange format
> between images before this faculty is supported by specialized hardware.
> Even if Psyche never materializes Vox's design goal of supporting a tagged
> capability architecture as its typed transport layer would contribute to its
> robustness for use with Seed on commodity systems. Taking this into
> consideration, how would you criticize the Vox model? Am I approaching this
> task of designing a Lisp-based typed communication protocol with any
> significant blind spots that you can see? I understand that, driven by the
> need to further scale compute services, hardware vendors and cloud providers
> are starting to gradually rediscover the declarative I/O principles that IBM
> codified in the 60s and 70s. Am I anticipating the direction of the
> industry? Are there any possible pitfalls I should watch out for?

The critique should answer those questions: the model's weak points, its
blind spots, whether it anticipates the industry's direction, and the
pitfalls to watch for.

## Context you may read

- The repository's `AGENTS.md`, which describes the project and its
  documentation standard.
- The documents the targets cite, in the federated repositories listed in
  `compass.sexp` (`../seed`, `../specops`, `../origin`, `../stacks`,
  `../compass`). Read them with the `compass` command's `--root` option, or
  directly. The most relevant are SEED-0009, SEED-0026, SPECOPS-0007,
  SPECOPS-0010, SPECOPS-0012, SPECOPS-0013, SPECOPS-0016, ORIGIN-0006, and
  ORIGIN-0008.
- The Psyche design records the targets cite as external sources:
  `~/src/chat/PsycheArchitecture.md` (especially §1.2, §1.3, §2.3, §3.2, §5,
  §7.7, §8.7–§8.9, §11, and its decisions register, §14),
  `~/src/chat/PsycheOS.md`, and `~/src/chat/PsycheStrategy.md`. These lie
  outside the repository; your harness may ask permission to read them.
- Any external source you find. Verify it before relying on it (below).

## How to write it

Use the `compass-author` skill: it carries the critique's shape and the rules.
In brief:

- **File and identifier:** `doc/Eval.Critique.Model.md`, with the provisional
  identifier `VOX-DRAFT-critique-model` (confirm it is free with
  `compass show VOX-DRAFT-critique-model`, which should exit 1), `genre: Eval`,
  `subtype: critique`, `scope: project`, `project: Vox`, `status: Draft`, and
  `relates-to` listing VOX-0001 and VOX-0002.
- **Provenance:** set `provenance:` with your assistant's name, and a
  `session:` naming this critique.
- **Shape:** Method, The Shared Scenario, The Rubric, Findings, optionally What
  Held Up, and Synthesis.
  - **Method:** pin the target (the two documents at `bcf28af`); declare your
    stance; state your independence honestly — you had no part in the design
    discussion, and whether you share a model with the assistant that
    co-wrote the targets; state the evidence standard; and name what you left
    unexamined.
  - **The Shared Scenario and The Rubric** are yours to choose.
  - **Findings:** one open-question record per finding, most severe first,
    `### VOX-DRAFT-critique-model-O<n> — <title>`, mirrored into
    `open-questions:`, each with `**Rationale:**` (the target's case, citing
    the decision or section that made the choice — read it first with
    `compass show`), `**Objection:**`, `**Evidence:**`, `**Severity:**`
    (`high`, `medium`, or `low`), and optionally `**Seed:**`.
  - **Synthesis:** themes by severity, seeds for later Surveys or Plans, and
    what the critique did not examine.
- **Never** write a `**Resolution:**`, set an authoritative status, or set
  `approved-by`. Disposing of findings is the steward's act.

## The evidence standard

- Every `**Evidence:**` names something checkable: a Compass identifier and
  section, a pinned code reference, or a `cites:` title, then how it supports
  the objection.
- **Verify every external source before citing it.** Fetch it and confirm that
  it says what you claim, and give a precise locator in `cites` (section,
  function, clause). Do not cite from memory alone.
- An objection you cannot ground in verified evidence is not a finding: record
  it in the Synthesis as a seed, saying what evidence would settle it.

## Constraints

- **Write only `doc/Eval.Critique.Model.md`,** and `doc/INDEX.md` if one exists
  (regenerate it with `compass index`; do not create one). Do not edit the
  targets, the ledger (`doc/REGISTRY.sexp`), or any other repository. If you
  find a fault in a target that is not a weakness of the model — a typo, a
  broken reference — report it to the steward rather than fixing it.
- `compass check` currently reports three `ref/short-record` warnings in the
  targets (bare `O20` and `O24` referring to the architecture record's open
  questions). They are known and are the steward's to fix; leave them.
- Run `compass check --federation` before finishing, and fix every error in
  your file.
- Do not commit; the steward commits.
- The `compass` command is `~/src/lisp/compass/bin/compass`; it is not on the
  `PATH`.
