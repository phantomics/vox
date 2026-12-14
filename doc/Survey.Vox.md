---
id:            VOX-DRAFT-vox
title:         "Vox: Declarative Work and Data Exchange Between Lisp Images"
genre:         Survey
scope:         project
project:       Vox
language:      en
status:        Draft
provenance:
  assistant:   claude-opus-5-5
  session:     Psyche architecture discussion, Vox payload profiles and pre-hardware design
relates-to:
  - SEED-0009
  - ORIGIN-0006
  - ORIGIN-0008
  - SPECOPS-0001
  - SPECOPS-0006
  - SPECOPS-0007
  - STACKS-DRAFT-stacks
open-questions:
  - VOX-DRAFT-vox-O1
  - VOX-DRAFT-vox-O2
  - VOX-DRAFT-vox-O3
  - VOX-DRAFT-vox-O4
  - VOX-DRAFT-vox-O5
  - VOX-DRAFT-vox-O6
  - VOX-DRAFT-vox-O7
  - VOX-DRAFT-vox-O8
  - VOX-DRAFT-vox-O9
  - VOX-DRAFT-vox-O10
  - VOX-DRAFT-vox-O11
  - VOX-DRAFT-vox-O12
cites:
  - title:    The Psyche Architecture — A Hardware Design Record for a Tagged Lisp Computing System
    locator:  ~/src/chat/PsycheArchitecture.md, §1.2, §3.2, §3.5, §4.2, §4.4, §5, §8.7, §8.8, §8.9, §11; D27, D28, D29, D37; O24, O25
    external: true
  - title:    The Psyche Operating System (name pending)
    locator:  ~/src/chat/PsycheOS.md, §4, §7.1, §7.12
    external: true
  - title:    "Concise Binary Object Representation (CBOR), RFC 8949"
    locator:  "§3.4 tags and the tag registry; §4.2 deterministically encoded CBOR"
    external: true
  - title:    Erlang External Term Format
    locator:  erlang.org documentation, the external term format; the atom table
    external: true
  - title:    MessagePack specification
    locator:  msgpack.org, extension types
    external: true
  - title:    Protocol Buffers, Cap'n Proto, and FlatBuffers
    locator:  project documentation; schema-driven and zero-copy encodings
    external: true
  - title:    "Transit, Fressian, and EDN (Clojure)"
    locator:  project documentation; language-native interchange with extensible tags
    external: true
  - title:    cl-conspack and cl-store (Common Lisp)
    locator:  project documentation
    external: true
  - title:    Java Object Serialization and Python pickle
    locator:  language documentation; serialization filters; known deserialization vulnerabilities
    external: true
  - title:    D-Bus wire format and 9P
    locator:  "D-Bus specification, type signatures; Plan 9 9P, msize-bounded messages"
    external: true
  - title:    NVMe submission and completion queues, Linux io_uring, and IBM QDIO
    locator:  NVM Express base specification; io_uring documentation; z/Architecture QDIO
    external: true
---

# Vox: Survey

Vox — Votive Object eXchange — is the declarative work-and-data exchange of
the Psyche design program. In the Psyche architecture record (cited, §5) a
**Vox word** is a first-class, tagged Lisp object that describes work over
data — what to do, to which buffers, with what completion — and the Vox fabric
carries tagged data between images and nodes without the decomposition and
recomposition that serialization imposes on stock systems. This Survey asks
how Vox should be built **now**, as a Common Lisp system exchanging work and
data between Lisp images on commodity hardware, years before any Psyche
hardware exists, so that it serves the projects that need it today and becomes
the software reference the hardware is later built against. It assumes the
architecture record's Vox model, Origin's Impulse control vocabulary
([ORIGIN-0006](../../origin/doc/Log.ImpulseI.md),
[ORIGIN-0008](../../origin/doc/Log.ImpulseII.md)), SpecOps's binary manifests
([SPECOPS-0007](../../specops/doc/Ref.Manifest.md)), and Seed's branch system
([SEED-0009](../../seed/doc/Survey.Branches.md)), which is its first
consumer. A Survey is exploratory and non-normative: it records the territory
and its open questions, and leaves the decisions to a Plan.

