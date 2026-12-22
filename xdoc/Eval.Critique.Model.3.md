---
id:            VOX-DRAFT-critique-model
title:         "The Vox Model: Critique"
genre:         Eval
subtype:       critique
scope:         project
project:       Vox
language:      en
status:        Draft
provenance:
  assistant:   claude-opus-5-5
  session:     Independent critique of the Vox model, VOX-0001 and VOX-0002 at bcf28af, written from the documents and their sources without the design discussion
relates-to:
  - VOX-0001
  - VOX-0002
cites:
  - title:     The Psyche Architecture — A Hardware Design Record for a Tagged Lisp Computing System
    locator:   "~/src/chat/PsycheArchitecture.md, §1.1, §1.2, §1.4, §3.2, §3.3, §3.8, §5, §7.7 (rules 3 and 4), §8.8, §11; §14.2, the open questions on the FUTURE type, dependencies sequenced by the controller, and the Annals"
    external:  true
  - title:     The Psyche Operating System (name pending)
    locator:   "~/src/chat/PsycheOS.md, §7.14, §8.3, §8.4"
    external:  true
  - title:     "Strategic Positioning: Psyche in the Computing Ecosystem"
    locator:   "~/src/chat/PsycheStrategy.md, §2, §8 (risk 7), §10.7, §10.9"
    external:  true
  - title:     A Note on Distributed Computing
    locator:   "J. Waldo, G. Wyant, A. Wollrath, S. Kendall, Sun Microsystems Laboratories SMLI TR-94-29, November 1994; §3 'Déjà Vu All Over Again', §4.3 'Partial failure and concurrency', and the section 'The Myth of Quality of Service' (copy at doc.akka.io/libraries/misc/smli_tr-94-29.pdf, consulted December 2026)"
    external:  true
  - title:     CICS Transaction Server for z/OS
    locator:   "IBM Documentation, CICS TS 5.6.0, 'Unit of work recovery'; CICS TS 6.x, 'Maintaining data integrity' (consulted December 2026)"
    external:  true
  - title:     Sagas
    locator:   "H. Garcia-Molina and K. Salem, Proceedings of ACM SIGMOD 1987, pp. 249-259, doi:10.1145/38713.38742; the abstract and section 5 of Princeton CS-TR-073-87"
    external:  true
  - title:     z/Architecture Principles of Operation (SA22-7832)
    locator:   "SA22-7832-10, chapter 1, 'Input and Output': 'Channel Subsystem', 'Channel Paths', and the I/O facilities of 370-XA (path management, dynamic reconnection)"
    external:  true
  - title:     Common Lisp HyperSpec
    locator:   "§3.2.4.4 Additional Constraints on Externalizable Objects; §12.1.3.2 Rule of Canonical Representation for Rationals; Function APPEND; Constant Variable MOST-POSITIVE-FIXNUM"
    external:  true
  - title:     "UTF-8, a transformation format of ISO 10646 (RFC 3629)"
    locator:   "§3, the prohibition of U+D800 to U+DFFF and the requirement to protect against decoding invalid sequences"
    external:  true
  - title:     "Concise Binary Object Representation (CBOR), RFC 8949"
    locator:   "§3.4.3 Bignums (preferred serialization never uses a bignum for a basic integer); §4.2.1 Core Deterministic Encoding Requirements"
    external:  true
  - title:     Babel
    locator:   "Quicklisp distribution of 2023-02-14 (babel-20230214-git); babel:string-to-octets and babel:octets-to-string with :utf-8, run under SBCL 2.3.4 in December 2026"
    external:  true
  - title:     SBCL 2.3.4
    locator:   "x86-64 Linux; char-code-limit, code-char, most-positive-fixnum, sb-ext:string-to-octets"
    external:  true
  - title:     Apache Arrow Columnar Format
    locator:   "arrow.apache.org/docs/format/Columnar.html, 'Buffer Alignment and Padding' and 'Serialization and Interprocess Communication (IPC)' (consulted December 2026)"
    external:  true
  - title:     Apache Arrow C Data Interface
    locator:   "arrow.apache.org/docs/format/CDataInterface.html, 'Rationale' and 'Goals' (consulted December 2026)"
    external:  true
  - title:     io_uring_enter(2)
    locator:   "Linux man-pages, man7.org, the flags IOSQE_IO_LINK and IOSQE_IO_HARDLINK (consulted December 2026)"
    external:  true
  - title:     Learnings from kCTF VRP's 42 Linux kernel exploits submissions
    locator:   "Google Security Blog, June 2023, security.googleblog.com/2023/06/learnings-from-kctf-vrps-42-linux.html, the section 'Limiting io_uring'"
    external:  true
  - title:     "gRPC: Deadlines"
    locator:   "grpc.io/docs/guides/deadlines/, on propagating a deadline from an incoming call to an outgoing one (consulted December 2026)"
    external:  true
  - title:     The Confused Deputy (or why capabilities might have been invented)
    locator:   "N. Hardy, ACM SIGOPS Operating Systems Review 22(4), October 1988, pp. 36-38, doi:10.1145/54289.871709; the paragraph beginning 'The fundamental problem'"
    external:  true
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
  - VOX-DRAFT-critique-model-O13
  - VOX-DRAFT-critique-model-O14
  - VOX-DRAFT-critique-model-O15
---

# The Vox Model: Critique

This critique attacks the Vox model as the Vox Survey
([VOX-0001](Survey.Vox.md)) describes it and the Foundation Plan
([VOX-0002](Plan.Foundation.md)) decides it: Vox words after IBM's channel
command words, the payload profiles, the canonical encoding, carriers,
completions, and security. It looks for where the model's reasoning fails,
where its design will break, where better alternatives exist, and what it has
not considered, and it answers the steward's questions: what the model's weak
points and blind spots are, whether it anticipates the direction of the
industry, and which pitfalls to watch for. Its findings are open questions
for the steward to dispose of; it decides nothing.

## Method

**The target.** `doc/Survey.Vox.md` (VOX-0001) and `doc/Plan.Foundation.md`
(VOX-0002) at commit `bcf28af` ("assign doc/Plan.Foundation"); the working
tree was clean at that commit when they were read. The scope is the model as
VOX-0001 describes it and VOX-0002's accepted decisions, VOX-D1 to VOX-D16.
The Psyche architecture record's own Vox model is context and evidence, not a
target; where a finding bears on it, the Synthesis says so. No Vox code
exists yet, so no code is pinned.

**The stance** is a red team working from a pre-mortem: suppose that, two
years from now, Seed's branches call one another through Vox within one image
and across hosts, Origin carries Impulse over it, and the Annals sign its
bytes — and Vox has become the part that breaks, or one more serialization
library that nobody would choose on its merits. What in today's documents
caused that?

**Independence.** The critic had no part in the design discussion behind the
targets and did not seek it; it read only the documents, the sources they
cite, and the sources named below. It is not, however, independent of the
targets' assistant: the targets' provenance names `claude-opus-5-5`, the same
model that wrote this critique, so the two may share blind spots. To offset
that, every finding rests on a decision record, a section of the program's
other records, an external source fetched and read for this critique, or an
experiment, and the targets' claims are tested against the program's own
records rather than against the critic's expectations.

