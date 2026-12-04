# Historical claims checked in Lean

This pass follows the **104 historical records** marked for further testing in the previous review. Lean 4.36.0 checked **157 additional public theorems**, bringing that pass to **469** across **50 source modules**. The [next 160-entry pass](REMAINING.md) adds the byte-stream replay and further results. Supporting lemmas and finite-data rechecks are included in that count.

**104 records** below link to a Lean statement. A proof can establish a mechanism or disprove a universal interpretation while the record’s broader performance claim remains empirical. The source and exact scope are given for each result. Native replays and counts of archived artifacts are identified in the individual entries.

## Findings to inspect first

| Historical claim | Checked result |
|---|---|
| The small solver benchmarks returned solutions | Only **1/10** saved SAT and **0/6** saved CSP assignments satisfy all constraints. A two-color triangle is provably unsatisfiable. [Assignments and first failing clause](historical/games.md#hist-bsh-02) |
| A complete Ramsey coloring has a useful three-coordinate signature | Every complete binary coloring maps to **(0,0,0)**. A five-cycle coloring and an all-zero K5 have opposite validity at that same point. The original C checker agreed on **67,720** small cases. [Coordinate counterexample](historical/games.md#hist-rl-03) · [Validator](historical/games.md#hist-rl-04) |
| The proposed force follows the logged potential | At center separation **3/2** in the overlap branch, the source returns **217** and the potential gives **250**. The discrepancy is exactly **33**. [Force equation](historical/foundations.md#hist-ot-02) |
| Local Sudoku features determine the correct digit | Two puzzles have a unique solution each and the same 27 input bits at (1,1). One forces **1**, the other **2**. [Both puzzles and the uniqueness check](historical/games.md#hist-sud-01) |
| The sorting demo needs a long search | The archived permutation can be sorted in **nine** arbitrary swaps. Lean also proves that eight cannot suffice. [Minimum-distance certificate](historical/games.md#hist-gam-06) |
| The geometric sampling demo reproduces a GHZ state | In 1,000 samples the demo emitted **110** 492 times. The ideal three-qubit GHZ state gives that string zero probability. [Sampling counterexample](historical/memory.md#hist-q-02) |
| A warm learned field helps when updates are frozen | Against the bridge heuristic, the warm field won **492/1,500** compared with **17/1,500** from a cold start on matched seeds. [Five trained snapshots](historical/memory.md#hist-dem-05) |
| The saved 64-dimensional word banks are nearly one-dimensional | Across all **16,589** vocabulary rows per bank, one direction captures at least **99.6640%** of centered variance in the backup and **99.6405%** in the current bank. Lean checked the bounds on exact integer statistics extracted from the float32 weights. [Variance certificates](historical/language.md#hist-sm-01) |
| Fitted word relations generalize to held-out pairs | On the original 131 word pairs, the fitted relation scored Spearman **0.8459** when pairs were reused. Five-fold pair holdout gave **0.0337**. The fitted constraints themselves use the human ratings. [Split and constraint test](historical/language.md#hist-cem-04) |

The empirical conclusions retain their test conditions. For example, the orphan NLI file contains 2,243 genuine errors but no denominator for a full accuracy estimate, and the surviving date labels cannot prove which copy was historically first. [Error-file audit](historical/memory.md#hist-ia-01) · [Provenance check](historical/memory.md#hist-ar-01)

## All 104 records

### Geometry and dynamics (14)

| Record | Checked finding |
|---|---|
| [HIST-AD-01 · Slow structure](historical/foundations.md#hist-ad-01) | Holds in two replays; center decoupling proved |
| [HIST-AD-02 · “Shell funnel” on synthetic fields](historical/foundations.md#hist-ad-02) | Width-dependent; exact pooling collision |
| [HIST-AD-03 · Cascade on real digit images](historical/foundations.md#hist-ad-03) | Replicated; coordinate budget qualified |
| [HIST-AD-04 · Directional funnel for text](historical/foundations.md#hist-ad-04) | Source dependency proved; target-disjoint control measured |
| [HIST-AD-05 · Attractor depth](historical/foundations.md#hist-ad-05) | Projection identity proved; depth advantage conditional |
| [HIST-CG-03 · Learned local-filter boundary](historical/foundations.md#hist-cg-03) | Exact collision; universal layout superiority fails |
| [HIST-CG-04 · Whole-map equivariance contract](historical/foundations.md#hist-cg-04) | Full-map equivariance refuted |
| [HIST-CG-05 · Robust graph denoising, not truth](historical/foundations.md#hist-cg-05) | Exact-recovery claim refuted; smoothing conditional |
| [HIST-CG-06 · Algebraic feature-independence preflight](historical/foundations.md#hist-cg-06) | Holds algebraically |
| [HIST-OT-02 · Energy/force single source of truth](historical/foundations.md#hist-ot-02) | Counterexample proved and reproduced |
| [HIST-OT-04 · Immutable law versus mutable task state](historical/foundations.md#hist-ot-04) | Counterexample proved and reproduced |
| [HIST-RL-02 · Dual-cube state machine, not semantic physics](historical/foundations.md#hist-rl-02) | Copy semantics confirmed; balance does not imply cancellation |
| [HIST-SYM-03 · Connected and anisotropic controls](historical/foundations.md#hist-sym-03) | Seeded graph connectivity checked exactly |
| [HIST-SYM-04 · Structure-before-utility boundary](historical/foundations.md#hist-sym-04) | Spectral invariance holds; fixed readout can differ |

### Games, puzzles and search (13)

| Record | Checked finding |
|---|---|
| [HIST-AE-01 · Violation-directed Ramsey search](historical/games.md#hist-ae-01) | Saved count holds; checkpoint contains forbidden cliques |
| [HIST-AE-03 · Coordinate/pair search on a toy cipher](historical/games.md#hist-ae-03) | Claimed inverse fails |
| [HIST-BSH-01 · Basin-owned candidate state](historical/games.md#hist-bsh-01) | Independent candidate readout fails |
| [HIST-BSH-02 · Strict solver-success semantics](historical/games.md#hist-bsh-02) | Saved success flags fail witness verification |
| [HIST-BSH-03 · Objective-identity preflight](historical/games.md#hist-bsh-03) | Unsigned and signed scores disagree |
| [HIST-BSH-04 · Tiny exhaustive oracle before scale](historical/games.md#hist-bsh-04) | Tiny exact oracles hold; a partition alone certifies no optimum |
| [HIST-GAM-03 · Online adaptation versus frozen policy](historical/games.md#hist-gam-03) | Online and frozen policies can give different outcomes |
| [HIST-GAM-04 · Transition-aware credit assignment](historical/games.md#hist-gam-04) | A starting-state key cannot give correct credit to every move |
| [HIST-GAM-06 · Search-demo versus algorithm boundary](historical/games.md#hist-gam-06) | The source starts admit short exact solutions |
| [HIST-R30-03 · Pattern-frequency manifold diagnostics](historical/games.md#hist-r30-03) | Current histogram projections cannot predict every next histogram |
| [HIST-RL-03 · Representation-collision kill test](historical/games.md#hist-rl-03) | The complete-coloring coordinate map collapses |
| [HIST-RL-04 · Separate validator value from search narrative](historical/games.md#hist-rl-04) | Compiled validator agrees on the full small input domains tested |
| [HIST-SUD-01 · Local candidate-context learner](historical/games.md#hist-sud-01) | The 27 local bits cannot identify every forced digit |

### Language and learned representations (39)

| Record | Checked finding |
|---|---|
| [HIST-CEM-04 · Constraint/evaluation firewall](historical/language.md#hist-cem-04) | Held-out result reproduced |
| [HIST-CEM-05 · Identity and random-layout baselines](historical/language.md#hist-cem-05) | Source layout ranks last on this benchmark |
| [HIST-CEM-06 · Reproducible OOV identity](historical/language.md#hist-cem-06) | Process-stable encoding falsified |
| [HIST-DL-01 · Energy-Guided Attractor Network for SNLI](historical/language.md#hist-dl-01) | Checkpoint result reproduced |
| [HIST-ECW-01 · Random-seeded Level-0](historical/language.md#hist-ecw-01) | Context-force law holds |
| [HIST-ECW-02 · SBERT-seeded pairwise distillation](historical/language.md#hist-ecw-02) | Positive-pair direction falsified |
| [HIST-NA-01 · Process-hashed letter-bag chain](historical/language.md#hist-na-01) | Anagram collision holds |
| [HIST-NA-02 · Supervised word-polarity memory](historical/language.md#hist-na-02) | Saved lexicon effect reproduced |
| [HIST-NA-03 · Basin, collapse, clarity, and prototype heads](historical/language.md#hist-na-03) | Default path verified |
| [HIST-NA-04 · Layered planet trace and supervised rule reader](historical/language.md#hist-na-04) | Saved tree and separate file reproduced |
| [HIST-NA-05 · Semantic warp sequence alignment](historical/language.md#hist-na-05) | Zero DTW cost does not identify a sequence |
| [HIST-NA-06 · Maximum-mismatch fracture](historical/language.md#hist-na-06) | Fracture-as-negation interpretation falsified |
| [HIST-NA-07 · Signed opposition axis](historical/language.md#hist-na-07) | Version equality reproduced |
| [HIST-NA-08 · Per-example geometry shaping](historical/language.md#hist-na-08) | Instance-local update cannot affect later predictions |
| [HIST-NA-09 · Geometry teacher and artificial force labels](historical/language.md#hist-na-09) | Self-label and gold targets differ |
| [HIST-NLI-01 · Same-representation classifier control](historical/language.md#hist-nli-01) | Matched feature comparison reproduced |
| [HIST-NLI-02 · Answer-injection kill test](historical/language.md#hist-nli-02) | Planted answer recoverable for every class |
| [HIST-NLI-03 · Hash buckets versus geometry](historical/language.md#hist-nli-03) | Exact occupancy collision |
| [HIST-NLI-04 · Predictive code length versus emitted compression](historical/language.md#hist-nli-04) | Ideal rate reproduced. The subsequent byte-stream test passed. |
| [HIST-NLI-05 · Surprise concentration is not semantic importance](historical/language.md#hist-nli-05) | Surprise counts reproduced |
| [HIST-NLI-06 · Nested feature ablation and saturation](historical/language.md#hist-nli-06) | Redundant aligned-energy features verified |
| [HIST-NLI-07 · Checkpoint payload accounting](historical/language.md#hist-nli-07) | Model-storage accounting reproduced |
| [HIST-NLI-08 · Artifact/source chronology binding](historical/language.md#hist-nli-08) | Historical ranking reverses under the replayed source |
| [HIST-NM-01 · Target-blind representation firewall](historical/language.md#hist-nm-01) | Gold-dependent routing changes output |
| [HIST-NM-02 · Hash-to-permutation is identity, not semantics](historical/language.md#hist-nm-02) | Exact reversible-text claim falsified |
| [HIST-NM-06 · Angular potential as a controlled candidate](historical/language.md#hist-nm-06) | Epsilon term changes exact tangency |
| [HIST-NS-01 · Physics-wrapped skip-gram embeddings](historical/language.md#hist-ns-01) | Full saved embedding equality reproduced |
| [HIST-NS-02 · Ground-truth-routed SNLI basins](historical/language.md#hist-ns-02) | Complete routing replay reproduced |
| [HIST-SL-01 · Static pretrained collapse plus supervised NLI head](historical/language.md#hist-sl-01) | Static saved classifier rerun |
| [HIST-SL-02 · Dynamic label-specific BasinField](historical/language.md#hist-sl-02) | Surviving checkpoint rerun |
| [HIST-SL-03 · Corrected discrete-time attractor equation](historical/language.md#hist-sl-03) | Single-step non-contraction witnessed |
| [HIST-SL-04 · Repaired label-blind retraining branch](historical/language.md#hist-sl-04) | Repaired checkpoint rerun |
| [HIST-SL-06 · Repeated learned residual with torque overlay](historical/language.md#hist-sl-06) | Fixed-force inference ablations reproduced |
| [HIST-SL-08 · Nova Eye raw-character and watcher branch](historical/language.md#hist-sl-08) | Clipped-character representation loses identity |
| [HIST-SM-01 · Online tabula-rasa distributional learner](historical/language.md#hist-sm-01) | More than 99% of variance lies in one direction in each saved bank |
| [HIST-SM-02 · Sharded per-word metabolic state](historical/language.md#hist-sm-02) | Graduation count reproduced |
| [HIST-SM-03 · Effective-rank collapse guard](historical/language.md#hist-sm-03) | Numerical spectra reproduced |
| [HIST-SM-04 · Artifact compatibility ledger](historical/language.md#hist-sm-04) | Shape incompatibility reproduced |
| [HIST-SM-05 · Hypothesis-only semantic control](historical/language.md#hist-sm-05) | Cached-feature control reproduced |

### Memory, simulation and archive evidence (38)

| Record | Checked finding |
|---|---|
| [HIST-AE-04 · Small quantum-protocol regression](historical/memory.md#hist-ae-04) | Six reference teleportation inputs reproduced |
| [HIST-AR-01 · Chronology is evidence, not a folder name](historical/memory.md#hist-ar-01) | Ordering of surviving date labels checked; uniqueness remains open |
| [HIST-AR-02 · Transactional monotonicity needs a correctness contract](historical/memory.md#hist-ar-02) | Monotone acceptance holds; convergence does not follow |
| [HIST-AR-03 · Fixed-resource capacity is a hypothesis, not exposure](historical/memory.md#hist-ar-03) | Exposure alone cannot decode an independent payload |
| [HIST-AR-04 · Reachability before market interpretation](historical/memory.md#hist-ar-04) | Euphoria is unreachable at default thresholds |
| [HIST-AR-05 · Artifacts must bind to provenance](historical/memory.md#hist-ar-05) | Chart arithmetic checked; benchmark provenance remains open |
| [HIST-AR-06 · Circular frames and layer notation](historical/memory.md#hist-ar-06) | Literal notation disagrees with its description |
| [HIST-CRUX-01 · Release mining before rewriting](historical/memory.md#hist-crux-01) | Extracted release tests pass; Potts tie rule proved |
| [HIST-CRUX-02 · Runtime/API version contract](historical/memory.md#hist-crux-02) | Declared SDK range admits unsupported API levels |
| [HIST-DEM-02 · Epoch-zero and multi-initialization controls](historical/memory.md#hist-dem-02) | Holds for the nominated seed; training necessity fails |
| [HIST-DEM-03 · Outcome-vector feedback](historical/memory.md#hist-dem-03) | Monotone improvement fails |
| [HIST-DEM-04 · State-variable reachability](historical/memory.md#hist-dem-04) | Inactive controls confirmed for the original standalone loop |
| [HIST-DEM-05 · Paired prequential persistence](historical/memory.md#hist-dem-05) | Warm-start advantage on the tested streams; per-seed guarantee fails |
| [HIST-DEM-06 · Explicit hash-coverage contract](historical/memory.md#hist-dem-06) | Complete-state receipt commitment fails |
| [HIST-DEM-07 · Reversible court-state transitions](historical/memory.md#hist-dem-07) | Promoted status is absorbing |
| [HIST-DEM-08 · Responsible-event attribution](historical/memory.md#hist-dem-08) | Per-anchor attribution fails |
| [HIST-DL-02 · Deterministic Nova memory](historical/memory.md#hist-dl-02) | Engineering suite passes; gold test has a shortcut |
| [HIST-DL-03 · Alpha-ordered archival](historical/memory.md#hist-dl-03) | Pruning priority holds under the stated candidate policy |
| [HIST-DL-04 · Alpha/MPS generalization test](historical/memory.md#hist-dl-04) | Saved downstream advantage reverses in Mode B |
| [HIST-IA-01 · Orphan calibrated-error artifact](historical/memory.md#hist-ia-01) | All 2,243 errors confirmed; full accuracy remains conditional |
| [HIST-IA-04 · Source-only quantum-embed bridge](historical/memory.md#hist-ia-04) | Vocabulary-ID misalignment reproduced |
| [HIST-MM-01 · Conversation-to-graph external memory](historical/memory.md#hist-mm-01) | Saved graph structure verified |
| [HIST-MM-02 · Greedy anchor-neighborhood basins](historical/memory.md#hist-mm-02) | Saved grouping coverage verified |
| [HIST-MM-03 · Pivot-distance interpretation test](historical/memory.md#hist-mm-03) | Tension interpretation and monotone stability fail |
| [HIST-MM-04 · Read-only tentative narration](historical/memory.md#hist-mm-04) | Read-only behavior reproduced; narrative can lose the outcome |
| [HIST-NM-03 · Cache keys must cover all dependencies](historical/memory.md#hist-nm-03) | Weighted embedding cache returns stale data |
| [HIST-NM-04 · Live, archived, and historical counts are different](historical/memory.md#hist-nm-04) | Displayed total omits live entries |
| [HIST-OT-05 · Joint-state quantum boundary](historical/memory.md#hist-ot-05) | Exact false-positive entanglement witness |
| [HIST-Q-01 · Exact small state-vector simulation](historical/memory.md#hist-q-01) | Teleportation branch law holds |
| [HIST-Q-02 · Quantum islands and geometric qubits](historical/memory.md#hist-q-02) | Geometric GHZ reproduction fails |
| [HIST-Q-03 · Hierarchical omcubes and high site counts](historical/memory.md#hist-q-03) | Independent local-site global-state claim fails |
| [HIST-Q-04 · MPS/DMRG](historical/memory.md#hist-q-04) | A small exact rank counterexample to general bond-two capacity |
| [HIST-Q-05 · Quantum applications](historical/memory.md#hist-q-05) | Explicit exponential marking loop confirmed |
| [HIST-Q-06 · Cortex dynamic-alpha compression](historical/memory.md#hist-q-06) | Reverse CNOT fails in one archived implementation |
| [HIST-RL-01 · Capacity fixtures must respect representation complexity](historical/memory.md#hist-rl-01) | Exact 27-qubit resource lower bound |
| [HIST-SL-05 · Eyes source-version museum](historical/memory.md#hist-sl-05) | Historical hash-count scope corrected |
| [HIST-SL-07 · Basin replacement and failure-memory observer](historical/memory.md#hist-sl-07) | Observer-only loss confirmed |
| [HIST-SNAP-01 · Content delta, not filename, defines a snapshot](historical/memory.md#hist-snap-01) | Normalized ZIP manifests reconciled |

## Reproduce

From the proof-project directory with Lean 4.36.0 available:

```sh
lake build
lake env python3 checks/replay_kernel.py
lake env lean checks/Axioms.lean
```

The [replay instructions](historical/replays.md) list the original-code comparisons and fixture extraction commands. The [full atlas index](COVERAGE.md) retains the earlier results.
