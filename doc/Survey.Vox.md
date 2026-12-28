---
id:            VOX-0001
title:         "Vox: Channel Programs and Data Exchange Between Lisp Images"
genre:         Survey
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
  session:     Psyche architecture discussion, Vox payload profiles and pre-hardware design; revised for the channel-program lineage, SpecOps's manifests, and Seed's interchange; amended in answer to the critique of the model (VOX-DRAFT-critique-model)
relates-to:
  - VOX-0002
  - SEED-0009
  - SEED-0023
  - SEED-0026
  - ORIGIN-0006
  - ORIGIN-0008
  - SPECOPS-0001
  - SPECOPS-0006
  - SPECOPS-0007
  - SPECOPS-0010
  - SPECOPS-0012
  - SPECOPS-0013
  - SPECOPS-0016
  - STACKS-DRAFT-stacks
  - VOX-DRAFT-critique-model
open-questions:
  - VOX-O1
  - VOX-O2
  - VOX-O3
  - VOX-O4
  - VOX-O5
  - VOX-O6
  - VOX-O7
  - VOX-O8
  - VOX-O9
  - VOX-O10
  - VOX-O11
  - VOX-O12
  - VOX-O13
  - VOX-O14
  - VOX-O15
  - VOX-O16
  - VOX-O17
  - VOX-O18
  - VOX-O19
  - VOX-DRAFT-vox-O20
cites:
  - title:    The Psyche Architecture — A Hardware Design Record for a Tagged Lisp Computing System
    locator:  ~/src/chat/PsycheArchitecture.md, §1.2, §1.3, §2.3, §3.2, §3.5, §3.8, §4.2, §4.4, §5, §6.2, §7.7, §8.3, §8.4, §8.7, §8.8, §8.9, §9, §11, §13; D12, D14, D27, D28, D29, D35, D37, D48; O20, O24, O25, O28, O32
    external: true
  - title:    The Psyche Operating System (name pending)
    locator:  ~/src/chat/PsycheOS.md, §4, §7.1, §7.3, §7.12, §7.14, §8.3
    external: true
  - title:    "Strategic Positioning: Psyche in the Computing Ecosystem"
    locator:  "~/src/chat/PsycheStrategy.md, §4.2 (correctness through coincidence), §4.7 (coincidence removes drift, not error), §10.5, §10.6 (coincidence ends where a language's reach ends — serde, Pydantic), §10.9"
    external: true
  - title:    z/Architecture Principles of Operation (SA22-7832)
    locator:  "chapters I/O Overview, Basic I/O Functions, and I/O Interruptions: the format-0 and format-1 CCW, command and data chaining, transfer in channel, program-controlled interruption, suspend and resume, the ORB and START SUBCHANNEL, the SCSW, and transport mode; chapter 1, 'Input and Output': path management ('manages any busy conditions'), dynamic reconnection, and a device accessible by 'as many as eight different channel paths'"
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
  - title:    IBM System/360 Principles of Operation (A22-6821)
    locator:  "Input/Output Operations: START I/O, the channel address word, the format of the channel command word, chaining, and the channel status word"
    external: true
  - title:    virtio
    locator:  "OASIS, Virtual I/O Device (VIRTIO) specification: split virtqueues — the descriptor table, the NEXT flag that chains descriptors, the available and used rings; virtio over channel I/O (virtio-ccw)"
    external: true
  - title:    RDMA verbs
    locator:  "InfiniBand Architecture Specification, Volume 1, and the libibverbs API: queue pairs, work requests, completion queues; ibv_post_send with a list of work requests; memory regions and their keys"
    external: true
  - title:    Cap'n Proto RPC
    locator:  "capnproto.org, RPC protocol — promise pipelining; rpc.capnp"
    external: true
  - title:    Implementing Remote Procedure Calls
    locator:  "A. D. Birrell and B. J. Nelson, ACM Transactions on Computer Systems 2(1), February 1984, pp. 39-59, doi:10.1145/2080.357392"
    external: true
  - title:    A Note on Distributed Computing
    locator:  "J. Waldo, G. Wyant, A. Wollrath, S. Kendall, Sun Microsystems Laboratories SMLI TR-94-29, November 1994; partial failure, and 'The Myth of Quality of Service'"
    external: true
  - title:    "gRPC: Deadlines"
    locator:  "grpc.io/docs/guides/deadlines/, 'Deadline Propagation'"
    external: true
  - title:    Erlang/OTP design principles
    locator:  "erlang.org documentation, OTP Design Principles — supervision trees; links and monitors"
    external: true
  - title:    "IBM CICS TS 6.x: Synchronization points"
    locator:  "IBM Documentation, CICS TS 6.x, 'Synchronization points' (recoverable resources backed out together; 'Nonrecoverable resources are never backed out')"
    external: true
  - title:    Apache Arrow Columnar Format
    locator:  "arrow.apache.org/docs/format/Columnar.html, 'Buffer Alignment and Padding' and 'Serialization and Interprocess Communication (IPC)'"
    external: true
  - title:    "CBOR Tags for Typed Arrays (RFC 8746)"
    locator:  "§1 (both byte orders, among which a deterministic protocol must choose), §3.1 (row-major and column-major arrays)"
    external: true
  - title:    "UTF-8, a transformation format of ISO 10646 (RFC 3629)"
    locator:  "§3: the prohibition of U+D800 to U+DFFF, and the decoder's duty to refuse invalid sequences"
    external: true
  - title:    April
    locator:  "~/src/lisp/april at 9e07b09: varray/base.lisp (the class varray, its shape, generator, and prototype slots, and the metaclass va-class), varray/calculate.lisp (vader-calculate and its function slot), varray/composed.lisp (vader-composing and its left and right operands)"
    external: true
  - title:    "HTTP/2 (RFC 9113)"
    locator:  "§5.2 Flow Control: credit-based windows advertised by the receiver, over TCP"
    external: true
  - title:    "QUIC: A UDP-Based Multiplexed and Secure Transport (RFC 9000)"
    locator:  "§4 Flow Control: limits advertised by the receiver for each stream and connection"
    external: true
  - title:    "F_GET_SEALS(2const), Linux man-pages"
    locator:  "man7.org: F_SEAL_WRITE fails with EBUSY while a writable shared mapping exists; F_SEAL_FUTURE_WRITE leaves earlier writable mappings in effect"
    external: true
---

# Vox: Survey

Vox — Votive Object eXchange — is the declarative I/O and exchange of the Psyche
design program, and its answer to IBM's channel command words. In the Psyche
architecture record (cited, §5) a **Vox word** is a first-class, tagged Lisp
object that describes work over data — what to do, to which buffers, with what
completion — as a CCW describes an I/O operation for a channel to carry out,
and the Vox fabric carries tagged data between images and nodes without the
decomposition and recomposition that serialization imposes on stock systems.
This Survey asks how Vox should be built **now**, as a Common Lisp system
exchanging work and data between Lisp images on commodity hardware, years
before any Psyche hardware exists, so that it serves the projects that need it
today and becomes the software reference the hardware is later built against.
It assumes the architecture record's Vox model; Origin's Impulse control
vocabulary ([ORIGIN-0006](../../origin/doc/Log.ImpulseI.md),
[ORIGIN-0008](../../origin/doc/Log.ImpulseII.md)); SpecOps's binary manifests
([SPECOPS-0007](../../specops/doc/Ref.Manifest.md)) and SpecOps's Survey of
Vox's structures as manifests
([SPECOPS-0016](../../specops/doc/Survey.VoxManifests.md)); and Seed's branch
system ([SEED-0009](../../seed/doc/Survey.Branches.md)), which is its first
consumer, with Seed's Survey of its interchange
([SEED-0026](../../seed/doc/Survey.Interchange.md)). A Survey is exploratory
and non-normative: it records the territory and its open questions, and leaves
the decisions to a Plan.

## Motivation