**The evidence standard.** Each finding's evidence names a Compass identifier
and section, a `cites:` title with its locator, or the experiment below, and
says how it supports the objection. External sources were fetched in December
2026 and their quotations checked against them. An objection without such
evidence is not a finding; the Synthesis lists those as seeds, with what
would settle them.

**The experiment.** Three claims about Common Lisp's data were checked on
SBCL 2.3.4 (x86-64 Linux) with Babel from Quicklisp's distribution of
2023-02-14, the library VOX-D2 names for UTF-8:

```lisp
(code-char #xD800)                                 ; => a character (char-code-limit is #x110000)
(babel:string-to-octets (string (code-char #xD800)) :encoding :utf-8)
                                                   ; => #(237 160 128), i.e. ED A0 80
(babel:octets-to-string #(237 160 128) :encoding :utf-8)
                                                   ; signals "Illegal :UTF-8 character starting at position 0"
(sb-ext:string-to-octets (string (code-char #xD800)) :external-format :utf-8)
                                                   ; signals "Unable to encode character 55296 as :UTF-8"
most-positive-fixnum                               ; => 4611686018427387903, i.e. 2^62 - 1
(let* ((base (list :x 1))
       (a (append (list :a 1) base))
       (b (append (list :b 2) base)))
  (eq (cddr a) (cddr b)))                          ; => T
(destructuring-bind (&key symbol) '() symbol)      ; => NIL
(destructuring-bind (&key symbol) '(:symbl "ACME") symbol)
                                                   ; signals SB-KERNEL::DEFMACRO-LAMBDA-LIST-BROKEN-KEY-LIST-ERROR
```

**Left unexamined:** listed in the Synthesis.

## The Shared Scenario

**S1 — Branches calling branches.** A Seed content branch calls a clipboard
branch through `grow` from inside its own handler, first within one image,
then across images (SEED-0009, "Clipboard and history as branches"; VOX-0002,
"Goals").

**S2 — A commit that fails halfway.** A branch's act phase succeeds and its
five queued effects are submitted as a chain at commit; the third fails
(VOX-D16; SEED-O14).

**S3 — A peer that disappears.** A word is submitted over the shared-memory
or socket carrier, and the serving image crashes, restarts, or is cut off
before its completion is read.

**S4 — A hostile or careless peer.** A peer on a socket carrier, or another
process on the shared region, sends payloads within every stated limit but
chosen to cost the receiver as much as possible.

**S5 — A signature read years later.** An Annals claim, signed over Vox's
canonical bytes, is verified by a different implementation: another Lisp,
the Psyche hardware, or a verifier on a commodity system (PsycheOS §8.3,
§8.4).

**S6 — Two versions at once.** Two images run different versions of a branch,
or of a package whose symbols cross, during a rolling update.

**S7 — Bulk arrays between images.** A chart's data, a large `double-float`
array, crosses between images on one host and then to a tool on another.

## The Rubric

Table: The qualities the model is judged against, and what holding up means for each.

| Code | Quality | Holding up means |
|---|---|---|
| C1 | Fidelity to the thesis | The model delivers the property it is justified by: types preserved, no format designed per interface |
| C2 | Failure semantics | Every outcome a caller can observe, including "unknown", is named; a retry is safe by construction or not offered |
| C3 | Composed work | A chain, and a commit made of several words, has defined all-or-nothing or compensating behaviour |
| C4 | Boundedness | Everything a peer can make the receiver spend is bounded before it is spent |
| C5 | Canonical form | One value has one encoding across implementations and over time, and one encoding one value across receivers |
| C6 | Independence from one implementation | The format can be implemented, and checked, from a document |
| C7 | Authority | What a word may cause is limited by authority it carries or that is checked for it, not by where it came in |
| C8 | Lineage that earns its keep | Each borrowed mechanism brings the property it had in its original setting, and the relevant modern prior art is weighed |
| C9 | Liveness | The default configuration cannot deadlock on the patterns the first consumer uses |

## Findings

### VOX-DRAFT-critique-model-O1 — Datum carries plain data, not typed objects, so the per-interface format the model is meant to retire returns as an unchecked plist vocabulary