## Motivation

**Seed's branches need to reach beyond one image.** Seed's branch system
receives input, normalizes it through adapter stages into a plist, and hands it
to a handler; its `grow` function already has the shape of a remote call,
`(grow system branch session input)`, but is a local function call
(SEED-0009). The Survey of branches names the directions that cross
image boundaries — cross-instance contact, network-transparent `grow`, an event
log of normalized input, and a transaction stage — and its open question
SEED-0009-O5 asks what minimum additions remote dispatch needs:
serialization, authentication, error handling, and timeouts. Those are Vox's
responsibilities. Seed is therefore Vox's immediate consumer, followed by
Origin, whose Impulse vocabulary needs an envelope and carriers beyond its Unix
sockets, and Stacks, whose catalogs will be served to several images from one
service. Classic may follow.

**Serialization is the redundant mechanism to derive.** The architecture
record's method of centrifugal derivation identifies functions reimplemented
across many applications as belonging in shared infrastructure (cited, §1.3),
and serialization is its own example: every system boundary on stock hardware
reimplements encoding, decoding, and type validation, and each is a fracture
point where formats drift and hostile input enters (cited, §1.2). Vox derives
that function once, for every Lisp image in the program.

**The software Vox is the hardware's reference.** The architecture record
stages Vox software-first — an abstract CLOS protocol, then queues within one
process, then shared memory between processes with a binary word format, then
a simulator of the Vox controller — and calls the binary format "the hardware
specification" and its test suite "the hardware's golden reference" (cited,
§11). A Vox built now, with the record's vocabulary and constraints, is that
first stage.

## Why the substrate fits

- **Vox words are data.** A Vox word is a Lisp object that functions and
  macros construct, the debugger inspects before submission, and a test can
  compare — the property that makes the Vox model "more Lispy" than
  register-poking I/O (cited, §5).
- **SpecOps declares binary layouts.** SpecOps's `defmanifest` declares binary
  records — integer and IEEE-float fields, LEB128 integers, fields chosen by
  `:case` on an earlier field, sub-manifests and repeats, length, count, and
  checksum slots — and generates code to marshal and unmarshal them
  (SPECOPS-0007). Vox's fixed structures are records of exactly this kind.
- **CLOS fits the open parts.** Carriers, endpoints, decoders for the Instances
  profile, and completion handling are extensible families, expressed as
  protocol classes with generic functions.
- **Impulse already holds the line.** Impulse's codec reads untrusted data with
  evaluation disabled, a hardened readtable, a validating walk over a closed
  grammar, keyword-only symbols, and bounded, length-prefixed frames
  (ORIGIN-0006, ORIGIN-D31, ORIGIN-D32). Vox inherits that discipline rather
  than inventing its own.

## Ontology sketch

The vocabulary below is provisional; a Plan or Glossary would fix it.

Table: Provisional Vox vocabulary.

| Term | Meaning |
|---|---|
| Vox word | A descriptor of work: an operation, references to buffers or objects, shape and element type where relevant, scalar parameters, a payload, and a completion target |
| Payload | Lisp values carried inline in a word or its completion, encoded under a payload profile |
| Payload profile | A named boundary on what values may cross: Datum, Arrays, Instances, or never |
| Exchange buffer | A flat region named by reference in a word, holding bulk data that is not serialized |
| Completion | The record of a word's outcome: status, result payload, and error detail |
| Queue pair | A submission queue and a completion queue between two endpoints, after NVMe and io_uring |
| Endpoint | A party to exchange — an image, a service, or later a Vox controller |
| Carrier | The transport beneath Vox: in-process queues, shared memory, a socket, or later the Vox fabric |
| Envelope | Vox's framing around a payload: routing, identity, payload profile, and completion target |
| Route | How a word reaches the endpoint that serves it, independent of where that endpoint is |
| Decoder | A function a receiving image registers to reconstruct one class's instances under the Instances profile |