**Psyche's I/O model needs its software reference.** The architecture record
adopts IBM's channel architecture — CCWs as declarative descriptors of I/O,
carried out by engines below the operating system — and renames them Vox words
(cited, §2.3, §5). It stages Vox software-first: an abstract CLOS protocol,
then queues within one process, then shared memory between processes with a
binary word format, then a simulator of the Vox controller. It calls the binary
format "the hardware specification" and its test suite "the hardware's golden
reference" (cited, §11). A Vox built now, with the record's vocabulary and
constraints, is that first stage, and the place where the channel-program
model is tried in software before it is committed to a controller (see "Vox
words and channel programs").

**Seed's branches need to reach beyond one image.** Seed's branch system
receives input, normalizes it through adapter stages into a plist, and hands it
to a handler; its `grow` function already has the shape of a remote call,
`(grow system branch session input)`, but is a local function call
(SEED-0009). The Survey of branches names the directions that cross image
boundaries — cross-instance contact, network-transparent `grow`, an event log
of normalized input, and a transaction stage — and its open question SEED-O15
asks how `grow` should dispatch across images, naming session identity,
authentication, timeouts, and vocabulary versioning. Seed's Survey of its
interchange takes stock of every boundary Seed has, and states in order what
Seed would ask of Vox (SEED-0026, "Between Images: Vox"). Seed is therefore
Vox's immediate consumer, followed by Origin, whose Impulse vocabulary needs
an envelope and carriers beyond its Unix sockets, and Stacks, whose catalogs
will be served to several images from one service. Classic may follow.

**SpecOps and Vox depend on each other.** Vox's words, completions, frames,
and array headers are binary records of the kind SpecOps's manifests declare,
and declaring them tests the manifest layer on a format of the program's own.
Vox's Datum values are trees, which a manifest cannot yet declare: SpecOps's
plan holds recursion back until a use case needs it, and names Vox's Datum
values as one of the two in view (SPECOPS-D148). Vox is thus the first
application of SpecOps's recursive manifests, and the way Vox's first encoder
is built decides when SpecOps builds them (SPECOPS-O65; see "Vox and
SpecOps").

**Serialization is the redundant mechanism to derive.** The architecture
record's method of centrifugal derivation identifies functions reimplemented
across many applications as belonging in shared infrastructure (cited, §1.3),
and serialization is its own example: every system boundary on stock hardware
reimplements encoding, decoding, and type validation, and each is a fracture
point where formats drift and hostile input enters (cited, §1.2). Vox derives
that function once, for every Lisp image in the program. What it derives is the
conversion of values: Datum gives every boundary between Lisp images one syntax
and exact values. It does not remove the schema each interface carries — which
keys a message has, which kinds of value, which are required — and between
versions of a vocabulary it removes nothing; most of the cost of designing JSON
for each interface lies in the shape of each message, not in JSON's syntax.
That schema is each operation's own to declare, and Vox gives it a place and a
check (VOX-0002, VOX-DRAFT-foundation-D21; VOX-DRAFT-critique-model-O8). Where
two images share the definitions of the classes they exchange, Vox can go
further: the class itself is the schema on both sides, with its wire form
declared in it, so that writing and reading cannot drift apart from each other
or from the class (see "Payload profiles", Instances). That narrows the problem
without solving it; vocabularies that change between independently deployed
versions remain. The program's strategy counts "Vox on commodity machines" as
one of its staged exams, of value even if no Psyche hardware follows: "a typed
wire protocol usable without Psyche hardware" (cited, PsycheStrategy §10.5,
§10.9). Since interoperation with foreign systems is not a goal (see "Honest
Limits"), that value rests on adoption within the program's own projects, of
which Seed's production use is the first.

**Why Vox is not CORBA again.** The architecture record explains CORBA's
failure as "type preservation in software atop type-ignorant hardware,
producing enormous middleware complexity" (cited, §1.2), which describes the
software Vox before Psyche. Vox's answer is narrower than CORBA's ambition:
Datum carries data only, with no remote objects (references to objects in
another image remain open, VOX-O15), and one language needs no interface
definition language. That makes Vox a peer of Erlang's external term format
and Clojure's Transit and EDN, formats of one language's values, not a
successor to the cross-language formats with which it is compared. The
Instances profile moves Vox toward type preservation, but by value: an instance
crosses as a copy that its receiver rebuilds from a class it already has,
never as a reference through which methods are called remotely, and its codec
is generated from the class, not from an interface definition kept beside it.

## Why the substrate fits

- **Vox words are data.** A Vox word is a Lisp object that functions and
  macros construct, the debugger inspects before submission, and a test can
  compare — the property that makes the Vox model "more Lispy" than
  register-poking I/O (cited, §5). A channel program was already data in
  storage; a Vox word is data the language can reason about.
- **SpecOps declares binary layouts.** SpecOps's `defmanifest` declares binary
  records — integer and IEEE-float fields, LEB128 integers, fields chosen by
  `:case` on an earlier field, sub-manifests and repeats, length, count, and
  checksum slots — and generates code to marshal and unmarshal them, with
  limits on counts checked before anything is allocated (SPECOPS-0007,
  SPECOPS-D141, SPECOPS-D144). Vox's fixed structures are records of exactly
  this kind, as SpecOps's probes of them show (SPECOPS-0016).
- **CLOS fits the open parts.** Carriers, endpoints, codecs for the Instances
  profile, and completion handling are extensible families, expressed as
  protocol classes with generic functions. Through the metaobject protocol, a
  class can declare its own wire form, so that its definition generates its
  codec (see "Payload profiles").
- **Impulse already holds the line.** Impulse's codec reads untrusted data with
  evaluation disabled, a hardened readtable, a validating walk over a closed
  grammar, keyword-only symbols, and bounded, length-prefixed frames
  (ORIGIN-0006, ORIGIN-D31, ORIGIN-D32). Vox inherits that discipline rather
  than inventing its own.

## Vox words and channel programs

Vox's lineage runs from IBM's channel architecture, and the clearest way to see
what a Vox word is for is to set it beside the channel command word it
descends from.

### The channel program

On IBM's System/360 and its successors to z/Architecture, the processor does
not drive devices. A program builds a **channel program** — a list of channel
command words in storage — and hands it to a channel to carry out, without the
CPU in the path. On System/360 a program started it with START I/O, the channel
address word (CAW) giving the program's address, and read its outcome in the
channel status word (CSW) (cited, System/360 Principles of Operation). Since
System/370-XA, whose channel subsystem z/Architecture keeps, a program starts
it with START SUBCHANNEL, whose operand, the operation-request block (ORB),
names the channel program's address and its options; the channel subsystem
carries the program out on its own processors and reports the outcome in a
subchannel-status word (SCSW), which the program retrieves with TEST
SUBCHANNEL (cited, Principles of Operation).

System/360's CCW had one format, now called format 0, with a 24-bit data
address. System/370-XA added **format 1**, the form the channel subsystem uses
today, which widens the data address to 31 bits. A format-1 CCW is eight bytes
of fixed fields:

Table: The fields of a format-1 CCW.

| Bits | Field | Meaning |
|---|---|---|
| 0–7 | Command code | The operation: read, write, control, sense, transfer in channel, or a device-specific command |
| 8–15 | Flags | Chain data (CD), chain command (CC), suppress length indication (SLI), skip, program-controlled interruption (PCI), indirect data addressing (IDA), suspend (S), and modified indirect data addressing (MIDA) |
| 16–31 | Count | The number of bytes the command transfers |
| 33–63 | Data address | Where in storage the data lies, or the list of indirect-address words that name it |

Description: A format-1 CCW is a fixed eight-byte record whose first word holds
the command code, the flags, and the count, and whose second word holds a 31-bit
data address.

The flags make a list of CCWs into a program. **Command chaining** (CC) runs
the next CCW as a new command once this one ends, so that a seek, a search, and
a read run as one program with no interruption of the CPU between them. **Data
chaining** (CD) continues the same command's data into the area the next CCW
names, gathering or scattering one transfer over several areas. **Transfer in
channel** (TIC) is a command that jumps to another CCW. A **program-controlled
interruption** (PCI) reports progress partway through a program without ending
it, and the **suspend** flag halts a program at a CCW until RESUME SUBCHANNEL
continues it. At the end, the SCSW reports device status — channel end, device
end, unit check, unit exception — and subchannel status, such as incorrect
length or a program check; a unit check means the device holds **sense data**
describing the error, which a SENSE command reads. Later forms carried the
model further: transport mode, in which one transport-control word hands a
block of device commands to the control unit at once, and QDIO, whose queues in
storage let a program and the channel exchange data continuously without a
START SUBCHANNEL for each transfer (cited, Principles of Operation; NVMe,
io_uring, and QDIO).

### The correspondence

Table: The channel subsystem's parts and the Vox parts that descend from them.

| Channel subsystem | Vox |
|---|---|
| A CCW: command code, flags, count, data address | A Vox word: operation, flags, buffer references, payload, completion target |
| Command code, interpreted by the device | Operation, interpreted by the endpoint that serves it, wherever that endpoint is |
| Data address and count | A buffer reference: a region, an offset, and a length, naming an exchange buffer; later a capability (cited, §4.2) |
| Data chaining | A word naming several buffer references |
| Command chaining | Chained words, run in order without a return to the submitter (cited, §5, "command chaining") |
| Transfer in channel | None proposed; graphs of dependent words in its place (cited, §5) |
| Program-controlled interruption | An intermediate completion, reporting progress through a chain |
| Suspend and RESUME SUBCHANNEL | A chain held at a word and resumed (VOX-O19) |
| The ORB and START SUBCHANNEL | Submission: a word placed on a carrier's submission queue |
| SCSW status | A completion's status |
| Sense data, read after a unit check | A completion's error detail, carried as a Datum payload |
| QDIO queues | The shared-memory carrier's queue pairs (see "Carriers") |

### What Vox keeps

- **A descriptor carried out by another engine.** The program describes the
  work; an engine other than the processor carries it out — the channel then,
  the Vox controller on Psyche, and before Psyche a carrier and the endpoint
  serving it.
- **Chains that save round trips.** A chain of words runs without returning to
  its submitter between steps, which is how the seam between Psyche's planes
  is crossed once per chain rather than once per step (cited, §8.9).
- **Precise status for every operation.** Every word ends in a completion that
  says what happened, as every channel program ends in an SCSW (cited, §8.8) —
  where it can be known. A channel program's engine completed or it did not,
  and the SCSW said which; a word sent to a peer that fails may have run,
  partly run, or never arrived, and the honest status is then that its outcome
  is unknown (VOX-0002, VOX-DRAFT-foundation-D17; VOX-DRAFT-critique-model-O2).
- **Independence from transport.** IBM's channel interface outlived bus-and-tag,
  ESCON, FICON, and PCIe without change to the programs above it, because those
  programs described work rather than mechanism (cited, §5). Vox's carriers —
  in-process queues, shared memory, sockets, the fabric — are meant to come and
  go beneath unchanged words in the same way. Independence is what Vox keeps of
  the channel's strengths; its availability it does not. That came not from the
  CCW but from path management — a device reachable over "as many as eight
  different channel paths", the subsystem choosing an available one and
  managing "any busy conditions" — from dynamic reconnection, from path
  recovery, and from processors dedicated to I/O (cited, Principles of
  Operation, chapter 1), none of which a carrier between two endpoints has
  (VOX-DRAFT-critique-model-O16).

### Where Vox departs

- **Operations are semantic, not device commands.** A CCW's command code means
  what the device's control unit says it means: a disk's Locate Record is not a
  tape's, and a channel program is written for its device. A Vox word says what
  is to be done — transfer this data, run this kernel, look up this key — and
  the route, not the program, decides which endpoint does it. A program that
  builds Vox words does not know whether its peer is a thread in the same
  image, an image across shared memory, a remote node, or a grid executive
  (cited, §5). This is the device independence the channel interface never
  had across device types.
- **References, not storage addresses.** A CCW names real storage, through its
  data address or a list of indirect-address words, and the channel subsystem
  trusts it within the storage keys. A Vox word names exchange buffers by
  reference to regions its endpoints hold, and on Psyche by capabilities whose
  bounds and authority the controller checks on every transfer (cited, §4.2,
  §6.2).
- **Typed payloads.** A CCW moves bytes. A Vox word is itself a tagged object,
  and the values it carries inline are Datum, typed and canonical (see
  "Payload profiles").
- **Values, not programs in storage.** A channel program lies in storage and can
  be changed while it runs, which makes it hard to check or translate before
  it starts. A Vox word is submitted as a value: the carrier takes it as it was
  at submission, and what it says can be validated before it runs.
- **Untrusted carriers.** The channel is part of the machine. Vox's carriers are
  treated as untrusted, and everything crossing them is authenticated (cited,
  §7.7; see "Security Considerations").
- **Failures reach the condition system.** An SCSW is bits for the program to
  decode. A Vox completion that fails becomes a Common Lisp condition with
  restarts (see "Completions").

### What the lineage asks of the software Vox

- **A word with fixed fields.** A CCW is a fixed record, read by the channel
  without parsing a length first. A word in a queue in shared memory is read in
  place, and may be updated in place; fixed fields suit it, where LEB128 suits a
  stream (VOX-O13, SPECOPS-O63).
- **Defined chaining.** What a chain is, how the failure of one word affects the
  words after it, and whether chains may be held and resumed, are to be settled
  (VOX-O19).
- **Status apart from detail.** A completion's status is small and fixed, as an
  SCSW's is; its detail, like sense data, is a payload read only when the
  status calls for it.
- **A check against the original.** The record's first phase of bring-up uses a
  z/Architecture system as an architectural reference for the Vox format,
  validated against the real channel subsystem, and for the QDIO queue model
  (cited, §11). The software Vox is where that comparison can begin.

Seed has already reached for the model. Its branches are to queue their effects
during the act phase as descriptors "shaped like Vox words", and carry them out
only when the act phase completes, after the syncpoint of IBM's CICS: "effects
are channel command words that the executor submits at commit" (SEED-0009,
"Effects as queued words"; SEED-O19). A branch's queued effects are a channel
program, and an executor that submits them as words to the in-image carrier is
Vox's first channel subsystem. It takes from CICS the queueing, not the
recovery. A CICS unit of work commits or backs out its changes to recoverable
resources together, and retries a commit that fails, though "Nonrecoverable
resources are never backed out" (cited, IBM CICS TS 6.x: Synchronization
points); a chain of words runs forward only, and when one fails the words
before it have taken effect. A chain is therefore an ordered batch, not a
commit (VOX-0002, VOX-D10), and how Seed's commit recovers is still to be
designed (VOX-DRAFT-foundation-O6; VOX-DRAFT-critique-model-O1).

