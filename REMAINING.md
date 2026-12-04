# The 160 remaining Livnium entries

The first pass linked 132 entries to Lean and left 28 with native or documentary evidence. A [follow-up on those 28](RESIDUAL.md) now gives every entry a scoped Lean check. Broader claims retain the limits listed with each result.

The historical Dart prototypes reference a missing relative kernel directory. Their native replays used the adjacent archived `test/lab/infected/realcore` implementation. The standalone classifier replay used the archive’s trimmed GloVe vectors, and the Rung 3 result used the saved weights. For the noise-matched gradient comparisons, the CPU runs used seed 42 and batches of 64. The original parameter sweep specifies batches of 128.

## Compression

The order-four Witten–Bell text model produced an **86,728-byte** file. An independently implemented Lean decoder reconstructed **389,335 bytes with zero differences**. The archived script yielded an ideal estimate of 86,709 bytes. The complete new stream, including 20 bytes of framing and coder state, beat gzip by **30,391 bytes**, LZMA by **10,616 bytes** and bzip2 by **876 bytes** on this corpus. [File sizes, SHA-256, source and reproduction steps](compression/README.md)

The separate PNG utility preserved all 4,194,304 decoded RGBA bytes of the archive’s 1024×1024 logo while shrinking its file from 443,773 to 382,393 bytes. It also preserved all eight RGBA bytes on a two-pixel red/blue image in lossless mode. The 77-byte PNG became 74 bytes. With a one-color palette it became 95 bytes and both pixels decoded blue. [Exact PNG bytes](Livnium/RemainingProductsPng.lean)

## What held, and where the claims fail

| Archive claim or interpretation | Checked result |
|---|---|
| The ring’s rotation can be undone | Lean proves the reverse rotation takes every valid index back to its original index for any positive ring size and a step smaller than that size. [Circular carrier](remaining/01.md#prod-004-shape-c) |
| A CNOT gate is idempotent | Starting at `10`, one CNOT gives `11` and two give `10`. Applying it twice undoes the first application. [Native run and proof](remaining/04.md#prod-043-islands) |
| The class-based language model gives normalized byte probabilities | After training on lowercase `a` alone, it assigns `a` probability **79/80** and uppercase `A` **79/240**. Just those two outcomes sum to **79/60 > 1**. This is the character-class experiment, distinct from the order-four byte compressor tested above. [Character-class model](remaining/02.md#prod-121-experiment-livnium-decisive-test) |
| The learned representation beats full word counts | With 50,000 SNLI training rows, GloVe won **5,955 to 5,824** correct. With the 100,000-row standalone runner, it lost **5,989 to 6,102** on the same 9,824 test rows. Training size and fitting settings both differ. [Runner comparison](remaining/02.md#prod-126-experiment-rung2-learned-vs-baselines) |
| The CPU collapse step moves toward its basin | With basin `0`, weight `30` and step size `0.1`, the original CPU update goes **1 → −2 → 4**. The distance doubles at each step. [Update rule and witness](remaining/01.md#prod-010-bpu) |
| The temporal engine interleaves its default phases | The macro period is one and its branch runs first. Lean proves that **every** step selects macro under the default settings. [Scheduler](remaining/03.md#prod-034-runtime-rhythm) |
| Entailment and contradiction affect a legal-auditor link differently | With threshold one, the same coordinate pair receives the same positive link of strength **0.1** from either method. [Link update](remaining/06.md#family-arc-22) |

## What remains open

The [28-entry follow-up](RESIDUAL.md) covers newer IDE implementations, four generated-app builds, local CLI and server integration, and the limits of the historical proposals. Six-platform deployment, collaborative convergence and measured customer outcomes still need evidence.

## All 160 results

The area totals below include both passes. The earlier 160-entry pass added 106 theorems, reaching 575. With the [28-entry follow-up](RESIDUAL.md), the project reached **616 public theorems in 64 proof modules**. The [historical classifier recovery](CLASSIFIER-702.md) brings the total to 625 in 65 modules. [Prior historical results](HISTORICAL.md) · [Rung 2 and 3 replay measurements](remaining/rung-replays.json) · [Classifier replay script](checks/replay_rungs.py) · [Geometry and science replay script](checks/replay_remaining_science.py)

| Area | Entries | Entries linked to a Lean theorem |
|---|---:|---:|
| [Foundations and geometry](remaining/01.md) | 17 | 17 |
| [Language and reasoning](remaining/02.md) | 30 | 30 |
| [Memory and agents](remaining/03.md) | 36 | 36 |
| [Quantum and scientific models](remaining/04.md) | 8 | 8 |
| [Search, games and rules](remaining/05.md) | 11 | 11 |
| [Applications](remaining/06.md) | 6 | 6 |
| [Products and businesses](remaining/07.md) | 33 | 33 |
| [Publication and services](remaining/08.md) | 13 | 13 |
| [Archives and open questions](remaining/09.md) | 6 | 6 |
| **Total** | **160** | **160** |