## The three things Vox carries

The architecture record distinguishes three things that travel under Vox's
name (cited, §5), and keeping them apart is the first design rule:

1. **The Vox word** — small, structured, and always encoded. Its fixed fields
   are a SpecOps manifest.
2. **Bulk data by reference** — exchange buffers the word names. On Psyche
   these are flat, typeless pages handed between endpoints with ownership
   transferred; here they are regions of shared memory. They are never
   serialized: the data stays where it is, and the word says what to do with
   it (cited, D27). This is how large arrays should move between images on one
   host.
3. **Values carried inline** — the payload. This is the only part that needs a
   value encoding, and it is bounded by the payload profiles.

## Payload profiles

Profiles are nested: each includes the one before. An endpoint declares which
profiles it accepts, and a payload names the profile it uses.

Table: Vox payload profiles, from the architecture record (§5).

| Profile | Contents | Status |
|---|---|---|
| **Datum** | Numbers (integers of any size, ratios, floats), characters, strings, keywords and symbols of registered packages, `T` and `NIL`, proper lists, general vectors. Trees only: no shared structure, no cycles. Bounded depth, length, and total size | First. Carries Seed's normalized plists and Impulse's requests |
| **Arrays** | Datum, plus specialized arrays carried as raw blocks after a typed header of element type, rank, and dimensions | Early. The principal case of data passing between images |
| **Instances** | Class instances as class name, version, and slot values, reconstructed only by a decoder the receiving image has registered for that class | A defined extension, off unless enabled |
| **Never** | Functions, closures, streams, and anything local to one image: class identifiers, raw addresses, locks | Excluded permanently |

**Datum** is deterministic and constructs nothing but data, so a payload
cannot execute code. Impulse's wire grammar — keywords, `T` and `NIL`, strings,
characters, real numbers, and proper lists (ORIGIN-0006) — is a strict subset
of it, so every Impulse request is already a Datum payload. Seed's normalized
input is a plist, so a branch's input crosses unchanged, and the
`adapt-from-remote` stage the branches Survey sketches reduces to validating a
payload that is already Lisp data.

**Arrays** matter because specialized arrays are where the volume is — an
`(unsigned-byte 8)` buffer, a `double-float` matrix — and printing them as text
is slow, large, and in the case of floats delicate. A typed header followed by
the raw elements is exact and compact, and its header mirrors the Stretch-tag
array header of the Psyche CPU (cited, §3.2). Within one host, an array large
enough to matter should travel as an exchange buffer instead (above).

**Instances** follow the architecture record's rule that class identity crosses
image boundaries by name, never by an image-local class identifier (cited,
§3.5). Reconstruction runs only through decoders the receiving image has
registered — never through an implicit `make-instance` — because
reconstructing an object runs initialization methods, and letting a sender
choose which methods run on the receiver is the structure of the
insecure-deserialization flaws of Java serialization and Python pickle. Two
images rarely agree exactly on a class's definition, so the profile also needs
an explicit versioning rule (VOX-DRAFT-vox-O4).

**Symbols** are the hardest detail. Interning arbitrary incoming symbols lets a
sender create packages and fill the symbol table — Erlang's atom table, which
is never garbage-collected, is the cautionary precedent. Impulse resolves this
with keyword-only symbols, down-converting others on send (ORIGIN-D31). Vox's
Datum extends that only slightly: keywords and symbols of registered packages
resolve; any other symbol arrives as an explicit descriptor of package name and
symbol name, never interned automatically (VOX-DRAFT-vox-O3).

## The encoding

The encoding is **binary and canonical**, as the architecture record now
specifies (cited, §5):