## Ontology sketch

The vocabulary below is provisional; a Plan or Glossary would fix it.

Table: Provisional Vox vocabulary.

| Term | Meaning |
|---|---|
| Vox word | A descriptor of work: an operation, references to buffers or objects, shape and element type where relevant, scalar parameters, a payload, and a completion target |
| Operation | What a word asks to be done, resolved by the endpoint that serves it through a table it keeps |
| Chain | Words carried out in order without a return to their submitter, after command chaining; an ordered batch, not a transaction |
| Payload | Lisp values carried inline in a word or its completion, encoded under a payload profile |
| Payload profile | A named boundary on what values may cross: Datum, Arrays, Instances, or never |
| Exchange buffer | A flat region named by reference in a word, holding bulk data that is not serialized |
| Buffer reference | A region, an offset, and a length naming part of an exchange buffer, after a CCW's data address and count |
| Completion | The record of a word's outcome: a status, a result payload, and error detail |
| Queue pair | A submission queue and a completion queue between two endpoints, after NVMe, io_uring, and QDIO |
| Endpoint | A party to exchange — an image, a service, or later a Vox controller |
| Carrier | The transport beneath Vox: in-process queues, shared memory, a socket, or later the Vox fabric |
| Envelope | Vox's framing around a payload: routing, identity, payload profile, and completion target |
| Route | How a word reaches the endpoint that serves it, independent of where that endpoint is |
| Instance codec | The writer and reader of one class's instances under the Instances profile, generated from the wire declarations in the class's definition |

## The three things Vox carries

The architecture record distinguishes three things that travel under Vox's
name (cited, §5), and keeping them apart is the first design rule:

1. **The Vox word** — small, structured, and always encoded. Its fixed fields
   are a SpecOps manifest.
2. **Bulk data by reference** — exchange buffers the word names. On Psyche
   these are flat, typeless pages handed between endpoints with ownership
   transferred; here they are regions of shared memory. They are never
   serialized: the data stays where it is, and the word says what to do with
   it (cited, §8.7). This is how large arrays should move between images on one
   host.
3. **Values carried inline** — the payload. This is the only part that needs a
   value encoding, and it is bounded by the payload profiles.

## Payload profiles

Profiles are nested: each includes the one before. An endpoint declares which
profiles it accepts, and a payload names the profile it uses.

Table: Vox payload profiles, from the architecture record (§5).

| Profile | Contents | Status |
|---|---|---|
| **Datum** | Numbers (integers of any size, ratios, floats), characters that are Unicode scalar values, strings, keywords and symbols of registered packages, `T` and `NIL`, proper lists, general vectors. Trees: shared structure is copied apart, cycles are refused. Bounded depth, length, integer size, and total size | First. Carries Seed's normalized plists and forms, Impulse's requests, and signed claims |
| **Arrays** | Datum, plus specialized arrays carried as raw blocks after a typed header of element type, rank, and dimensions | Early. The principal case of data passing between images; Seed's charts |
| **Instances** | Class instances as class name, a version derived from the class's wire declarations, and the slots the class declares for the wire, with functions as named compositions or as source; written and read by a codec generated from the class's definition, and rebuilt without running initialization methods, only for classes the receiver has enabled | After Arrays; off unless an endpoint enables it |
| **Never** | Functions, closures, streams, and anything local to one image: class identifiers, raw addresses, locks | Excluded permanently |

**Datum** is deterministic and constructs nothing but data, so a payload
cannot execute code. Impulse's wire grammar — keywords, `T` and `NIL`, strings,
characters, real numbers, and proper lists (ORIGIN-0006) — is a strict subset
of it, so every Impulse request is already a Datum payload. Seed's normalized
input is a plist, so a branch's input crosses unchanged, and the
`adapt-from-remote` stage the branches Survey sketches reduces to validating a
payload that is already Lisp data. Seed's `fx` and `dx` forms cross as Datum
too when they hold only keywords, strings, numbers, lists, and symbols of
registered packages (SEED-0026, "Between Images: Vox").

**Arrays** matter because specialized arrays are where the volume is — an
`(unsigned-byte 8)` buffer, a `double-float` matrix — and printing them as text
is slow, large, and in the case of floats delicate. A typed header followed by
the raw elements is exact and compact, and its header mirrors the Stretch-tag
array header of the Psyche CPU (cited, §3.2). Within one host, an array large
enough to matter should travel as an exchange buffer instead (above). A typed
header is not yet a portable layout: byte order, the order of a
multi-dimensional array's elements, padding, and alignment are each a choice,
which RFC 8746 shows a deterministic protocol must make (cited), and Apache
Arrow's columnar format is the de facto standard for exchanging such buffers
between runtimes without copying (cited). The Arrays profile's Plan should
survey Arrow and adopt its alignment and buffer layout unless a measured reason
argues otherwise (VOX-DRAFT-critique-model-O18).

**Instances** follow the architecture record's rule that class identity crosses
image boundaries by name, never by an image-local class identifier (cited,
§3.5). They are also Vox's nearest approach to the schema that Datum leaves to
each interface (see "Motivation"). A plist's shape is declared beside the
operation that takes it (VOX-0002, VOX-DRAFT-foundation-D21): a second
artifact, kept in step with the code that builds and reads the plist. A class
is already one artifact with the code that uses it, and if its wire form is
declared in the class itself, the class is a duplex codec — one declaration
governs both writing and reading, as a SpecOps manifest does — and the wire
form cannot drift from the class, because it is the class. That is the
program's principle of correctness through coincidence: faculties usually kept
in step are made one artifact, since drift between two things kept in step can
only be checked for (cited, PsycheStrategy §4.2). Rust's serde and Python's
Pydantic derive a type's serialized form from the type, but the program at the
other end of the wire has its own types, and drift returns at the boundary
(cited, PsycheStrategy §10.6); between Lisp images that share the class, it
does not. The design this suggests:

- **The wire form is declared in the class.** A metaclass for classes that
  cross takes a slot option naming each slot's wire kind, from a small, closed
  vocabulary: a Datum value; an array, under the Arrays profile; a nested
  instance; a function, as a named composition; source code; `:transient`, not
  sent; or `:recompute`, not sent and restored on arrival. The codec is
  generated from those declarations. A wire specification written apart from
  the class would be the second artifact that coincidence avoids. What is kept
  from SpecOps's discipline is that the declarations are a closed vocabulary,
  not arbitrary methods, so that the generated codec stays analysable —
  bounded before it allocates, described to a peer through `:describe`, and
  comparable between images — as a manifest stays analysable by choosing its
  forms only from fields (SPECOPS-0010, "Selection by fields"). Coincidence
  removes drift, not error (cited, PsycheStrategy §4.7): a slot declared with
  the wrong wire kind is wrong in both directions alike.
- **The version is derived from the class.** Images that exchange instances
  will usually run the same code. A check when two endpoints connect is then
  enough: each offers, for every class it exchanges, a hash of the class's wire
  declarations, and a class whose hashes differ is not exchanged. The hash is
  derived, not a number kept by hand, which would be one more thing to keep in
  step. Images running different versions of a class are a later case (VOX-O4).
- **Reconstruction runs no initialization.** The receiver's codec makes the
  instance with `allocate-instance`, fills the declared slots, and runs one
  hook the class declares for the purpose, which restores its `:recompute`
  slots. No `initialize-instance` or `shared-initialize` method runs, so the
  sender chooses no methods to run on the receiver — the structure of the
  insecure-deserialization flaws of Java serialization and Python pickle — and
  only classes the receiver has defined and enabled for exchange are decoded.
- **Functions cross as names, or as code under authority.** A function in
  memory never crosses (the Never profile). A slot that holds a function may
  cross as a description the receiver resolves through tables of its own — a
  primitive by name, or an operator with its operands — as an operation is
  resolved through the serving endpoint's table. A function its author wrote
  crosses only as source, or, between images that run the same compiler, as
  the Lisp forms the compiler emitted, which the receiver compiles itself. That
  is code from a peer, not data: it reaches whatever its language reaches, and
  loading it interns symbols as Datum never does (VOX-0002, VOX-D5), so it is
  decoded only for a peer whose word carries an authority to send code
  (VOX-0002, VOX-DRAFT-foundation-D20).