**Rationale:** The steward's case is that conventional systems serialize
between modules with JSON, CSV, and protocol buffers, designing "bespoke JSON
formats for every API", and that Vox replaces them with "a single format and
protocol that preserves types in transit", whose translation "is
deterministic and works the same way for all Lisp data". VOX-0001 makes
serialization "the redundant mechanism to derive" ("Motivation") and bounds
what crosses by payload profiles, Datum first ("Payload profiles"). VOX-D3
fixes Datum as integers, ratios, floats, characters, strings, keywords, `T`,
`NIL`, symbols of registered packages and their descriptors, proper lists,
and general vectors, and refuses structures and instances. The Instances
profile, which would carry a program's own classes, is "a defined extension,
off unless enabled", and its versioning "is deferred, not solved" (VOX-0001,
"Honest Limits").
**Objection:** What crosses under the only profile the Plan builds is JSON's
data model with exact numbers, characters, and symbols added. A program's own
types do not cross: they are taken apart into keyword lists on one side and
rebuilt on the other by code written for each operation. That is the
per-interface format the steward means to retire, under another name. Vox
fixes the syntax of the plist and leaves its schema — which keys, which kinds
of value, which are required — to each handler, unchecked, as a JSON API
leaves the shape of its objects. The Plan's own sketch shows it: the `:quote`
handler takes its payload apart with `destructuring-bind (&key symbol)`,
which gives `NIL` for a missing key without complaint and, for a misspelt
one, signals an implementation-internal error that crosses as a generic
failure (Method, the experiment). VOX-0001 concedes the point for Seed — "Vox
validates form; a receiver validates meaning, against its own vocabulary, and
that check is the guarantee" — but nothing in the model gives a vocabulary a
definition, a place, or a check. Under S1 and S6 a key renamed between two
versions of a branch is schema drift that Vox neither detects nor reports,
which is the fracture point the program's strategy says typed transport
removes. What Vox does remove is real but narrower: lossy numbers, strings
standing in for symbols, and escaping designed per format (C1).
**Evidence:** VOX-0002, "A sketch of use" (the handler's
`destructuring-bind`), and the experiment in Method; VOX-D3; VOX-0001, "Vox
and Seed", the paragraph "A format, not a vocabulary"; SEED-0026,
"Vocabularies and Formats" ("Vox's profiles bound the form of what arrives;
only a vocabulary bounds its meaning") and "Inside the Image" (the vocabulary
"then has one definition and several representations", a definition Seed
does not yet have, SEED-O118). Against these stand the program's claims:
*Strategic Positioning*, §2 ("when typed objects cross every boundary intact,
mismatches of representation — parsing, schema drift, lost type information
… — cannot arise") and §10.9, whose exam for this stage is to carry "typed
objects between images … with no conversion at the boundaries"; *The Psyche
Architecture*, §1.2 ("no API contract to keep synchronized between client and
server"). Seed's own plan is "sending the `fx`/`dx` data as Datum and
rebuilding the manifestation on the receiving side" (SEED-0009, "Payload
profiles and what crosses the wire"): a conversion at each end.
**Severity:** high
**Seed:** Give the vocabulary a home in Vox. `define-operation` could declare
its payload's shape — keys, kinds of value, required and optional, open or
closed — checked by the serving endpoint before the handler runs and reported
by a `describe`, after Impulse's mandatory `describe` (SEED-0026, "What Origin
adds"; SEED-O118). And restate the claim in VOX-0001, and the strategy's exam,
as what Datum gives: one syntax and exact values at every boundary between
Lisp images, with schemas still to be declared.

### VOX-DRAFT-critique-model-O2 — The model has no account of partial failure: no outcome "unknown", a retry restart offered blind, and identifiers that suppress no duplicates, fixed on a carrier that cannot fail

**Rationale:** VOX-D7 keeps submission and outcome apart, with timeouts on
both. VOX-D8 has failures cross as data and be signalled on the caller's side
as `vox-remote-error`, with the restarts `retry-submission`, `use-value`, and
`abort`, and admits that retrying a word whose effect accumulates "may repeat
the effect", so that "the caller answers for the consequence" until effect
classes are declared (VOX-O17). VOX-D6 gives every word an identifier. The
in-image carrier comes first because Seed needs it now, and "all of it fixes
interfaces that every later carrier must keep" (VOX-0002, "Problem"); a
carrier conformance suite, and later a loopback carrier that encodes every
word, keep later carriers to the same behaviour ("Testing every carrier
alike"). VOX-0001 describes `grow` across images as one where "Handlers do
not change" ("Vox and Seed").
**Objection:** The statuses the Plan names — `:failed`, `:cancelled`,
`:skipped`, and success — each assert what happened. On every carrier after
the first, the commonest bad outcome is that the caller cannot know: the word
may have run, partly run, or never arrived (S3). The Plan has no status for
that; no rule for what `abort`, after a timed-out `vox-await`, means for the
word it leaves pending; and nothing on whether a word's identifier is unique,
by whom, for how long, or whether a serving endpoint suppresses a duplicate —
the one mechanism that makes `retry-submission` safe for a word with effects.
Waldo and his colleagues' cautionary example is this design: a queue of
values whose caller, after time-outs, retries until it succeeds, and finds
requests processed "two, three, four, or more times", which only adding
request identifiers to the protocol can fix. Meanwhile the in-image carrier on
which the interfaces are fixed cannot lose a word, deliver one twice, or
outlive its peer, and the loopback carrier only encodes and decodes; neither
exercises partial failure, so the conformance suite will certify the
interfaces against the one case that never occurs in it. "Handlers do not
change" is the claim the Note argues cannot hold: partial failure belongs in
the interface, not in an implementation's quality of service (C2).
**Evidence:** VOX-D6, VOX-D7, VOX-D8, and VOX-D10 (the statuses); VOX-0002,
"Problem" and "Testing every carrier alike"; VOX-0001, "Completions" ("a peer
that restarts loses its in-flight words in the same way", with a `resubmit`
restart) and "Vox and Seed". *A Note on Distributed Computing*, §4.3, and "The
Myth of 'Quality of Service'" (the queue: "The only way to fix this is to
change the protocol to add request IDs"). The architecture record lists the
same gaps for its fabric as design work "the claim implies": a link lost
mid-chain, a node failing while others hold its capabilities (*The Psyche
Architecture*, §8.8, "Failure modes the design still owes").
**Severity:** high
**Seed:** Add an outcome-unknown status, distinct from `:failed`; make a
word's identifier a key for suppressing duplicates, with a stated scope and
window at the serving endpoint; offer `retry-submission` only for operations
declared safe or idempotent (VOX-O17), and otherwise a restart that asks the
serving endpoint what became of the word; and add a carrier that injects
faults — drop, delay, duplicate, reorder, peer death — to the conformance
suite before the interfaces are frozen.

### VOX-DRAFT-critique-model-O3 — A chain cannot carry a commit: it runs at one endpoint, and on failure it skips the rest, where the syncpoint it is modelled on completes or backs out

**Rationale:** VOX-D10 makes chains linear and carries them out in order on
one worker; if a word fails or is cancelled, every word after it completes
`:skipped`, because "a chain's later steps usually depend on its earlier ones,
as Seed's effects do". VOX-D16 has Vox deliver a worked effects executor:
"effects queued as words during an act phase, submitted as a chain at commit,
and discarded if the act fails". VOX-0001 frames these effects through CICS —
"effects are channel command words that the executor submits at commit" —
and calls the executor "Vox's first channel subsystem" ("What the lineage
asks of the software Vox"; SEED-0009, "Effects as queued words").
**Objection:** The executor handles the case that needs no help — the act
fails, nothing is submitted — and leaves the case that does. When the third
of five effects fails at commit (S2), the first two have happened, the last
three are skipped, and the branch has committed a state that is neither the
old one nor the intended one. That is the opposite of a syncpoint. In CICS a
unit of work "is the atomic component of the transaction in which any changes
made either must all be committed, or must all be backed out", and one that
fails during commit is not abandoned: a copy of it "is shunted to await retry
of the commit process". Skipping is the one policy CICS does not have. Two
further limits bite once effects leave the image. A chain is submitted to one
carrier and run by one worker, so effects aimed at several endpoints — a file
service, another branch, a log — cannot be one chain at all. And in this Plan
a chained word cannot use an earlier word's result, since buffer references
pass through unchanged and dependencies between words are deferred, so a
chain is a batch with an abort, not a program. Seed knows the gap: SEED-O14
asks "what happens when an effect fails during execution, after act has
already committed". VOX-D10 presents a partial answer to it as the channel
model's (C3).
**Evidence:** VOX-D10, VOX-D16; VOX-0001, "What the lineage asks of the
software Vox"; SEED-0009, "Effects as queued words" ("Neither system undoes an
effect that fails partway through execution") and SEED-O14. *CICS Transaction
Server for z/OS*, "Unit of work recovery" (the atomic unit; commit-failed
units shunted for retry) and "Maintaining data integrity". io_uring, whose
linked submissions are the nearest current form of a chain, offers both
policies — a link that severs on failure and a hard link that "doesn't sever
regardless of the completion result" (*io_uring_enter(2)*, `IOSQE_IO_LINK` and
`IOSQE_IO_HARDLINK`) — where VOX-D10 weighed only skipping against
continuing.
**Severity:** high
**Seed:** A Plan for commit, written with Seed: either sagas, in which each
effect is paired with a compensating word run in reverse order when a later
one fails (*Sagas*), or effects made idempotent and retried to completion
from a durable queue, as CICS retries a failed commit; a policy chosen per
chain (sever, continue, compensate); and a coordinator for effects that span
endpoints.

### VOX-DRAFT-critique-model-O4 — The reliability credited to the channel model comes from machinery the model leaves out; what it keeps is remote procedure call over queues, and that field's prior art is missing

**Rationale:** The steward chose the CCW pattern "because it was designed as
an autonomous I/O framework for a computer system designed to offer high
throughput with the best possible reliability and availability". VOX-0001
keeps four things from it — a descriptor carried out by another engine,
chains that save round trips, precise status for every operation, and
independence from transport ("What Vox keeps") — and departs from it by
making operations semantic, resolved "by the endpoint that serves it,
wherever that endpoint is" ("Where Vox departs"). Its Honest Limits concede
that the software Vox "gains the model's structure, not its isolation or its
performance".
**Objection:** The channel subsystem's availability did not come from the
CCW. It came from path management — a device reachable over as many as eight
channel paths, the subsystem choosing an available one and managing busy
conditions — from dynamic reconnection, which lets a device continue "a chain
of commands" on any path it can reach, from path recovery, and from dedicated
processors. A Vox carrier is one queue pair between two endpoints (VOX-D6,
VOX-D9), with no second path, no failover, and no recovery. The Honest Limits
name isolation and performance as what the software Vox loses, but not
availability, which is the property the steward chose the model for. Of what
is kept, device independence is the one thing the Survey admits the channel
interface "never had across device types", and an operation named by a
keyword and resolved through the server's table is a remote procedure call.
The lineage therefore supplies vocabulary — chains, status apart from sense
data, program-controlled interruptions, suspend and resume — while the
problems the software Vox will meet are those of remote procedure call
(VOX-DRAFT-critique-model-O2, VOX-DRAFT-critique-model-O3,
VOX-DRAFT-critique-model-O5), whose literature VOX-0001's Prior Art does not
weigh: not the Note on Distributed Computing, not CORBA, which the
architecture record itself names as the precedent for typed transport in
software (§1.2), and not the propagation of deadlines in current RPC systems
(C8).
**Evidence:** *z/Architecture Principles of Operation*, chapter 1 (path
management and dynamic reconnection among the I/O facilities of 370-XA; "as
many as eight different channel paths" to a device); *The Psyche
Architecture*, §8.8 (Z's "path groups, alternate pathing, sysplex failure
isolation", of which "Psyche would need analogs"); VOX-0001, "What Vox
keeps", "Where Vox departs", "Honest Limits", and "Prior Art"; VOX-D6,
VOX-D9; *gRPC: Deadlines* (a deadline propagated from an incoming call to an
outgoing one).
**Severity:** medium
**Seed:** Keep the channel vocabulary, but justify each borrowed mechanism by
the property it buys in software; add the failure semantics of RPC and actor
systems to the Prior Art; and decide, for the shared-memory and socket
carriers, whether an endpoint may be reached by more than one carrier — the
software counterpart of a path group.

### VOX-DRAFT-critique-model-O5 — One worker per endpoint, with blocking submission and awaiting, deadlocks the nested calls Seed's branches make, and nothing bounds a handler's time

**Rationale:** VOX-D9 has the serving endpoint run "a bounded set of worker
threads, one by default", taking words in order; a full submission queue makes
`vox-submit` wait within its timeout; and tests may run a carrier in an
immediate mode, in which the handler runs on the submitting thread. VOX-D7
rejects callbacks so that failures reach the caller's own handlers, and gives
`vox-await` a timeout that "leaves the word pending". The Plan's first goal is
that "Seed's branches can call one another" through the in-image carrier
(VOX-0002, "Goals").
**Objection:** A branch calls another through `grow` from inside its own
handler, as content branches call the clipboard and history branches, and a
commit's effects may call branches too (S1). With one worker, a handler on an
endpoint that submits a word served by the same endpoint and awaits it is
waiting on a word queued behind itself; the same holds for any cycle of calls
longer than the pool, and for a handler that submits into its own endpoint's
full queue. The wait ends only at the timeout, as a `vox-timeout` that
reports a deadlock as slowness, and the word stays pending, to run later after
its caller has given up (VOX-DRAFT-critique-model-O2). Immediate mode runs the
nested handler on the caller's thread and so cannot deadlock: the mode offered
to tests is the one that hides the fault. Separately, nothing bounds how long
a handler runs, and no caller's deadline reaches it — `vox-cancel` does
nothing once a word has started — so on a one-worker endpoint one slow handler
stops every word behind it (C9).
**Evidence:** VOX-D7, VOX-D9; VOX-0002, "Goals"; SEED-0009, "Clipboard and
history as branches" (`grow` called from a content branch) and "Effects as
queued words" (calling other branches is an effect); *gRPC: Deadlines*.
**Severity:** medium
**Seed:** Decide reentrancy explicitly: run a word that a handler submits to
its own endpoint on the submitting thread, or let a waiting worker serve
other words, or refuse synchronous calls to oneself and say so; carry a
deadline in the word and make it visible to the handler; and add nested and
cyclic calls on the threaded carrier to the conformance suite.

### VOX-DRAFT-critique-model-O6 — Authority has no place in a word: authentication belongs to the carrier, and authorization to nothing

**Rationale:** VOX-D6 gives a word an identifier, an operation named by a
keyword, a Datum payload, buffer references, and flags, and resolves the
operation through the serving endpoint's table, so that a name from outside
selects code only through that table. VOX-0001 assigns authentication to the
carrier ("Vox and Seed"; VOX-O9), expects buffer references to become
capabilities later ("The correspondence"), and requires words that change
policy to "carry authority of their own" ("Security Considerations"). VOX-D5
notes that "endpoints in one image may serve different peers".
**Objection:** An endpoint that serves several peers holds the union of the
authority its handlers need, and a word arrives with no authority of its own,
only the carrier it came by. Whatever a handler does, it does with the
endpoint's authority on behalf of whichever peer asked: the confused deputy,
which Hardy traces to a designator travelling without the authority to use
it. Authenticating the carrier answers who is connected, not whether this
peer may invoke this operation on this record, and a word relayed by an
intermediate endpoint (S1) loses even that. The architecture record's word
carries "references and capabilities" (§5); Vox's has no field for authority,
and VOX-D14 fixes the word's layout before such a field is designed. Adding
authority to a fixed-width word, and to every handler's signature, is the
change hardest to make once Seed, Origin, and Stacks have adopted the protocol
(C7).
**Evidence:** VOX-D5, VOX-D6, VOX-D14; VOX-0001, "Security Considerations"
and "Vox and Seed"; *The Psyche Architecture*, §5 (the word's "references and
capabilities") and §7.7 (a Linux cell's queue pair "limited to capabilities
granted to the Linux cell"); *The Psyche Operating System*, §7.14 (capabilities
between processes and hosts as attenuable tokens, "checked by the receiving
service"); *The Confused Deputy*.
**Severity:** medium
**Seed:** Reserve a field for authority in the word now — a token or
capability reference, checked per operation by the serving endpoint, and
empty in the in-image stage — and let `define-operation` declare the
authority an operation requires, so that Charter's tokens (PsycheOS §7.14)
can fill it later without a change of format.

### VOX-DRAFT-critique-model-O7 — The Datum limits bound counts, not size: strings, bignums, and ratios escape them

**Rationale:** VOX-0001 bounds Datum in "depth, length, and total size"
("Payload profiles") and requires that a limit be "checked before what it
bounds is allocated" ("Security Considerations"). VOX-D11 sets the defaults —
a depth of 64, 65,536 elements in a list or vector, 1,048,576 characters in a
string, and 1,048,576 values in all, provisional until measured — and holds
that "the in-image stage must refuse what the codec would refuse". VOX-D15 has
the decoder check "integers' values against its limits".
**Objection:** No default bounds size. Unless a string's characters count as
values, which VOX-D11 does not say, a payload of a million strings of a
million characters each passes every limit: on the order of 10^12
characters, some four terabytes in SBCL's strings, which `copy-datum` copies
whole (VOX-D4) before any handler sees it. An integer is one value however
large, VOX-D11 gives no limit on its magnitude for VOX-D15 to check against,
and SpecOps's layer bounds an LEB128's units, not its value; a ratio is two
such integers. The codec will have SpecOps's budget of units on each read,
but the in-image stage, which Seed uses first and which must refuse what the
codec refuses, has no counterpart (S4, C4).
**Evidence:** VOX-D4, VOX-D11, VOX-D15; VOX-0001, "Payload profiles" and
"Security Considerations"; SPECOPS-0016, "Security Considerations" ("An
integer's value is not bounded") and SPECOPS-O66.
**Severity:** medium
**Seed:** Add a limit on total size to the profile — in encoded octets, or in
characters and integer bits — checked by `check-datum` and set from the same
value as the codec's read budget; a limit on an integer's length in bits; and
a sentence saying whether characters count toward "values in all".

### VOX-DRAFT-critique-model-O8 — Symbol resolution makes a payload's meaning depend on the receiver's registry, and a failure to resolve is silent

**Rationale:** VOX-D5: keywords, `T`, and `NIL` always resolve; each endpoint
keeps a registry of packages; an external symbol of a registered package
crosses as itself, and any other symbol as a `symbol-descriptor`, never
interned; "The receiving endpoint's registry decides". The rule keeps senders
from filling the symbol table, the lesson of Erlang's atom table, and lets
Seed send the names of Classic's classes (SEED-O112).
**Objection:** The same bytes decode to different values at different
receivers, and at one receiver over time. A symbol exported by the sender's
version of a package but not the receiver's, or one from a package not yet
registered, arrives as a descriptor; no error is signalled, and a handler
that compares with `eq` or dispatches with `case` on the symbol it expects
simply takes another branch (S6). Canonical bytes are promised to make Seed's
event log "replayable" (VOX-0001, "Vox and Seed"), but a replay decodes under
the registry in force when it runs, so a log replayed after a package has been
registered, or a symbol exported, yields different values from those it held
when written. Nor does the Plan say whether a descriptor re-encodes to the
same bytes as the symbol it names, which decides whether a payload relayed
through an image that lacks the package keeps its hash and signature
(VOX-0001, "Canonical bytes outlive their writers"; S5). This is schema drift
again (VOX-DRAFT-critique-model-O1), in the one place where Vox does resolve
meaning (C5).
**Evidence:** VOX-D5; VOX-0001, "Payload profiles" (the paragraph on
symbols), "The encoding", and "Vox and Seed" (the event log); SEED-O112.
**Severity:** medium
**Seed:** Fail closed by default — an endpoint refuses a symbol it cannot
resolve unless the operation declares that it accepts descriptors; specify
that a descriptor and the symbol it names encode identically; and have an
event log record the registry under which each entry was decoded, or log
descriptors only.

### VOX-DRAFT-critique-model-O9 — Type codes laid out on Psyche's tag families carry one implementation's representation into a canonical format

**Rationale:** VOX-D12 assigns one-byte codes "laid out on the record's
nibbles: kinds the record treats as immediates or system types under upper
nibbles 8 to B, heap-reference kinds under 0 to 7", because "the software
format is the hardware's in draft", and offers them to the architecture
record for adoption. VOX-0001's table gives the fixnum an immediate code and
the bignum a heap-reference one ("The encoding").
**Objection:** A tag says how a value is held in a heap — immediate or boxed,
header or cons — and a wire format needs to say only what the value is. The
difference bites first on integers. Whether 2^62 is a fixnum depends on the
implementation: the standard requires only that `most-positive-fixnum` be at
least 2^15 − 1; it is 2^62 − 1 on SBCL for x86-64; and a Psyche register
"carries a full 64 bits of data" because its tag is kept apart. An encoder
that chooses the fixnum code by the value's Lisp type therefore gives one
value two encodings across implementations, breaking the canonical rule the
format rests on, and the golden encodings with it (S5). Neither VOX-D12, nor
VOX-D13, nor the Survey fixes a boundary independent of the implementation,
and SpecOps's probe has a `:fixnum` tag and no bignum. CBOR, the Survey's
model for canonical rules, puts the boundary at a width of the format, not of
any implementation, and never uses a bignum where a basic integer will do.
The coupling also runs the other way: once signed data depends on the codes
(VOX-O18), the architecture record's tag assignment, which serves the tag
ALU's classifier and dispatch (§3.3), inherits a constraint from a wire
format (C5).
**Evidence:** VOX-D12; VOX-0001, "The encoding" (the table of value kinds);
*Common Lisp HyperSpec*, `most-positive-fixnum`; the experiment in Method;
*The Psyche Architecture*, §3.2, §3.3, and §3.8; SPECOPS-0016, "A walker over
a node, today" (the probe's `:fixnum` branch) and "Honest Limits" (bignums
not probed); *Concise Binary Object Representation (CBOR), RFC 8949*, §3.4.3.
**Severity:** medium
**Seed:** Define the wire's value kinds apart from the tags — one integer
kind, written minimal, whatever its size, and likewise one kind per float
format regardless of boxing — and keep the mapping to Psyche's tag families
as a table in the promised Reference, so that each can change without the
other.

### VOX-DRAFT-critique-model-O10 — The format has no specification apart from its implementation, and the decision against a walker discards the second implementation that could check it

**Rationale:** The architecture record calls the binary word format "the
hardware specification" and its test suite "the hardware's golden reference"
(§11). VOX-D12 keeps the code assignment as "one table in Vox's source, later
described in a Reference"; the codec's step ends in "golden encodings: a file
of values, their canonical bytes, and their printed forms … meant to outlive
the implementation" (VOX-0002, "The codec's step"). VOX-D1 builds the codec
directly on SpecOps's recursive manifests and writes no walker, since a
walker first "would be written twice".
**Objection:** A file of encodings produced by an implementation records what
that implementation does, mistakes included; it is not a document against
which the implementation can be found wrong. The readers that must agree with
Vox's bytes are not all this Lisp library: the Vox controller in FPGA logic;
the Annals' verifiers, which replicate logs "over TLS to commodity systems"
and hold signatures over "the same bytes" (S5); and the hosted languages,
whose bindings "convert their data to and from Vox payloads". The program's
own remedy for a core everything depends on is "an open specification that
allows independent implementations". Built through another project's macro
layer, the reference's behaviour at the edges — which LEB128 forms it
accepts, which truncations it catches — is partly SpecOps's and still open
there (SPECOPS-O62, SPECOPS-O67). And the walker VOX-D1 declines is the
cheapest second implementation there will be: written once and kept as a test
oracle, it would let the golden file be checked rather than merely recorded
(C6).
**Evidence:** VOX-D1, VOX-D12; VOX-0002, "The codec's step"; *The Psyche
Architecture*, §11; *The Psyche Operating System*, §8.3 and §8.4; *Strategic
Positioning*, §8 (risk 7) and §10.7; SPECOPS-0016, "What the layer offers
Vox, and what it leaves".
**Severity:** medium
**Seed:** A Spec, in Compass's `Spec` genre with RFC 2119 language, of the
Datum encoding and its canonical rules, written before the golden file and
the source of it; and a small walker kept beside the manifest codec as a
differential oracle.

### VOX-DRAFT-critique-model-O11 — Datum is defined by Lisp's types, not by what the wire can carry: the in-image stage accepts strings the codec cannot encode

**Rationale:** VOX-D3 accepts characters and strings without further
condition. VOX-0001 writes strings as UTF-8 ("The encoding"), and VOX-D2 takes
Babel for it, as SpecOps's WebAssembly module does (SPECOPS-D161). VOX-D11
requires the in-image stage to refuse what the codec would refuse, and
VOX-0001 requires the encoding to be canonical on reading as well as on
writing.
**Objection:** A Common Lisp character need not be a Unicode scalar value. On
SBCL, `(code-char #xD800)` is a character, a lone surrogate, and a string
holding it passes VOX-D3. UTF-8 cannot encode it: RFC 3629 "prohibits
encoding character numbers between U+D800 and U+DFFF", and decoders "MUST
protect against decoding invalid sequences". Babel encodes the string anyway,
to the octets `ED A0 80`, and then refuses to decode its own output (Method,
the experiment). A payload that the in-image carrier accepts and delivers is
thus written by the codec as invalid UTF-8 and refused by Vox's own decoder —
or, with a lenient decoder, read back as something else. The same seam shows
at other edges. VOX-D3 copies a NaN with whatever payload it holds, which
VOX-D13 rewrites to one canonical NaN on the wire, so the in-image carrier and
the codec deliver different values. And VOX-D15's list of the decoder's own
checks — integers' values, NaNs, symbols, tags — omits rationals, which must
arrive in lowest terms with a denominator greater than one, as Lisp itself
represents them; `4/2` or `2/4` on the wire would otherwise read as `2` and
`1/2`, two encodings for one value (C5).
**Evidence:** VOX-D2, VOX-D3, VOX-D11, VOX-D13, VOX-D15; the experiment in
Method (*SBCL 2.3.4*; *Babel*); *UTF-8, a transformation format of ISO 10646
(RFC 3629)*, §3; *Common Lisp HyperSpec*, §12.1.3.2; SPECOPS-0016, "Honest
Limits" ("Strings are ASCII in the probes; UTF-8, and Babel's handling of
malformed input, are not tested here").
**Severity:** medium
**Seed:** Define Datum's domain by the wire: characters are Unicode scalar
values, and `check-datum` refuses any other; the in-image stage canonicalizes
NaNs as the codec does; and the decoder's canonical check becomes a
re-encoding of what it read, compared octet for octet with its input, which
catches every form the encoder would not produce without having to list them.

### VOX-DRAFT-critique-model-O12 — Datum refuses shared conses that ordinary code and the file compiler produce, on a ground it accepts for strings

**Rationale:** VOX-D3 refuses a cons reached twice, "as structure shared like
a graph's", because copying it as a tree would show the receiver "a different
shape from the sender's"; but it copies apart a string or vector reached
twice, since "two equal literals may be one object without the programmer's
meaning it", as "a compiler may make of two equal literal strings".
**Objection:** The same is true of conses. `append` copies every list but the
last, which "is not copied; it becomes the cdr" of the result, so two plists
built by appending to one list of defaults share their tail (Method, the
experiment) — idiomatic Lisp, and a natural way to build Seed's plists. And
the file compiler may coalesce any two similar literal objects other than
symbols and packages, conses included, so a payload that quotes two equal
lists may be refused in compiled code and accepted at the REPL. The rule
cannot tell intended sharing from incidental sharing, and in plists the
incidental kind is the common one; it refuses payloads whose authors meant no
sharing, depending on how they were built or compiled, while the reason
VOX-D3 gives for leniency with strings applies to them word for word (S1,
C1).
**Evidence:** VOX-D3; *Common Lisp HyperSpec*, Function `append`, and
§3.2.4.4 ("any two literal objects in code being processed by the file
compiler may be coalesced if and only if they are similar"); the experiment in
Method.
**Severity:** medium
**Seed:** Treat a repeated cons as VOX-D3 treats a repeated string — copied
apart, each occurrence counted against the limits, which also bounds the
expansion of a heavily shared structure — and refuse only cycles; or keep the
refusal, and have the condition say that the sharing may be incidental and
name `copy-tree` as the remedy.

### VOX-DRAFT-critique-model-O13 — The shared-memory carrier takes as precedent the interface with the worst recent security record in the Linux kernel, and its threat model is one paragraph

**Rationale:** VOX-0001 makes shared memory between images on one host "the
first priority" among carriers, after NVMe's queues, io_uring, and QDIO
("Carriers"), and its Security Considerations treat it: the region is
protected by the operating system's permissions, and since a word read in
place may change, a decoder should copy a frame first, or the carrier
guarantee that a submitted entry is not written until its completion
(VOX-O8).
**Objection:** io_uring is the closest current match to the carrier —
submission and completion rings shared by two parties of unequal trust — and
in the year Google reported, 60% of the submissions to its kernel exploit
reward program attacked it, and io_uring was used in every submission that
bypassed Google's mitigations; Google disabled it on ChromeOS and made it
unreachable to Android apps. Those were flaws in the kernel code behind the
rings, not in the idea of a ring, but the lesson carries over: the code that
serves a shared ring on behalf of a less trusted peer is dense attack
surface, and in Vox that code is a Lisp decoder and a set of ring indices in
memory another process writes. The Survey's paragraph names the double fetch.
It does not name validating the indices a peer writes — the architecture
record's "minimal doorbell", which accepts only a slot number checked against
a fixed range — nor a peer that stops consuming, nor one that floods
completions (S4, C4).
**Evidence:** VOX-0001, "Carriers" and "Security Considerations"; *Learnings
from kCTF VRP's 42 Linux kernel exploits submissions*, "Limiting io_uring";
*The Psyche Architecture*, §7.7, rules 3 and 4.
**Severity:** low
**Seed:** A threat model of the shared-memory carrier before its Plan — the
Eval subtype Compass has pending for the purpose — starting from the record's
doorbell rule: the only thing a peer writes that the other side acts on is a
slot number checked against a fixed range.

### VOX-DRAFT-critique-model-O14 — The Arrays profile and exchange buffers are being designed without the de facto standard for that job

**Rationale:** VOX-0001's Arrays profile carries specialized arrays "as raw
blocks after a typed header of element type, rank, and dimensions"; large
arrays on one host travel instead as exchange buffers, never serialized ("The
three things Vox carries"); and VOX-O12 asks how array blocks should be
aligned "so that a receiving image can use them in place". The Prior Art
weighs Cap'n Proto and FlatBuffers for reading in place.
**Objection:** Apache Arrow answers this question across languages. It
recommends buffers aligned to multiples of 8 or 64 bytes and padded likewise,
defines an interprocess format that reconstructs data "without need for
memory copying", and a C data interface whose stated goals include "zero-copy
sharing of Arrow data between independent runtimes and components running in
the same process", to avoid "yet another marshalling layer". VOX-0001 does not cite
it. The Arrays Plan will choose a header and an alignment; choosing them
compatible with Arrow's buffers would let a chart's data reach tools outside
Lisp — on the grid, or on a commodity host — without a copy or a converter
(S7, C8).
**Evidence:** VOX-0001, "Payload profiles", "The three things Vox carries",
"Prior Art", and VOX-O12; *Apache Arrow Columnar Format*, "Buffer Alignment
and Padding" and "Serialization and Interprocess Communication (IPC)";
*Apache Arrow C Data Interface*, "Rationale" and "Goals".
**Severity:** low
**Seed:** The Arrays profile's Plan surveys Arrow and adopts its alignment and
buffer layout unless a measured reason argues otherwise.

### VOX-DRAFT-critique-model-O15 — One fixed-width word layout for every carrier is chosen before the word's fields, for an in-place patching the security rules advise against

**Rationale:** VOX-D14 makes a word's and a completion's fixed parts "of fixed
width, read in place, the same on every carrier", because a word in a queue in
shared memory "is read in place and may be patched, which needs fixed
widths"; the fields themselves are settled later, with the codec (VOX-O21,
VOX-O11).
**Objection:** The size of a fixed record is what cannot grow without a new
version, and it is fixed here before anyone knows what it holds. Candidates
the Plan does not mention arise from this critique alone: a field for
authority (VOX-DRAFT-critique-model-O6), a deadline
(VOX-DRAFT-critique-model-O5), a key for suppressing duplicates
(VOX-DRAFT-critique-model-O2). And the reason given — patching a word in place
in memory a peer can write — is the pattern VOX-0001's Security
Considerations advise the decoder against: copy first, or guarantee that the
entry is not written until its completion. If a word is copied before it is
read, a layout with lengths costs one more pass, not a different protocol,
and the benefit of fixed width reduces to speed, which has not been measured
(C5).
**Evidence:** VOX-D14; VOX-0001, "Security Considerations" ("Shared memory
can change while it is read"); SPECOPS-0016, "Security Considerations" (the
same rule from the layer's side).
**Severity:** low
**Seed:** Leave VOX-D14 provisional until the word's fields are listed, and
reserve room in the fixed part for a version and an extension length.

## What Held Up

- **The three things Vox carries** (VOX-0001). Keeping the descriptor, bulk
  data by reference, and inline values apart keeps large arrays away from the
  value encoding, as RDMA's registered regions and Arrow's buffers do. Under
  S7 it is the right shape; VOX-DRAFT-critique-model-O14 asks only that its
  layout be chosen with the standard in view.
- **Nothing is interned** (VOX-D5). The danger is real and the rule meets it;
  VOX-DRAFT-critique-model-O8 objects to the silence of a failed resolution,
  not to the rule.
- **Instances only through registered decoders** (VOX-0001, "Payload
  profiles"). The filter that Java's and Python's serialization acquired after
  the fact is designed in from the start.
- **Canonical on reading as well as writing** (VOX-0001, "The encoding";
  VOX-D15). RFC 3629's own security section shows what follows when a decoder
  accepts an overlong form; the model draws the right lesson, and the
  findings above concern where the list of checks falls short, not the
  principle.
- **Copying at submission** (VOX-D4). Giving the in-image carrier the aliasing
  behaviour of a carrier between images keeps the semantics honest where
  sharing would have hidden a difference.
- **Explicit submission and awaiting** (VOX-D7). A completion awaited with a
  timeout, rather than a transparent future, keeps latency and failure in
  view at the call site, which is what the Note on Distributed Computing asks
  of a remote interface. It sits uneasily with the promise that "Handlers do
  not change" (VOX-DRAFT-critique-model-O2), and with the architecture
  record's candidate of implicitly touched futures.
- **Failures as data** (VOX-D8). Not holding a failed endpoint's restarts
  open across the wire is the choice that works with every peer, as Impulse
  has shown (ORIGIN-D24).
- **Operations through tables** (VOX-D6). No name from outside reaches
  `symbol-function`.
- **Floats** (VOX-D13). Bits written as they are, negative zero kept, one NaN
  per width, and a decoder's own condition where an implementation cannot
  represent a value: a consistent set.
- **Candour.** VOX-0001's Honest Limits name most of the places where this
  critique digs — the hardware's guarantees absent, the model borrowed without
  its machinery, Instances unsolved, the schedule coupled to SpecOps. Several
  findings extend a limit the Survey already admits.

## Synthesis

**Themes, by severity.**

1. **The claim outruns the profile** (VOX-DRAFT-critique-model-O1). Vox as
   planned gives every boundary between Lisp images one syntax and exact
   values. It does not carry a program's types, and it does not remove the
   schema each interface carries; it moves the schema into plists that
   nothing declares or checks. The strategy's exam for this stage — typed
   objects with no conversion at the boundaries — cannot be passed by Datum,
   and should be restated or given a profile and a vocabulary that can pass
   it.
2. **Distribution has no semantics yet** (VOX-DRAFT-critique-model-O2,
   VOX-DRAFT-critique-model-O3, VOX-DRAFT-critique-model-O5,
   VOX-DRAFT-critique-model-O4). The channel-program frame shows one program
   for one device under one supervisor; Vox serves peers that fail
   independently. Outcomes that cannot be known, duplicates, commits that
   fail halfway, reentrant calls, and deadlines are the substance of the
   problem, and the channel subsystem's own answers — alternate paths,
   reconnection, and, in CICS, commits retried rather than skipped — are
   among the things not borrowed. These matter now, because the Plan fixes
   interfaces on a carrier that cannot exhibit them.
3. **The canonical format's foundations are shaped by one implementation**
   (VOX-DRAFT-critique-model-O7 to VOX-DRAFT-critique-model-O12,
   VOX-DRAFT-critique-model-O15). Lisp's types rather than the wire's define
   the domain; the tag layout rather than the value defines integer codes;
   the receiver's registry decides a symbol's meaning; and the reference is a
   file produced by code. Once signed or stored data depends on the bytes
   (VOX-O18), each becomes permanent — the Plan's own stated risk, that
   provisional choices "may harden by use before they are reviewed".
4. **Security has two gaps** (VOX-DRAFT-critique-model-O6,
   VOX-DRAFT-critique-model-O13): no authority per word, and an attack
   surface on the first-priority carrier that has had one paragraph of
   analysis.
5. **Prior art** (VOX-DRAFT-critique-model-O4,
   VOX-DRAFT-critique-model-O14): remote procedure call and Arrow are the two
   bodies of work the model most needs and does not cite.

**The steward's questions.**

- *Weak points.* In order: the gap between the thesis and Datum; the missing
  account of partial failure and of commit; and a canonical format whose
  rules are not yet independent of SBCL, Babel, SpecOps, and the tag layout.
- *Blind spots.* The largest is that the hard part of a protocol between
  processes is not getting values on and off the wire but agreeing on what
  happened when something fails — the Note's point that "the hard problems in
  distributed computing are not the problems of how to get things on and off
  the wire". The second is the schema: most of the cost of designing JSON
  per interface lies in the shape of each message, not in JSON's syntax. The
  third concerns comparison. A conventional cloud application serializes
  between languages as well as between modules; Vox addresses only the
  boundaries between Lisp images, and the conversion at the edge remains, as
  the architecture record says it must (§1.4, "the translation boundary").
  The fourth is in the record itself: it explains CORBA's failure as "type
  preservation in software atop type-ignorant hardware, producing enormous
  middleware complexity" (§1.2), which describes the software Vox before
  Psyche. The steward's argument that Vox is worth having even if Psyche
  never arrives needs to say why Vox escapes that fate. There is an answer to
  give — Datum carries data only, with no remote objects (references remain
  open, VOX-O15), and one language needs no interface definition language —
  but the Survey does not give it, and it makes Vox a peer of Erlang's
  external term format and Clojure's Transit and EDN rather than a successor
  to the cross-language formats it is compared with.
- *The direction of the industry.* Half of the model follows the industry and
  half runs against it. Declarative descriptors carried out on queues by
  another engine are already the mainstream: NVMe's queues, RDMA's work
  requests, virtio's rings, and io_uring, all cited by VOX-0001, made them so,
  and the architecture record notes that DPUs and SmartNICs go the same way
  (§1.1). Vox joins that direction rather than anticipating it. The typed,
  language-native half goes the other way: for data exchanged between
  processes the industry has moved to schema-described formats — VOX-0001
  itself classes Protocol Buffers, Cap'n Proto, and FlatBuffers as
  schema-driven — and to zero-copy layouts shared across languages, of which
  Arrow's C data interface, built to avoid "yet another marshalling layer", is the
  plainest case; the language-native serializers of Java and Python are being
  fenced in after their vulnerabilities, as VOX-0001's Prior Art records.
- *Pitfalls.* Fixing interfaces on a carrier that cannot fail; letting tests
  run in the one mode that cannot deadlock; freezing a word layout and type
  codes before the fields and a specification exist; treating a golden file
  as a specification; taking the CCW lineage as justification for a mechanism
  rather than as its name; and letting the schema live nowhere, so that the
  drift Vox was to remove returns through keys and symbols.

**Bearing on the architecture record.** The record's own Vox model is not a
target, but several findings reach it. Its §1.2 claim that typed transport
leaves "no API contract to keep synchronized" meets the same objection as
VOX-DRAFT-critique-model-O1, even with tags inline, unless instances cross
with an explicit versioning rule, which §5 also defers. Its chaining and its
candidate dependencies sequenced by the controller (§5) need the failure
policy of VOX-DRAFT-critique-model-O3, and its open failure modes (§8.8) are
VOX-DRAFT-critique-model-O2 at the fabric's scale. Its rationale for the
channel model in §2.3 and §5 is open to VOX-DRAFT-critique-model-O4. Adopting
Vox's codes into the tag vocabulary of §3.2 would import
VOX-DRAFT-critique-model-O9's coupling, and calling a test suite the
hardware's "golden reference" (§11) invites VOX-DRAFT-critique-model-O10. Its
word carries "references and capabilities" (§5), which Vox's does not
(VOX-DRAFT-critique-model-O6). Its candidate of implicitly touched futures for
completions is the transparency the Note warns against.

**Seeds.**

- A Survey, or a section of the next Plan, on operation vocabularies:
  declared payload shapes, checked at the endpoint and reported by
  `describe`, with Seed's SEED-O118 (VOX-DRAFT-critique-model-O1).
- A revision of VOX-0002 before its third step: an outcome-unknown status,
  duplicate suppression, retry tied to effect class, deadlines, reentrancy,
  and a fault-injecting carrier in the conformance suite
  (VOX-DRAFT-critique-model-O2, VOX-DRAFT-critique-model-O5).
- A Plan for commit, with Seed: sagas or idempotent retry, per-chain policy,
  and coordination across endpoints (VOX-DRAFT-critique-model-O3).
- A Spec of the Datum encoding, settling the domain, integer kinds, rationals,
  symbols, and a size budget, written before the golden file
  (VOX-DRAFT-critique-model-O7 to VOX-DRAFT-critique-model-O12).
- A threat model of the shared-memory carrier, including authority per word
  (VOX-DRAFT-critique-model-O6, VOX-DRAFT-critique-model-O13).
- Remote procedure call and actor systems, and Arrow, added to the Prior Art
  of the Survey and of the Arrays Plan (VOX-DRAFT-critique-model-O4,
  VOX-DRAFT-critique-model-O14).

**Objections without evidence, held as seeds.**

- *Cost.* Copying and checking every payload at submission, a thread handoff
  per call, a decode that builds plists before values (VOX-0001, "Reading
  gives plists"), and the decoding of large bignums may make Vox too slow for
  Seed's busiest branches. No code exists to measure; benchmarks of the
  in-image carrier against a direct call, and of the codec at release 0.3.0,
  would settle it.
- *Timing.* Seed might be better served, until a second image exists, by a
  direct call wrapped in `copy-datum` than by a carrier with threads and
  queues. Seed's own schedule for calls between images would settle it.
- *Fitness of the analogy.* The steward holds that the declarative character
  CCWs share with Lisp makes the model "a natural fit". That is a judgment of
  design taste which no source can confirm or refute; this critique tests
  only the properties claimed to follow from it.

**Not examined.** The Instances profile, references to objects in another
image (VOX-O15), the Impulse carrier and VOX-O10, and the authentication of
socket carriers (VOX-O9), all outside the Plan's scope; SpecOps's recursion
design (SPECOPS-0010, SPECOPS-0012, SPECOPS-0013) beyond what SPECOPS-0016
reports; Origin's Impulse code; the feasibility of the Psyche hardware and
its Vox controller; the versioning of vocabularies and formats (VOX-O18)
beyond VOX-DRAFT-critique-model-O1 and VOX-DRAFT-critique-model-O8; and the
targets' conformance to Compass, which is `compass-review`'s work. No fault
in the targets outside the model was found beyond the three `ref/short-record`
warnings already known to the steward.