- **Type codes come from Psyche's tag vocabulary.** The record's 8-bit tag is
  structured by its upper nibble — heap-reference types, immediates and system
  types, and instance headers — with a 4-bit subtype under each (cited, §3.2).
  Vox's type codes are drawn from the universal part of that vocabulary, so the
  software format speaks the hardware's language. The record fixes the
  structure, not the byte values, so the assignment of codes is open
  (VOX-DRAFT-vox-O1).
- **Lengths and integers use LEB128,** which SpecOps already supports as a
  field type.
- **Floats are bit-exact.** Single and double floats are written as their IEEE
  bits, which SpecOps also supports, with a rule for NaN payloads and negative
  zero (VOX-DRAFT-vox-O2).
- **Encoding is canonical.** Equal values encode to identical bytes — one
  integer width, one float encoding, no optional forms — after deterministic
  CBOR. Canonical bytes make payloads comparable, hashable, and replayable, and
  make Seed's event log of normalized input deterministic.
- **Arrays carry a typed header** of element type, rank, and dimensions,
  followed by raw elements.
- **The printed form is the view for people.** Every payload prints as an
  s-expression for logs and the REPL, and reads back through a hardened reader
  in the manner of Impulse's codec. Round-trip tests bind the binary and printed
  forms.

Table: Provisional value kinds to receive type codes. Code values are not yet assigned (VOX-DRAFT-vox-O1).

| Kind | Psyche tag family | Profile |
|---|---|---|
| Fixnum; bignum; ratio | Immediate; heap-reference numeric subtypes | Datum |
| Single float; double float | Immediate; heap-reference | Datum |
| Character | Immediate | Datum |
| `T`; `NIL`; keyword; registered symbol; symbol descriptor | System types; symbol | Datum |
| String | Array header with character element type | Datum |
| Proper list | Cons | Datum |
| General vector | Array header with tagged element type | Datum |
| Specialized array (any element type and rank) | Array header with element type and rank | Arrays |
| Instance (class name, version, slots) | Instance description, never an image-local class ID | Instances |

**SpecOps's role.** SpecOps manifests suit Vox's fixed structures: the frame
header, the Vox word header, the completion record, and the array block header.
Recursive Datum trees fit less directly: SpecOps inlines a sub-manifest's code
into its parent, so a manifest cannot contain itself. The likely arrangement is
manifests for the fixed structures and a recursive walker for nested values
built on SpecOps's serialization primitives. Whether SpecOps should grow
recursive manifests instead is a question shared between the two projects
(VOX-DRAFT-vox-O5).

## Vox and Impulse

Impulse is Origin's control vocabulary: verbs, selectors, and their semantics
(ORIGIN-0006, ORIGIN-0008). Vox is an envelope and a transport. The layers stay
separate, after the coupling rule recorded for Psyche's operating system
(cited, PsycheOS §7.1): Vox must not absorb Impulse's verbs, and Impulse must not
depend on Vox's carriers.

- **An Impulse request is a Datum payload in a Vox word,** and its response is
  the payload of the word's completion.
- **Impulse's frame kinds map onto Vox.** A request and its response become a
  word and its completion. A notification becomes a word with no completion
  awaited. A cancellation, which Impulse sends as a control frame keyed by the
  request's identifier (ORIGIN-0008), becomes a control word naming the word it
  cancels.
- **Vox is one more carrier for Impulse.** Impulse already runs over Unix
  sockets; Vox adds shared memory and, later, the Psyche fabric — "a transport
  addition, not a model change," in the architecture record's phrase (cited,
  §13).
- Whether Vox's encoder replaces Impulse's printed codec on the wire, or the two
  coexist, is open (VOX-DRAFT-vox-O10).

## Vox and Seed

Seed's branches meet Vox at three of the directions their Survey names
(SEED-0009, "Beyond One Image"):

- **Network-transparent `grow`.** `grow` dispatches to a local branch or, through
  a configuration table, submits a Vox word to the image serving the branch.
  Handlers do not change.