April's virtual arrays are the case in view. An April array value is often a
tree of `varray` instances describing a computation not yet carried out: a
class for each derived array, with slots for its shape, its arguments, the
function it applies — `vader-calculate`'s function, `vader-composing`'s left
and right operands — and a cached generator (cited, April). Such a tree is not
to be materialized for transport: that would defeat its purpose, and some
cannot be materialized at all — the varrays of April's Mandelbrot visualizer
would occupy more than sixteen quettabytes. Sent as instances, with functions
as named APL primitives and operators with their operands, functions a user
wrote as April source or the Lisp forms the compiler emits from it, and
generators recomputed on arrival, a varray tree crosses as a description that
the receiver evaluates as far as it needs, within the word's deadline — close
in kind to a Vox word itself. Vox's limits bound the description, not what it
computes. Two consequences follow. A varray tree is often a graph, one
sub-array used in several places, and copying it apart as Datum copies shared
structure (VOX-0002, VOX-D3) can make it exponentially larger, so this profile
needs the labelled sharing VOX-O6 defers. And a tree whose leaves are concrete
arrays sends them under the Arrays profile, or by exchange buffer on one host,
which is one reason Instances follows Arrays. Seed's usual case remains to send
`fx` and `dx` forms as Datum and rebuild on arrival; manifestation instances,
or Classic's objects, would cross under this profile where that is justified
(SEED-O17).

**Symbols** are the hardest detail. Interning arbitrary incoming symbols lets a
sender create packages and fill the symbol table — Erlang's atom table, which
is never garbage-collected, is the cautionary precedent. Impulse resolves this
with keyword-only symbols, down-converting others on send (ORIGIN-D31). Vox's
Datum extends that only slightly: keywords and symbols of registered packages
resolve; any other symbol arrives as an explicit descriptor of package name and
symbol name, never interned automatically (VOX-O3). A symbol that does not
resolve — a keyword the receiver lacks among them — fails closed: the word is
refused, unless its operation accepts descriptors, so that a payload whose
meaning depends on the receiver's registry does not reach a handler that
cannot tell (VOX-0002, VOX-D5; VOX-DRAFT-critique-model-O10). Seed's forms
carry keywords for most of their vocabulary but, in places, symbols of other
packages, such as the Classic class a lens describes; Seed's Survey weighs
keywords only, registered packages, and descriptors for what it sends
(SEED-O112).

## The encoding

The encoding is **binary and canonical**, as the architecture record now
specifies (cited, §5):

- **Type codes come from Psyche's tag vocabulary.** The record's 8-bit tag is
  structured by its upper nibble — heap-reference types, immediates and system
  types, and instance headers — with a 4-bit subtype under each, and it already
  reserves system-type subtypes for "Vox word descriptors" and
  "exchange-buffer tokens" (cited, §3.2). Vox's type codes are drawn from the
  universal part of that vocabulary, so the software format speaks the
  hardware's language. The record fixes the structure, not the byte values, so
  the assignment of codes is open (VOX-O1).
- **Lengths and integers use LEB128,** which SpecOps already supports as a
  field type, written in its shortest form. An integer is one kind whatever its
  size, written as a sign and a magnitude: whether it is a fixnum or a bignum
  depends on the implementation that holds it — the standard requires only
  that `most-positive-fixnum` be at least 2^15 − 1 — and so cannot choose its
  encoding (VOX-0002, VOX-D12; VOX-DRAFT-critique-model-O5). Fixed widths are
  for arrays, whose element types have them.
- **Floats are bit-exact.** Single and double floats are written as their IEEE
  bits, which SpecOps also supports, with a rule for NaN payloads and negative
  zero (VOX-O2). The architecture record notes that RISC-V
  canonicalizes NaNs while ARM propagates their payloads, and offers a
  deterministic floating-point mode for work split between the planes (cited,
  §3.8).
- **Encoding is canonical.** Equal values encode to identical bytes — one
  integer width, one float encoding, no optional forms — after deterministic
  CBOR. "Equal" is the format's own relation, not Lisp's `equal` or `equalp`:
  it distinguishes `3` from `3.0` and `0.0` from `-0.0`, as CBOR makes every
  protocol state its choices (VOX-0002, VOX-DRAFT-foundation-D22). Canonical
  bytes make payloads comparable and hashable, and make the bytes of Seed's
  event log deterministic; replaying an entry reproduces its meaning only under
  the same registry and handlers (see "Vox and Seed"). A canonical format must
  also be canonical on reading: a decoder that accepts two encodings of one
  value makes payloads malleable (see "Security Considerations").
- **Arrays carry a typed header** of element type, rank, and dimensions,
  followed by raw elements.
- **Strings are UTF-8,** strictly: shortest forms only, no surrogates, nothing
  cut short (cited, RFC 3629). A Common Lisp character need not be a Unicode
  scalar value, so Datum admits only those that are, and the rule is the
  format's, checked by Vox, not a behaviour of the library that encodes it
  (VOX-0002, VOX-D15; VOX-DRAFT-critique-model-O13).
- **The printed form is the view for people.** Every payload prints as an
  s-expression for logs and the REPL, and reads back through a hardened reader
  in the manner of Impulse's codec, its result checked against the profile, as
  Impulse validates after reading (ORIGIN-D30). Round-trip tests bind the
  binary and printed forms. Whether the printed form should also be an input
  that carriers read needs a consumer, and evidence across implementations,
  before it becomes a design claim; until then no carrier reads it (VOX-0002,
  "The codec's step").

**Canonical bytes outlive their writers.** Several of the program's designs
rest on Vox's canonical form beyond carrying a message. The operating system's
Annals hash, sign, store, and transmit each claim "in the same bytes", in "the
Vox canonical form" (cited, PsycheOS §8.3); Strata's first catalogs may
hold their entries Vox-encoded (cited, PsycheOS §7.14); and the architecture
record uses one serialization format for structured storage and for transfer
between images (cited, §9). A signature over bytes holds only while every
later reader produces and accepts the same bytes, so a type code or a
canonical rule, once data has been written under it, cannot change without a
new version of the format (VOX-O18). And a later verifier checks a claim
against its original bytes, kept with it; it should not need to re-encode the
value its own implementation materializes from them, which depends on that
implementation and its registry. For that reason the encoding is to be
specified before it is coded, and its golden encodings derived from the
specification, not from the code (VOX-0002, VOX-DRAFT-foundation-D23;
VOX-DRAFT-critique-model-O11).

Table: Provisional value kinds to receive type codes. Code values are not yet assigned (VOX-O1).

| Kind | Psyche tag family | Profile |
|---|---|---|
| Integer, not negative; integer, negative; ratio | Immediate or heap-reference numeric subtypes, by the receiver's representation | Datum |
| Single float; double float | Immediate; heap-reference | Datum |
| Character | Immediate | Datum |
| `T`; `NIL`; keyword; registered symbol; symbol descriptor | System types; symbol | Datum |
| String | Array header with character element type | Datum |
| Proper list | Cons | Datum |
| General vector | Array header with tagged element type | Datum |
| Specialized array (any element type and rank) | Array header with element type and rank | Arrays |
| Instance (class name, version, slots) | Instance description, never an image-local class ID | Instances |

## Vox and SpecOps

SpecOps's Survey of Vox's structures as manifests declared the structures this
Survey sketches in the manifest layer as it stood at release 0.2.8, and tested
them in thirteen probes, the suite `manifest-datum` of SpecOps's tests
(SPECOPS-0016). The probes live in SpecOps, as probes of shapes with no
dependency on Vox; Vox's own manifests, and their tests, are to live in this
repository (SPECOPS-O61). What the probes found:

- **The fixed structures fit.** A frame, a word, a completion, and an array
  header are each a manifest of LEB128 counts and lengths, enumerated codes,
  and repeats held to a limit. A frame's body is octets read through the
  manifest of the frame's kind, in two levels, as WebAssembly's sections are,
  and a frame that claims more than its limit is refused at its length, before
  its body is read or allocated (SPECOPS-D144).
- **Field widths are a question of the carrier.** LEB128 suits a stream; a
  word read and patched in place in a queue needs fixed widths, which SpecOps's
  patches require (SPECOPS-O63, VOX-O13).
- **An array's element count cannot be declared.** It is the product of the
  dimensions, which no count the layer reads can give; a header either carries
  the count redundantly, for the reader to check, or leaves it to Lisp
  (SPECOPS-O31, SPECOPS-O64).
- **Strings in UTF-8** pass through Babel at the edges, not through a codec of
  the layer's (SPECOPS-D161).

**Datum values and recursion.** SpecOps has answered this Survey's original
question of whether it should grow recursive manifests: its Survey of
recursion found the mechanism and its limits (SPECOPS-0010), and its Plan
designs them, for release 0.3.0 (SPECOPS-0012, SPECOPS-D153). Under that
design a reference to a manifest in a cycle becomes a call to a function local
to the expansion (SPECOPS-D136, SPECOPS-D137), and the layer bounds what a walker
would otherwise bound by hand: the elements of a list by a repeat's `:max`,
checked before allocation; the depth of nesting by a limit of 64 by default
(SPECOPS-D142); a whole read by a budget of units; and every refusal by
`manifest-limit-exceeded`, which offers no restart (SPECOPS-D145). Two things
stay with Vox:

- **Writing chooses by type.** The layer chooses a field's form only from
  fields, never from a Lisp value's type, so that a manifest stays analysable
  at expansion (SPECOPS-0010, "Selection by fields"). To write `5`, `"abc"`,
  or `(1 2)`, Vox's encoder chooses each node's tag from the value, and the
  manifest writes the node the tag selects.
- **Reading gives plists.** A recursive read gives nested plists, such as
  `(:tag :list :body (:count 2 :elements (…)))`, which Vox turns into the
  values they stand for (SPECOPS-D138). A function on a branch that converted
  its record on reading would remove that second pass; whether manifests
  should have one is open in SpecOps (SPECOPS-O30).

Until recursion is built, a walker in Lisp over one node's manifest encodes and
decodes Datum values, and the probes show it round-tripping them, with equal
values giving identical octets (SPECOPS-0016, "A walker over a node, today").
SpecOps's order of work holds the resumption of its recursion design until it
has decided its questions of derived counts and value-dependent widths, and
until Vox's first encoder answers whether it uses the walker or waits for
recursive manifests (SPECOPS-0013, SPECOPS-O65). Vox's Foundation Plan has made
that choice: the codec waits for release 0.3.0 and is built on recursive
manifests, and SpecOps's remaining demonstrations come first (VOX-D1; VOX-O5).
Meanwhile the encoding is specified, a corpus of encodings and refusals is
derived from it by hand, and a walker is kept beside the codec as the
specification's test oracle, not as a codec; what Vox needs of SpecOps is
stated as properties tested, with a fallback if the release slips
(VOX-DRAFT-foundation-D23).

**What a canonical, untrusted format needs.** A decoder of Vox reads hostile
input and must accept only canonical forms. It should refuse an LEB128 integer
not in its shortest form; bound every integer's value, not only its length;
refuse a field cut short with one condition, under every compilation policy;
refuse any NaN but the canonical one; refuse an unknown tag; intern nothing;
and never continue past a failed check. Which of these the manifest layer does,
which it offers as an option, and which it leaves to Vox is the layer's state
to report: SpecOps's Survey of Vox's structures records it for release 0.2.8,
with the questions it opens in SpecOps (SPECOPS-0016, "What the layer offers
Vox, and what it leaves" and "Security Considerations"; SPECOPS-O62,
SPECOPS-O66, SPECOPS-O67). Where the work falls between Vox's decoder and the
layer is open (VOX-O14).

## Vox and Impulse

Impulse is Origin's control vocabulary: verbs, selectors, and their semantics
(ORIGIN-0006, ORIGIN-0008). Vox is an envelope and a transport. The layers stay
separate, after the coupling rule recorded for Psyche's operating system
(cited, PsycheOS §7.1): Vox must not absorb Impulse's verbs, and Impulse must not
depend on Vox's carriers.

- **An Impulse request is a Datum payload in a Vox word,** and its response is
  the payload of the word's completion.
- **Impulse's frame kinds map onto Vox, but not as simply as they first
  appear.** A request and its response become a word and its completion. A
  notification becomes a word with no completion awaited. A cancellation, which
  Impulse sends as a control frame keyed by the request's identifier
  (ORIGIN-0008), could become a control word naming the word it cancels — but
  Impulse keeps cancel and unwatch as control frames acted on by its read loop,
  because a verb queued behind other work "could not guarantee timely
  delivery", and a control word served by an occupied worker cannot reach the
  handler it cancels in time. An adapter must deliver control apart from the
  data path, and send a subscription's correlated progress messages with
  bounded buffering, which explicit credits for notifications would give. Until
  a native mapping is shown to keep watch, progress, and cancellation working
  under load, Impulse's own codec and stream path remain the baseline
  (VOX-O10; VOX-DRAFT-critique-model-O17).
- **Vox is one more carrier for Impulse.** Impulse already runs over Unix
  sockets; Vox adds shared memory and, later, the Psyche fabric — "a transport
  addition, not a model change," in the architecture record's phrase (cited,
  §13).
- Whether Vox's encoder replaces Impulse's printed codec on the wire, or the two
  coexist, is open (VOX-O10).

## Vox and Seed

Seed's Survey of its interchange places Vox among all of Seed's boundaries —
the browser, files, Classic, branches, media endpoints, and a REPL — and states
what Seed would ask of Vox, in the order it would need it (SEED-0026, "Between
Images: Vox"):

1. **The in-image stage, with validation.** Payloads checked against the Datum
   profile even when nothing is encoded, catching closures, cycles, and
   unbounded depth; and copied, or declared immutable, since branches may
   change their input destructively (SEED-0009, "Copy semantics within one
   image").
2. **Datum, for plists and forms.**
3. **Symbols of registered packages** (SEED-O112; VOX-O3).
4. **Completions as conditions,** with the question of whose restarts they are
   (SEED-O108; VOX-O16).
5. **Arrays, for charts,** when a chart's data first crosses between images.
6. **Instances, after Arrays,** for manifestations, Classic's objects, or
   April's virtual arrays, through codecs generated from their classes
   (SEED-O17; VOX-O4).

Seed's branches meet Vox at the directions their Survey names (SEED-0009,
"Interlinks via Vox"):

- **Network-transparent `grow`.** `grow` dispatches to a local branch or,
  through a configuration table, submits a Vox word to the image serving the
  branch, with the in-image carrier as its first stage (SEED-O15). Handlers do
  not change, provided they are written from the start for the outcomes every
  carrier can report — a word refused, failed, or of unknown outcome — and not
  only for those one image produces; *A Note on Distributed Computing* argues
  that partial failure belongs in the interface, not in a carrier's quality of
  service (cited; VOX-0002, VOX-DRAFT-foundation-D17;
  VOX-DRAFT-critique-model-O2). A branch that calls another from inside its
  handler, as content branches call the clipboard and history branches, must
  not deadlock the carrier it calls through (VOX-0002,
  VOX-DRAFT-foundation-D19; VOX-DRAFT-critique-model-O3).
- **Cross-instance contact.** A remote request arrives as a Datum payload whose
  content is the plist a local adapter would have produced; the remote adapter
  validates it and passes it on.
- **Effects as queued words.** Effects queued during the act phase and carried
  out at commit are a chain of words, run first by an in-image executor and
  later submitted to other images (SEED-0009, "Effects as queued words";
  SEED-O19; see "Vox words and channel programs").
- **The event log.** Normalized input recorded as canonical Datum is
  deterministic in its bytes, compact, and hashable, and can be appended to a
  durable log without a separate format. An old entry can be perfectly
  readable and no longer reproducible, if its handler, its state, its
  dependencies, or the registry that resolved its symbols has changed; whether
  the log is for audit, for reconstructing state deterministically, or for
  re-executing effects is a separate decision, and only the second needs those
  recorded with it (VOX-DRAFT-critique-model-O8, VOX-DRAFT-critique-model-O10).

SEED-O15 names what remains for `grow` across images, and each part maps onto
Vox. Serialization is the payload profiles. Error handling is the completion
and its conditions (see "Completions"). Timeouts are a property of awaiting a
completion. Authentication belongs to the carrier (VOX-O9).
Vocabulary versioning is the version of what a payload carries, apart from the
format's own (VOX-O18). Session identity across images — which
session a remote call belongs to, and how long that holds — is a reference to
something that stays in another image, and joins the question of how such
references are carried (VOX-O15).

**A format, not a vocabulary.** Seed's Survey draws Impulse's distinction
between what values may cross and what they mean. A branch's vocabulary is the
shape of its normalized input; JSON from the browser, form parameters, and Vox
from another image are encodings that decode to it. "Vox's profiles bound the
form of what arrives; only a vocabulary bounds its meaning" (SEED-0026,
"Vocabularies and Formats"; ORIGIN-D30). Vox validates form; a receiver
validates meaning, against its own vocabulary, and that check is the
guarantee. A vocabulary needs a definition, a place, and a check, and Vox now
gives it one: an operation declares its payload's shape — its keys, the kinds
of their values, which are required — and the serving endpoint checks it before
the handler runs and reports it through `:describe`, after the `describe` that
Impulse and Seed's branches answer (VOX-0002, VOX-DRAFT-foundation-D21;
SEED-O118). Taking one vocabulary through an upgrade — operation and schema
identifiers, defaults, a policy for unknown keys, old and new peers, migrated
logs — is still to be shown.

**Input lent, not given.** A decoder could write straight from a request's
bytes into a record the branch borrows for the length of its call, with no
plist between, as a producer fills an exchange buffer that a Vox word then
names (SEED-0026, "Inside the Image: Holding a Branch's Input", the
paragraph on the scratch record; SEED-O118). The same ownership discipline
governs both: the record or buffer belongs to one party at a time.

**What else Seed asks.** Seed's Survey leaves several questions to be answered
with Vox:

- **References to objects in another image** — a record being edited, an object
  being inspected — need a form and a lifetime, and may be a profile of their
  own (SEED-O107; VOX-O15).
- **Effect classes** — safe, idempotent, or effecting, after Origin's ladder —
  decide which calls a caller may retry and a log may replay (SEED-O109;
  VOX-O17). The Foundation Plan has each operation declare its class, and
  offers a retry only where the class makes it safe (VOX-0002,
  VOX-DRAFT-foundation-D18).
- **Versions** — of a format, apart from the version of what it carries
  (SEED-O111; VOX-O18).
- **Bounds** — on a request's size and depth at each boundary (SEED-O116),
  which Vox sets for Datum.
- **Axes as Datum.** If the refactored manifestation keeps only declared data
  and structured axes, axis objects of plain data cross as sub-forms of their
  `fx` forms, and the results of passes are recomputed on arrival (SEED-0023;
  SEED-0026, "Between Images: Vox", the paragraph "A constraint on the
  refactor").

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
named, sized, and grown is open (VOX-O8). Two rules of the
architecture record's grid executive bear on the shared-memory carrier: the
shape, element type, sizes, and offsets of the data travel in the word, never
in the buffer, and on submission the sender's write access to a buffer is
withdrawn until its completion, so that it cannot change the data while it is
being read (cited, §7.7, rules 1 and 3). Before Psyche hardware, the operating
system's plans realize capabilities between processes as file descriptors
opened with reduced rights and passed over Unix-domain sockets, and between
hosts as attenuable tokens (cited, PsycheOS §7.14) — the natural ways to grant
a peer a shared region, and to authenticate a socket carrier
(VOX-O8, VOX-O9).

Rule 3 is enforced on Psyche by a principal above both peers, which revokes
the sender's write mapping; in software between peers nothing enforces it
yet. A peer that keeps a writable mapping can change a buffer after the
receiver has checked it, and Linux's seals do not close the gap, since a write
seal cannot be applied while a writable shared mapping exists (cited,
F_GET_SEALS). The shared-memory carrier must therefore choose and price its
mechanism: copy everything and give up words read in place; change page
permissions for each slot and pay the system calls; or trust the peer
explicitly and say what a compromised peer can then reach — perhaps as two
profiles, cooperative shared memory and a boundary with private or
enforceably immutable inputs, failing closed or falling back to copying where
the stronger guarantee cannot be had. A threat model of the carrier, written
before its Plan and starting from the record's rule that the only thing a peer
writes that the other acts on is a slot number checked against a fixed range,
should decide it, and a small carrier between two processes that copies every
payload should test failure and authority before shared memory is taken as
proof of the common contract (VOX-O8; VOX-DRAFT-critique-model-O4).

**Two regimes.** The architecture record places Vox's native carrier inside a
controlled reliability domain — a data centre or a building, with bounded hop
counts, a managed topology, and bounded latencies — engineered as FICON and the
Z coupling fabric are: credit-based flow control, under which "a sender
transmits only when the receiver has advertised buffer credits", so that
overrun "cannot occur by construction"; a CRC on every frame; and a completion
status for every chain. Beyond the domain, domains federate over TCP/IP, whose
loss recovery and congestion control are designed for the open Internet, and
whose sender does not learn whether the destination has room for what it sends
(cited, §8.8). Vox before Psyche spans both regimes. The in-image and
shared-memory carriers are the controlled regime in software: a bounded queue
whose admission reserves room for the completion (VOX-0002, VOX-D7) is a credit
by another name. Sockets between Seed images on different hosts are the
federated regime, Vox words carried in TCP; even there a socket carrier can
keep the domain's discipline by carrying credits end to end, as HTTP/2's and
QUIC's receivers advertise windows over their transports (cited, RFC 9113; RFC
9000), so that no word is sent without room for it at the destination. Two
things hold in both regimes. Credits prevent loss by overrun, not the failure
of a node, which the record lists among the failure modes the design still owes
(§8.8), so a completion must still be able to report that its outcome is
unknown (VOX-0002, VOX-DRAFT-foundation-D17). And a gentler regime for delivery
is not a gentler one for trust: Vox traffic is authenticated on every link and
encrypted when it leaves the box (cited, §7.7), so a word's authority is
checked inside a domain as outside it (VOX-0002, VOX-DRAFT-foundation-D20).