- **Cross-instance contact.** A remote request arrives as a Datum payload whose
  content is the plist a local adapter would have produced; the remote adapter
  validates it and passes it on.
- **The event log.** Normalized input recorded as canonical Datum is
  deterministic, compact, and replayable, and can be appended to a durable log
  without a separate format.

SEED-0009-O5's list of additions maps directly: serialization is the
payload profiles; error handling is the completion and its conditions (below);
timeouts are a property of awaiting a completion; and authentication belongs to
the carrier (below).

## Carriers

The architecture record's staged path (cited, §11) gives the order of carriers:

1. **Within one image** — an abstract CLOS protocol and in-process queues, for
   tests and for code that should not care where its peer is.
2. **Shared memory between images on one host** — the first priority. Queue
   pairs and exchange buffers live in a shared region (POSIX shared memory or a
   mapped file); a word is written to a submission queue, its completion read
   from a completion queue, and bulk data stays in exchange buffers named by
   reference. The precedents are NVMe's submission and completion queues,
   Linux's io_uring, and IBM's QDIO. This is the Psyche model before Psyche
   hardware: words describe work, buffers are not copied.
3. **Sockets between hosts** — TCP, and Unix sockets for compatibility with
   Impulse's current transport, with the same framing.
4. **A Vox controller simulator** — the architecture record's fourth stage, and
   the bridge to the FPGA controller.

The order of the first carriers is settled as above; how a shared region is
named, sized, and grown is open (VOX-DRAFT-vox-O8).

## Completions

A Vox word's outcome is a **completion**: a status, a result payload, and on
failure the detail of what failed, after the completion status of the
architecture record's fabric (cited, §8.8). Before Psyche hardware, a submitted
word returns a completion object that a thread may await, with a timeout, or
poll. Failure is delivered to the waiting code as a Common Lisp **condition**
with restarts — retry, use a partial result, abort — so that failures reach the
condition system with no further code. On Psyche, the architecture record's
candidate `FUTURE` type would let a completion's result flow into ordinary code
and be awaited only where its value is needed (cited, O24); the software
completion object is the design that type would implement. A word naming
another word's completion as an input — the controller-sequenced dependencies of
the record (cited, O25) — is a later extension.

## Security

- **Carriers are untrusted.** The architecture record treats every link as an
  untrusted carrier, authenticating everything that crosses it (cited, D37).
  Shared memory on one host is protected by the operating system's permissions
  on the region; sockets between hosts need authentication and, off the host,
  encryption (VOX-DRAFT-vox-O9).
- **Nothing is evaluated.** Decoding constructs only the values the profile
  allows; the printed view is read with evaluation disabled.
- **Everything is bounded.** Frames, payload depth, lengths, and total size are
  limited, and a malformed frame closes the exchange with a structured error, as
  Impulse does.
- **Symbols are not interned freely,** and **instances are reconstructed only by
  registered decoders** (above).
- **Capabilities later.** On Psyche v2 hardware, much inline copying gives way to
  capability references — granting read authority to an object rather than
  sending a copy (cited, §4.2) — and Vox words carry capabilities minted by the
  operating system's capability service (cited, PsycheOS §4). Before that,
  Vox's v1.5 analogue is the architecture record's software global reference
  (cited, §4.4).

## Deployment modes

Table: Vox deployment modes.

| Mode | Carrier | Character |
|---|---|---|
| In-image | In-process queues | Tests; code written independent of its peer's location |
| One host | Shared memory | Seed instances, Origin, and Stacks exchanging data between images; bulk arrays by reference |
| Several hosts | TCP sockets | Seed instances and Origin nodes across machines |
| Psyche | The Vox fabric | Mesh nodes, with tags inline and capabilities in place of copies |

## What would be new work

- The binary encoder and decoder for the Datum and Arrays profiles, with the
  canonical rules and the printed view.