**Several paths.** The channel subsystem's availability came from its paths
(see "What Vox keeps"), and Psyche plans the same for its fabric. A mesh node
links to its neighbours and to its link node, the analogue of System z's I/O
drawer; the link node links to the same neighbours and, redundantly, to other
link nodes; and production link nodes are deployed in duplexed pairs, so that
no single one is a point of failure (cited, §8.3, §8.4, D35). Between two mesh
nodes there are then several routes, which the fabric chooses among beneath
unchanged words. Seed's images on Linux have no such fabric, but they can have
several ways to reach one another: an endpoint reachable by more than one
carrier — shared memory and a socket on one host, or sockets over distinct
networks between hosts — and, for images hosted by cloud providers,
connectivity targets that Seed's configuration meets through the redundancy the
providers already sell, across zones, regions, and interconnects, engaged
through their own interfaces rather than built again by Vox. What Vox itself
owes several paths is choosing a carrier, failing over, and keeping a word that
arrives by a second path from running twice (VOX-DRAFT-vox-O20). The full reach
of the model needs Psyche's fabric; before it, the aim is what Seed's
deployments can give, which also tests the plans for the fabric.

## Completions

A Vox word's outcome is a **completion**: a status, a result payload, and on
failure the detail of what failed, after the completion status of the
architecture record's fabric (cited, §8.8) and the channel subsystem's SCSW and
sense data. Before Psyche hardware, a submitted word returns a completion
object that a thread may await, with a timeout, or poll; the architecture
record names the forms `vox-submit`, `vox-await`, `vox-resolved-p`, and
`vox-cancel` (cited, §5). Failure is delivered to the waiting code as a Common
Lisp **condition** with restarts — retry, use a partial result, abort — so that
failures reach the condition system with no further code. Whose restarts they
are is a choice: the caller's own, offered on a failure that crossed as data,
as Impulse's answers cross (ORIGIN-D24); or the failing image's, held open
while the caller chooses, as Swank's debugger holds them (SEED-O108; VOX-O16).
On Psyche, a completion still in flight when the controller's state is lost
resolves to a "lost on resume" error with a `resubmit` restart (cited, §5);
before Psyche, a peer that restarts loses its in-flight words in the same way,
and what became of each is then unknown: it may have run, partly run, or never
started. A completion must be able to say so, as a status apart from failure,
and a restart that resubmits is safe only for a word whose operation is safe,
idempotent, or suppresses duplicates of its identifier (VOX-0002,
VOX-DRAFT-foundation-D17, VOX-DRAFT-foundation-D18;
VOX-DRAFT-critique-model-O2). Every word carries a deadline, propagated to the
calls a handler makes, after gRPC's (cited), and a completion that no one
awaits must not hold its carrier (VOX-0002, VOX-D7). The architecture record's
candidate `FUTURE` type would let a completion's result flow into ordinary code
and be awaited only where its value is needed (cited, §3.2, §5); the software
completion object is the design that type would implement. Intermediate
completions, after the channel's program-controlled interruption, and a word
naming another word's completion as an input — the controller-sequenced
dependencies of the record (cited, §5) — are later extensions (VOX-O19).

## Security Considerations

- **Carriers are untrusted.** The architecture record treats every link as an
  untrusted carrier, authenticating everything that crosses it (cited, §7.7).
  Shared memory on one host is protected by the operating system's permissions
  on the region; sockets between hosts need authentication and, off the host,
  encryption (VOX-O9).
- **Nothing is evaluated.** Decoding constructs only the values the profile
  allows; the printed view is read with evaluation disabled.
- **Everything is bounded.** Frames, payload depth, lengths, element counts,
  integers' sizes, and total size in octets are limited — what a payload costs,
  not only how many parts it has (VOX-0002, VOX-D11;
  VOX-DRAFT-critique-model-O6) — and a malformed frame closes the exchange with
  a structured error, as Impulse does. A limit is checked before what it bounds
  is allocated (SPECOPS-D144).
- **Canonical on reading, too.** A decoder that accepts a non-minimal LEB128 or
  a non-canonical NaN gives two encodings one value, so a hash, a signature, or
  a replay check over bytes can be evaded by re-encoding, and two decoders may
  disagree about which form is valid (SPECOPS-0016, "Security
  Considerations"). Vox's decoder should therefore refuse every form but the
  canonical one (VOX-O14).
- **A decoder should never continue past a failed check.** The manifest layer's
  `continue` and `use-value` restarts, and its `(:check nil)` option, have no
  place in a decoder of what a carrier delivers; nor does code compiled at
  `(safety 0)`, under which a field cut short would be read past its source
  (SPECOPS-O67).
- **Shared memory can change while it is read.** A word or frame read in place
  from a region a peer can write may change between a check and its use. A
  decoder of shared memory should copy a frame before decoding it, or the
  carrier should guarantee that a submitted entry is not written until its
  completion (cited, §7.7, rule 3; VOX-O8) — a guarantee software must enforce
  by a mechanism it names, or not claim (see "Carriers").
- **Authority travels with the word.** An operation table says what can run,
  not for whom or on which object, and an endpoint serving several peers holds
  the union of its handlers' authority. A word therefore carries an authority
  of its own, checked for each operation by the serving endpoint, so that the
  endpoint does not act as a confused deputy; authenticating the carrier says
  only who is connected (VOX-0002, VOX-DRAFT-foundation-D20;
  VOX-DRAFT-critique-model-O7).
- **A failure discloses a code, not internals.** A condition's class name and
  message can reveal what the caller should not see, and printing a message
  runs code; a failure crosses as a public code from a closed vocabulary, and
  its diagnostic detail stays with the serving endpoint unless it chooses to
  disclose it (VOX-0002, VOX-D8; VOX-DRAFT-critique-model-O15).
- **Names should select code only through tables.** A word's operation should
  be resolved through a table the serving endpoint keeps, never by finding a
  function or loading a system named in a payload, which Seed's Survey
  identifies as the least exposed way for a name from outside to select code
  (SEED-0026, "Security Considerations").
- **Symbols are not interned freely,** and **instances are reconstructed only by
  codecs generated for classes the receiver has enabled,** with no
  initialization method run; a function crosses only as a name the receiver
  resolves, or as source accepted under authority (above).
- **Traffic is policed by class.** On Psyche the Vox controller classifies
  traffic bound for the mesh and rate-limits each class, with protected
  priority for control traffic (cited, §7.7). A software carrier serving many
  peers needs the same separation, so that a flood of one kind of word cannot
  starve supervision.
- **Control words are authenticated as such.** Changes of the system's defense
  posture are planned to travel as authenticated Vox words to every controller
  in a subtree (cited, PsycheOS §7.12), and message-level cryptography as
  words (cited, §2.3; PsycheOS §7.3); words that change policy carry authority of their own.
- **Capabilities later.** On Psyche v2 hardware, much inline copying gives way to
  capability references — granting read authority to an object rather than
  sending a copy (cited, §4.2) — and Vox words carry capabilities minted by the
  operating system's capability service (cited, PsycheOS §4). Before that,
  Vox's v1.5 analogue is the architecture record's software global reference
  (cited, §4.4), and between processes the file descriptors and tokens of the
  operating system's prototypes (cited, PsycheOS §7.14).

## Deployment modes

Table: Vox deployment modes.

| Mode | Carrier | Character |
|---|---|---|
| In-image | In-process queues | Tests; code written independent of its peer's location; Seed's effects executor |
| One host | Shared memory | Seed instances, Origin, and Stacks exchanging data between images; bulk arrays by reference |
| Several hosts | TCP sockets | Seed instances and Origin nodes across machines, and Psyche domains federated beyond their fabric, with credits carried end to end and more than one path where the hosts offer it |
| Psyche | The Vox fabric | Mesh nodes within a controlled reliability domain, a data centre or a building: credit flow control, redundant routes through link nodes, tags inline, and capabilities in place of copies |

## What would be new work

- **The in-image stage as the first deliverable.** The abstract CLOS protocol
  and in-process queues described in "Carriers" above should be built as the
  first piece of the Vox library, in this repository. Seed's branch system
  (SEED-0009) is the first consumer: its `grow` function would submit Vox words
  to the in-image carrier, its effects would run as chains of words, and its
  decode stage would validate payloads against the Datum profile even though
  nothing is encoded, catching closures, cycles, and unbounded depth early.
  Building this as a real Vox stage rather than a Seed-only prototype keeps the
  two from drifting apart and gives Vox a production workload before any binary
  codec or shared-memory carrier exists.
- Datum validation and copying within one image, with the symbol registry and
  symbol descriptors.
- The completion object, its statuses and conditions, deadlines, and nested
  calls; chains of words as ordered batches; operations that declare their
  effect class, payload shape, and required authority.
- A carrier conformance suite with a carrier that injects faults, so that
  interfaces fixed on the in-image carrier are tested against the failures it
  cannot produce.
- A specification of the Datum encoding, in Compass's `Spec` genre, and a
  corpus of encodings and refusals derived from it by hand, ahead of the codec.
- The binary encoder and decoder for the Datum and Arrays profiles, with the
  canonical rules checked on reading as well as writing, and the printed view.
- The Vox word, completion, frame, and array-header manifests, declared in this
  repository on SpecOps's manifest layer, and the move of Datum's decoding onto
  SpecOps's recursive manifests when they are built.
- A golden test suite of canonical encodings, derived from the specification
  and intended to outlive the software implementation as the reference for the
  Vox controller.
- The shared-memory carrier: queue pairs, exchange buffers, and their lifecycle.
- The socket carrier, compatible in framing with Impulse, carrying credits end
  to end (see "Carriers").
- Carriers that reach one endpoint by more than one path, with failover.
- The Instances profile, after Arrays: a metaclass whose slot declarations
  generate a class's codec, the version check when endpoints connect, and the
  tables that resolve functions by name, with April's virtual arrays as its
  first test.
- A Seed adapter and a `grow` dispatch table; an Impulse carrier.

## Prior Art

- **IBM channel programs** — the ancestor of the Vox word: a declarative
  description of I/O carried out by an engine other than the processor (cited,
  §5). START I/O and the channel status word on System/360 (cited, System/360
  Principles of Operation); since System/370-XA, START SUBCHANNEL, the ORB, and
  the SCSW; format-0 and format-1 CCWs, command and data chaining,
  program-controlled interruption, suspend and resume, sense data, and later
  transport mode and QDIO (cited, Principles of Operation); see "Vox words and
  channel programs".
- **CBOR** (RFC 8949) — a binary data model with an extensible registry of tags
  and a deterministic encoding; the closest model for Vox's canonical rules and
  its extensible type codes. Deterministic CBOR requires the shortest form of
  every argument, which its decoders must check.
- **The Erlang External Term Format** — the closest relative: a language's own
  values encoded for transfer between nodes. Its atom table, which incoming
  atoms fill and which is never collected, is the lesson behind Vox's symbol
  policy.
- **MessagePack** — a compact binary encoding with application extension types.
- **Protocol Buffers, Cap'n Proto, and FlatBuffers** — schema-driven encodings;
  Cap'n Proto and FlatBuffers lay data out for reading in place, without
  decoding, which bears on the alignment of array blocks in shared memory
  (VOX-O12). Protocol Buffers' and Cap'n Proto's readers bound the
  depth of nesting, and Cap'n Proto the total data traversed, as SpecOps's
  recursive manifests are to (SPECOPS-0010).
- **Transit, Fressian, and EDN** — Clojure's language-native interchange, with
  extensible tagged values; Transit carries Clojure data over existing encodings.
- **cl-conspack and cl-store** — Common Lisp serialization libraries; cl-store
  serializes arbitrary objects, including instances, which is the generality the
  Instances profile deliberately constrains.
- **Java Object Serialization and Python pickle** — cautionary: reconstructing
  objects chosen by the sender has produced remote code execution, and both
  ecosystems added filters after the fact. Vox's instance codecs, generated
  only for classes the receiver enables and running no initialization methods,
  are that filter designed in.
- **Rust's serde and Python's Pydantic** — a type's serialized form derived
  from the type, so that the two coincide within one program; at the other end
  of the wire the peer has its own types (cited, PsycheStrategy §10.6). The
  Instances profile carries the same derivation across the wire, between
  images that share the class.
- **D-Bus and 9P** — typed wire formats with explicit signatures (D-Bus), and
  messages bounded by a negotiated maximum size (9P), as Impulse's framing
  already is.
- **NVMe queues, io_uring, and QDIO** — submission and completion queues shared
  between producer and consumer, the model for Vox's shared-memory carrier.
- **virtio** — the standard interface of paravirtual devices. A virtqueue's
  descriptors each name a buffer by address and length, and a flag chains a
  descriptor to the next, so that one request gathers or scatters its data over
  several buffers, as a CCW's data chaining does; available and used rings
  carry requests to the device and their completion back. On s390, virtio-ccw
  carries virtio's configuration over channel commands themselves (cited,
  virtio). The closest modern relative of a buffer reference and of the
  shared-memory carrier's rings.
- **RDMA verbs** — work requests posted to the send and receive queues of a
  queue pair, with completions reported in a completion queue; a list of work
  requests can be posted at once, and buffers are named within memory regions
  registered in advance and reached through their keys (cited, RDMA verbs). A
  precedent for queue pairs between endpoints, for posting a chain of work in
  one submission, and for buffer references checked against an authority the
  receiver granted, as capabilities would later be.
- **Remote procedure call** — Birrell and Nelson's design (cited,
  Implementing Remote Procedure Calls), and *A Note on Distributed Computing*
  (cited), which argues that a call to another address space cannot be made to
  look local, because "the hard problems in distributed computing" are partial
  failure and the lack of a central resource manager. On any carrier but the
  first, a Vox word is such a call, over queues; the field's lessons — unknown
  outcomes, duplicates, deadlines propagated to nested calls, as gRPC carries
  them (cited) — are the ones the channel lineage does not teach.
- **Erlang/OTP's supervision** — processes linked and monitored, and restarted
  by supervisors when they fail (cited, Erlang/OTP design principles): the
  actor field's answer to workers and peers that die, which bears on what
  becomes of the words a lost worker or peer held.
- **CORBA and DCOM** — distributed objects whose failure the architecture
  record ascribes to type preservation in software over type-ignorant hardware
  (cited, §1.2); see "Why Vox is not CORBA again" in "Motivation".
- **Apache Arrow** — a columnar layout for exchanging typed buffers between
  runtimes without copying, with stated alignment and padding (cited), and
  RFC 8746's tags for typed arrays (cited): the prior art for the Arrays
  profile's raw blocks.