- The Vox word, completion, frame, and array-header manifests in SpecOps.
- The shared-memory carrier: queue pairs, exchange buffers, and their lifecycle.
- The socket carrier, compatible in framing with Impulse.
- The completion object, its conditions, and timeouts.
- The symbol registry and, later, the decoder registry for the Instances profile.
- A Seed adapter and a `grow` dispatch table; an Impulse carrier.
- A golden test suite of canonical encodings, intended to outlive the software
  implementation as the reference for the Vox controller.
- **The in-image stage as the first deliverable.** The abstract CLOS protocol
  and in-process queues described in §"Carriers" above should be built as the
  first piece of the Vox library, in this repository. Seed's branch system
  (SEED-0009) is the first consumer: its `grow` function would submit
  Vox words to the in-image carrier, and its decode stage would validate
  payloads against the Datum profile even though nothing is encoded, catching
  closures, cycles, and unbounded depth early. Building this as a real Vox
  stage rather than a Seed-only prototype keeps the two from drifting apart and
  gives Vox a production workload before any binary codec or shared-memory
  carrier exists.

## Prior Art

- **CBOR** (RFC 8949) — a binary data model with an extensible registry of tags
  and a deterministic encoding; the closest model for Vox's canonical rules and
  its extensible type codes.
- **The Erlang External Term Format** — the closest relative: a language's own
  values encoded for transfer between nodes. Its atom table, which incoming
  atoms fill and which is never collected, is the lesson behind Vox's symbol
  policy.
- **MessagePack** — a compact binary encoding with application extension types.
- **Protocol Buffers, Cap'n Proto, and FlatBuffers** — schema-driven encodings;
  Cap'n Proto and FlatBuffers lay data out for reading in place, without
  decoding, which bears on the alignment of array blocks in shared memory
  (VOX-DRAFT-vox-O12).
- **Transit, Fressian, and EDN** — Clojure's language-native interchange, with
  extensible tagged values; Transit carries Clojure data over existing encodings.
- **cl-conspack and cl-store** — Common Lisp serialization libraries; cl-store
  serializes arbitrary objects, including instances, which is the generality the
  Instances profile deliberately constrains.
- **Java Object Serialization and Python pickle** — cautionary: reconstructing
  objects chosen by the sender has produced remote code execution, and both
  ecosystems added filters after the fact. Vox's decoder registry is that filter
  designed in.
- **D-Bus and 9P** — typed wire formats with explicit signatures (D-Bus), and
  messages bounded by a negotiated maximum size (9P), as Impulse's framing
  already is.
- **NVMe queues, io_uring, and QDIO** — submission and completion queues shared
  between producer and consumer, the model for Vox's shared-memory carrier.
- **IBM channel programs** — the ancestor of the Vox word: a declarative
  description of I/O executed by an engine other than the processor (cited, §5).

## Honest Limits

- **Software Vox gives none of the hardware's guarantees.** Tags inline,
  unforgeable capabilities, and enforcement in a controller beneath the
  operating system arrive only with Psyche hardware; before it, Vox's integrity
  rests on Common Lisp's safety, careful decoding, and the host's permissions.
- **The Instances profile is the hard part.** Versioning class definitions across
  images is a schema-evolution problem that no encoding solves by itself, and it
  is deferred, not solved.
- **Canonical encoding constrains extension.** Every new value kind needs a code
  and a canonical form before it can cross; there is deliberately no escape hatch.
- **Shared structure and cycles are excluded** from Datum. Graphs must be sent as
  trees with explicit references until a later profile allows labels.
- **Shared memory is one host only,** and its failure modes — a peer that dies
  holding a buffer, a region that must grow — need careful handling.
- **Interoperation with foreign systems** is not a goal of the first profiles,
  though Datum's small, fixed model is deliberately implementable outside Lisp.

## Relationship to Other Work

- **Psyche architecture record** (cited) — defines Vox's role, the three things
  it carries, the payload profiles, and the binary encoding (§5); the tag
  vocabulary (§3.2); class identity across images (§3.5); and the staged,
  software-first development of Vox (§11).
- **Psyche operating system** (cited) — capabilities and the service that mints
  them (§4), the coupling rule between components (§7.1), and defense posture,
  whose changes are carried as Vox words (§7.12).
- **SEED-0009** — Vox's first consumer: network-transparent `grow`,
  cross-instance contact, and the event log.
- **ORIGIN-0006 and ORIGIN-0008** — Impulse's codec, framing, symbol policy, frame
  kinds, and cancellation, which Vox carries and from which it takes its
  discipline.
- **SPECOPS-0001, SPECOPS-0006, and SPECOPS-0007** — the binary manifests Vox's
  fixed structures are declared in.
- **STACKS-DRAFT-stacks** — a later consumer: catalogs served to several images,
  and change expressed as appended claims, which Datum payloads can carry.

## Open Questions

### VOX-DRAFT-vox-O1 — How are type codes assigned?

The architecture record structures the 8-bit tag by its upper nibble but assigns
no byte values. Should Vox assign them now, provisionally, and the architecture
record adopt them, or should both wait for a joint assignment? Which subtypes
does the numeric tower need?

### VOX-DRAFT-vox-O2 — What are the canonical rules for floats?

Are NaN payloads canonicalized to one NaN, or preserved? Is negative zero
preserved? Are single floats ever widened? How do the rules interact with the
architecture record's deterministic floating-point mode?

### VOX-DRAFT-vox-O3 — How are symbol packages registered?

How does an endpoint declare which packages' symbols it resolves, how is that
agreed between peers, and how is a symbol descriptor presented to code that
receives one?

### VOX-DRAFT-vox-O4 — How does the Instances profile version classes?

What does a class version identify, how does a decoder handle an instance written
by an older or newer definition, and how are decoders registered and audited?

### VOX-DRAFT-vox-O5 — Should SpecOps grow recursive manifests?

Recursive Datum trees could be encoded by a walker over SpecOps's primitives, or
by manifests that may refer to themselves. Which serves both projects better?

### VOX-DRAFT-vox-O6 — Should a later profile allow shared structure?

Graphs with shared structure or cycles could be carried with labels, as the
Lisp reader's `#n=` notation does. Is that worth a profile, and what bounds would
keep it safe?

### VOX-DRAFT-vox-O7 — What are the frame format and size limits?

The frame header's fields, the maximum frame and payload sizes, how limits are
negotiated between endpoints, and how a payload too large for a frame is carried
— in an exchange buffer, or across several frames.

### VOX-DRAFT-vox-O8 — How is the shared-memory carrier organized?

How a shared region is named, sized, permissioned, and grown; how queue pairs and
exchange buffers are laid out in it; and how a peer that dies holding a buffer is
detected and its buffers reclaimed.

### VOX-DRAFT-vox-O9 — How are network carriers authenticated?

Before Psyche hardware, which mechanism authenticates and encrypts socket
carriers between hosts — TLS, a Noise-pattern handshake, or reuse of Impulse's
handshake — and how does it map onto identities that the operating system's
identity component will later supply?

### VOX-DRAFT-vox-O10 — Does Vox replace Impulse's codec?

Should Impulse adopt Vox's binary encoding on the wire, keeping its printed form
for people, or should the printed codec remain Impulse's wire format with Vox as
one carrier among others?

### VOX-DRAFT-vox-O11 — What does a Vox word contain, and how is it versioned?

The fixed fields of a Vox word, which operations the first version defines, how
words name exchange buffers and completions, and how the word format is versioned
as it grows toward the hardware's.

### VOX-DRAFT-vox-O12 — How are array blocks aligned for use in place?

Should array blocks in shared memory be aligned so that a receiving image can use
them in place, as specialized arrays, without copying? What does Common Lisp's
array model permit, and what do implementations such as SBCL require?