- **Cap'n Proto's promise pipelining** — a call may name the promised result of
  an earlier call, before it resolves, as its target or argument, so that a
  chain of dependent calls costs one round trip; the idea descends from the E
  language (cited, Cap'n Proto RPC). Prior art for words that name other
  words' completions (VOX-O19; cited, §5).

## Honest Limits

- **Software Vox gives none of the hardware's guarantees.** Tags inline,
  unforgeable capabilities, and enforcement in a controller beneath the
  operating system arrive only with Psyche hardware; before it, Vox's integrity
  rests on Common Lisp's safety, careful decoding, and the host's permissions.
- **The channel-program model is borrowed, not its machinery.** The channel
  subsystem runs on dedicated processors beneath the operating system; the
  software Vox runs carriers and endpoints as ordinary threads and processes,
  and gains the model's structure, not its isolation, its performance, or its
  availability, which came from several paths to each device and the recovery
  between them. Each mechanism borrowed should be justified by what it buys in
  software, not by its lineage.
- **A chain is not a commit.** Words run forward only; when one fails, those
  before it have taken effect. Recovery is designed apart from chaining, with
  Seed (VOX-DRAFT-foundation-O6).
- **Partial failure is the substance of a protocol between processes.** On
  every carrier but the first, a word's outcome may be unknown, and no carrier
  can hide that; the interfaces are designed for it, not for the in-image
  carrier that rarely shows it.
- **Datum removes value conversion, not schemas.** Each operation still
  declares the shape of what it takes, and vocabularies still change between
  versions.
- **The Instances profile is the hard part.** Where images share a class's
  definition, the class is its own codec and a version derived from it is
  checked when they connect; between images that run different versions of a
  class, versioning is a schema-evolution problem that no encoding solves by
  itself, and it is deferred, not solved. Instances can also carry code, as
  source, which only an authority to send it makes acceptable.
- **Canonical encoding constrains extension.** Every new value kind needs a code
  and a canonical form before it can cross; there is deliberately no escape
  hatch. Once signed or stored data depends on the bytes, the rules are frozen
  for that version of the format.
- **Shared structure is not kept, and cycles are excluded** from Datum. Shared
  conses, strings, and vectors are copied apart, and graphs must be sent as
  trees with explicit references until a later profile allows labels.
- **Shared memory is one host only,** and its failure modes — a peer that dies
  holding a buffer, a region that must grow, a peer that rewrites a buffer while
  it is read — need careful handling. The last is enforced on Psyche by
  hardware and in software by nothing yet; until the carrier names its
  mechanism, it protects only against peers that keep the rule.
- **Vox's schedule and SpecOps's are coupled.** Vox's codec is built on
  recursive manifests and so waits for SpecOps's release 0.3.0, after SpecOps's
  remaining demonstrations (VOX-D1); until then Vox has its
  in-image stage but no encoding.
- **Interoperation with foreign systems** is not a goal of the first profiles,
  though Datum's small, fixed model is deliberately implementable outside Lisp.

## Relationship to Other Work

- **Psyche architecture record** (cited) — defines Vox's role and its descent
  from the channel architecture (§2.3, §5), the three things it carries, the
  payload profiles, and the binary encoding (§5); the tag vocabulary (§3.2);
  class identity across images (§3.5); the grid executive's rules for buffers
  (§7.7); and the staged, software-first development of Vox (§11).
- **Psyche operating system** (cited) — capabilities and the service that mints
  them (§4), the coupling rule between components (§7.1), defense posture,
  whose changes are carried as Vox words (§7.12), the faculties built before
  Psyche hardware (§7.14), and the Annals, which sign and store claims in Vox's
  canonical form (§8.3).
- **Psyche strategy** (cited) — counts Vox on commodity machines among the
  program's staged exams, of value on its own (§10.5, §10.9).
- **SEED-0009** — Vox's first consumer: network-transparent `grow`,
  cross-instance contact, effects as queued words, and the event log.
- **SEED-0026** — Seed's boundaries, what Seed would ask of Vox and in what
  order, and the questions of references, restarts, effect classes, symbols,
  versions, and bounds that it leaves to be answered with Vox.
- **ORIGIN-0006 and ORIGIN-0008** — Impulse's codec, framing, symbol policy, frame
  kinds, and cancellation, which Vox carries and from which it takes its
  discipline.
- **SPECOPS-0001, SPECOPS-0006, and SPECOPS-0007** — the binary manifests Vox's
  fixed structures are declared in.
- **SPECOPS-0016** — Vox's structures declared and probed as manifests, what the
  layer offers Vox and what it leaves to it.
- **SPECOPS-0010 and SPECOPS-0012** — recursive manifests, surveyed and planned,
  with Vox's Datum values among their first uses.
- **SPECOPS-0013** — SpecOps's order of format demonstrations, whose recursion
  design waits on Vox's first encoder.
- **STACKS-DRAFT-stacks** — a later consumer: catalogs served to several images,
  and change expressed as appended claims, which Datum payloads can carry.
- **VOX-DRAFT-critique-model** — the critique of this Survey's model and the
  Foundation Plan by three independent critics, to whose findings both were
  amended.

## Open Questions

### VOX-O1 — How are type codes assigned?

The architecture record structures the 8-bit tag by its upper nibble but assigns
no byte values. Should Vox assign them now, provisionally, and the architecture
record adopt them, or should both wait for a joint assignment? Which subtypes
does the numeric tower need, and which of the system-type subtypes the record
reserves for Vox word descriptors and exchange-buffer tokens does the software
format use?

**Resolution:** 2026-12-16 — resolved: answered provisionally by VOX-D12:
one-byte codes laid out on the architecture record's nibbles, held in one
table as format version 0 until the format is frozen, and offered to the
record for adoption.

### VOX-O2 — What are the canonical rules for floats?

Are NaN payloads canonicalized to one NaN, or preserved? Is negative zero
preserved? Are single floats ever widened? How do the rules interact with the
architecture record's deterministic floating-point mode, and with
implementations other than SBCL, which read every NaN alike?

**Resolution:** 2026-12-16 — resolved: answered provisionally by VOX-D13:
floats written as their bits, singles never widened, negative zero and
infinities kept, one canonical quiet NaN for each width, any other NaN refused.

### VOX-O3 — How are symbol packages registered?

How does an endpoint declare which packages' symbols it resolves, how is that
agreed between peers, and how is a symbol descriptor presented to code that
receives one? Seed weighs keywords only, registered packages, and descriptors
for its own forms (SEED-O112).

**Resolution:** 2026-12-16 — resolved: answered provisionally by VOX-D5:
each endpoint keeps a registry; external symbols of registered packages
resolve, and all other symbols cross as descriptors that are never interned.

### VOX-O4 — How does the Instances profile version classes?

What does a class version identify, how does a decoder handle an instance written
by an older or newer definition, and how are decoders registered and audited?

The first case is settled in direction (see "Payload profiles"): images that
exchange instances usually run the same code, so a version derived from the
class's wire declarations — a hash, not a number kept by hand — is compared
when two endpoints connect, and a class whose versions differ is not
exchanged. Codecs are generated from the classes a receiver enables, not
registered apart from them. Reading an instance written by an older or newer
definition of its class remains open.

### VOX-O5 — When does Vox's Datum codec move onto SpecOps's recursive manifests?

SpecOps has answered whether it should grow recursive manifests (SPECOPS-0010,
SPECOPS-0012). Vox's first codec could be a walker over one node's manifest,
written so that the move to recursive manifests is local, or wait for release
0.3.0 and be built on them directly. SpecOps's recursion design waits on the
answer (SPECOPS-O65).

**Resolution:** 2026-12-16 — resolved: answered by VOX-D1: the in-image
stage comes first, and the codec is built directly on SpecOps's recursive
manifests at release 0.3.0, with no walker.

### VOX-O6 — Should a later profile allow shared structure?

Graphs with shared structure or cycles could be carried with labels, as the
Lisp reader's `#n=` notation does. Is that worth a profile, and what bounds would
keep it safe?

April's virtual arrays give the question its first consumer: a varray tree is
often a graph, with one sub-array used in several places, and copying it apart,
as Datum copies shared structure (VOX-0002, VOX-D3), can make it exponentially
larger (see "Payload profiles", Instances). The Instances profile likely needs
labels for shared instances, bounded by the size of the labelled graph, not of
its expansion.

### VOX-O7 — What are the frame format and size limits?

The frame header's fields, the maximum frame and payload sizes, how limits are
negotiated between endpoints, and how a payload too large for a frame is carried
— in an exchange buffer, or across several frames.

### VOX-O8 — How is the shared-memory carrier organized?

How a shared region is named, sized, permissioned, and grown — whether by file
descriptors passed between processes; how queue pairs and exchange buffers are
laid out in it; how a submitted entry is protected from change until its
completion, by which mechanism and at what price, and what the carrier does
where that protection cannot be had; who may write each descriptor,
completion, and buffer in each state, how publication becomes visible, and
what proves a buffer quiescent before it is reused; and how a peer that dies
holding a buffer is detected and its buffers reclaimed.

### VOX-O9 — How are network carriers authenticated?

Before Psyche hardware, which mechanism authenticates and encrypts socket
carriers between hosts — TLS, a Noise-pattern handshake, reuse of Impulse's
handshake, or attenuable tokens — and how does it map onto identities that the
operating system's identity component will later supply?

### VOX-O10 — Does Vox replace Impulse's codec?

Should Impulse adopt Vox's binary encoding on the wire, keeping its printed form
for people, or should the printed codec remain Impulse's wire format with Vox as
one carrier among others? Either way, watch, progress, and cancellation must
keep working under load before anything is replaced (see "Vox and Impulse").

### VOX-O11 — What does a Vox word contain, and how is it versioned?

The fixed fields of a Vox word, after a CCW's — which operations the first
version defines, which flags a word carries, how words name exchange buffers and
completions — and how the word format is versioned as it grows toward the
hardware's.

### VOX-O12 — How are array blocks aligned for use in place?

Should array blocks in shared memory be aligned so that a receiving image can use
them in place, as specialized arrays, without copying? What does Common Lisp's
array model permit, and what do implementations such as SBCL require?

### VOX-O13 — Are words and frames of fixed width, or LEB128?

A CCW is a fixed record. A word in a queue in shared memory is read in place and
may be patched, which fixed widths allow; a frame on a stream suits LEB128.
Should the word and the frame differ by carrier, with a word of fixed width in
queues and LEB128 on streams, or take one form everywhere (SPECOPS-O63)?

**Resolution:** 2026-12-16 — resolved: answered provisionally by VOX-D14:
one fixed-width word layout on every carrier; frames with LEB128 lengths on
streams; LEB128 throughout Datum payloads.

### VOX-O14 — Which checks of canonical form are Vox's, and which the manifest layer's?

Refusing non-minimal LEB128, bounding an integer's value, and refusing a
fixed-width field cut short with one condition could each be done by Vox's
decoder or by an option of SpecOps's manifest layer that every canonical format
would use (SPECOPS-O62, SPECOPS-O66, SPECOPS-O67). Which does Vox need from the
layer before its decoder is trusted?

**Resolution:** 2026-12-16 — resolved: answered provisionally by VOX-D15:
Vox asks SpecOps to settle SPECOPS-O62 and SPECOPS-O67 in the layer, and checks
values, NaNs, symbols, and tags in its own conversion pass.

### VOX-O15 — How are references to objects in another image carried?

A reference to something that stays in another image needs a form, a scope, and
a lifetime, and grants access to what it names (SEED-O107). Is a reference a
profile of its own, beside a copy? What does it name — an image, an endpoint, a
key — and when is it released? How does it relate to the architecture record's
software global references and later capabilities? A session is one such
reference: a remote call to a branch belongs to a session held in another image
(SEED-O15). How does a word name the session it belongs to, how does the
serving image check that the submitter may act in it, and what happens to words
naming a session that has ended?

### VOX-O16 — Who holds a failure's restarts?

A failure can cross as data, with the caller offering its own restarts, as
Impulse's answers cross; or the failing endpoint can hold its restarts open while
the caller chooses, as Swank's debugger does, at the cost of resources held for
the wait and a peer that must understand restarts (SEED-O108). Which do Vox's
completions follow, and if both, which failures take which?

**Resolution:** 2026-12-16 — resolved: answered for the first carrier by
VOX-D8: failures cross as data, and the caller's side signals
them with its own restarts; restarts held open by the failing endpoint may be
added later.

### VOX-O17 — Does a word carry its effect class?

Origin's ladder of effects — safe, idempotent, effecting — decides which
requests may be retried, replayed, or issued automatically (SEED-O109). Should a
word, or an operation in an endpoint's table, declare its class, so that a
carrier may retry a word after a lost completion and a log may replay only what
is safe to repeat?

**Resolution:** 2026-12-27 — resolved: VOX-DRAFT-foundation-D18 has operations
declare their effect class.

### VOX-O18 — How are versions carried?

A frame carries its format's version, apart from the version of the vocabulary
in its payload (SEED-O111). Since signed and stored data depends on canonical
bytes, what changes require a new version of the format, how does a reader
treat a version it does not know, and how long must old versions be read?

### VOX-O19 — What does chaining mean?

Command chaining runs the next word when one ends. When one word of a chain
fails, are the words after it skipped, and how does their completion report it?
Are intermediate completions, after the channel's program-controlled
interruption, and a chain held and resumed, after its suspend flag, worth
defining? How do chains relate to graphs of dependent words (cited, §5)?

VOX-D10 answers this in part: chains are linear, ordered batches, and a word
that does not succeed skips the words chained after it, while those before it
keep their effect; how a commit recovers is VOX-DRAFT-foundation-O6.
Intermediate completions, chains held and resumed, and graphs of dependent
words remain open.

### VOX-DRAFT-vox-O20 — Can an endpoint be reached by more than one carrier?

The channel subsystem's availability came from path groups: a device reachable
over several channel paths, the subsystem choosing an available one, and a
chain continued over another path after a reconnection (see "What Vox keeps").
A Vox carrier is one queue pair between two endpoints, with no second path and
no failover. Should an endpoint be reachable by more than one carrier at once —
shared memory and a socket, or two sockets — so that a word can be routed
around a failed one? If so, what keeps a word from running twice when it is
resubmitted on a second path, and how does a word's identifier, and the
duplicate suppression an operation promises, span carriers
(VOX-DRAFT-critique-model-O16)?

The direction is settled (see "Carriers", "Several paths"): endpoints should be
reachable by more than one carrier, and Seed images on cloud hosts meet their
connectivity targets through the redundancy their providers offer, engaged
through Seed's configuration. On Psyche, the fabric's redundant routes through
link nodes give several paths beneath one carrier. Open are how a carrier is
chosen and failed over, and how identifiers and duplicate suppression span the
carriers of one endpoint.
