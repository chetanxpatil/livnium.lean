# Memory, simulation and archive evidence

[Historical results](../HISTORICAL.md)

<a id="hist-ae-04"></a>

## HIST-AE-04 · Small quantum-protocol regression

**Six reference teleportation inputs reproduced.** The original archived experiment passed |0>, |1>, |+>, |−>, |+i> and 0.6|0>+0.8i|1>. Each fidelity rounded to 1.000000000000000. Lean derives the four ideal Bell-measurement branches up to their common normalization and proves X/Z correction recovers the input in each.

Source details — test/lab/infected/python/clean=noba=back/arch-archive/experiments/quantum_teleportation/test_quantum_teleportation.py:32–260. Original atlas record (`LIVNIUM_IDEA_ATLAS/04_TEST_QUANTUM_AND_SCIENTIFIC_MODELS/IDEAS/hist-ae-04-ae-04-small-quantum-protocol-regression.md`)

Lean checks — [circuit_to_bob](../Livnium/ArchiveMemoryNext.lean) · [all_bob_branches](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-ar-01"></a>

## HIST-AR-01 · Chronology is evidence, not a folder name

**Ordering of surviving date labels checked; uniqueness remains open.** The transcript labels its room freeze February 14, 2025 and the export start March 3. The archived quantum verification report itself is labeled November 23, 2025. All precede the December 12 copy date reported in the archive audit. Lean verifies the order of these date labels. A recovered folder date does not establish the creation time of every file or the earliest possible artifact.

Source details — test/_ORGANIZED/01_Core-Theory/Narratives/recovered_controlgroup_transcript.md:1–4; test/lab/infected/python/clean=noba=back/arch-archive/core/quantum/VERIFICATION_REPORT.md; LIVNIUM_MEMORY/ARCH_ARCHIVE_ROOT_AUDIT.md:29–56. Original atlas record (`LIVNIUM_IDEA_ATLAS/09_PRESERVE_HISTORY_AND_OPEN_QUESTIONS/IDEAS/hist-ar-01-ar-01-chronology-is-evidence-not-a-folder-name.md`)

Lean checks — [archived_date_labels](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-ar-02"></a>

## HIST-AR-02 · Transactional monotonicity needs a correctness contract

**Monotone acceptance holds; convergence does not follow.** Rejecting a proposal with larger objective never increases that objective. If two distinct states have the same objective, moves back and forth both pass a nonincrease gate, producing a cycle. The source sketch deletes the test node in its simulation and uses relief >= cost. Ties are possible in the zero-cost specialization of that criterion; the general counterexample is to nonincrease alone.

Source details — test/lab/infected/python/clean=noba=back/arch-archive/important.md:817–888. Original atlas record (`LIVNIUM_IDEA_ATLAS/09_PRESERVE_HISTORY_AND_OPEN_QUESTIONS/IDEAS/hist-ar-02-ar-02-transactional-monotonicity-needs-a-correctness-contract.md`)

Lean checks — [accepted_cost_never_increases](../Livnium/ArchiveMemoryNext.lean) · [equal_cost_cycle](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-ar-03"></a>

## HIST-AR-03 · Fixed-resource capacity is a hypothesis, not exposure

**Exposure alone cannot decode an independent payload.** Attach either binary payload to a corner while keeping its three exposed faces and resource layout fixed. Any decoder given only 3 must return the same value in both cases. Lean proves such a decoder cannot recover every bit. The broader engineering hypothesis requires a specified encoder and resource-matched task.

Source details — test/lab/infected/python/clean=noba=back/arch-archive/important.md:1300–1330. Original atlas record (`LIVNIUM_IDEA_ATLAS/09_PRESERVE_HISTORY_AND_OPEN_QUESTIONS/IDEAS/hist-ar-03-ar-03-fixed-resource-capacity-is-a-hypothesis-not-exposure.md`)

Lean checks — [same_exposure_distinct_payload](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-ar-04"></a>

## HIST-AR-04 · Reachability before market interpretation

**Euphoria is unreachable at default thresholds.** On the branch alignment a≥0.40 and physically allowed a≤1, the source pivot gives |0.38−a|≤0.62. Its euphoria branch requires at least 0.80. Lean proves the strict gap for every rational a in the permitted range. The conclusion concerns reachability of this program branch.

Source details — test/lab/infected/python/clean=noba=back/arch-archive/market-killer/market_regime.py:45–80; test/lab/infected/python/clean=noba=back/arch-archive/market-killer/market_physics.py. Original atlas record (`LIVNIUM_IDEA_ATLAS/09_PRESERVE_HISTORY_AND_OPEN_QUESTIONS/IDEAS/hist-ar-04-ar-04-reachability-before-market-interpretation.md`)

Lean checks — [euphoria_unreachable](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-ar-05"></a>

## HIST-AR-05 · Artifacts must bind to provenance

**Chart arithmetic checked; benchmark provenance remains open.** The plotting function hard-codes speeds 7,384, 715 and 380 and file sizes 499, 440, 371 and 52.3. Its plotted speed ratio to BERT is 7,384/380 between 19 and 20. Lean verifies those ratios, which provide no hardware timing measurement or link between the chart, the checkpoint and the two SNLI images.

Source details — test/lab/infected/python/clean=noba=back/arch-archive/livnium_efficiency_plot.py:18–29. Original atlas record (`LIVNIUM_IDEA_ATLAS/09_PRESERVE_HISTORY_AND_OPEN_QUESTIONS/IDEAS/hist-ar-05-ar-05-artifacts-must-bind-to-provenance.md`)

Lean checks — [plotted_ratios](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-ar-06"></a>

## HIST-AR-06 · Circular frames and layer notation

**Literal notation disagrees with its description.** The archive prints ●¹ and describes it as depth 10. Native maintained parsing rejected “●¹|○²”, returned depths (1,2) for “●1|○2” and (10,2) for “●10|○2”. Lean checks the digit and numeric distinctions. The claimed physical equivalence has no specified map in this check.

Source details — test/lab/infected/python/clean=noba=back/arch-archive/language/LIVNIUM_LAYER_LANGUAGE.md:14–22; Livnium-Project/packages/livnium-core/src/livnium_core/layer_language.py:42–58. Original atlas record (`LIVNIUM_IDEA_ATLAS/09_PRESERVE_HISTORY_AND_OPEN_QUESTIONS/IDEAS/hist-ar-06-ar-06-circular-frames-and-layer-notation.md`)

Lean checks — [depth_spelling_witness](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-crux-01"></a>

## HIST-CRUX-01 · Release mining before rewriting

**Extracted release tests pass; Potts tie rule proved.** All 32 original Dart tests passed from the recovered ZIP on the installed SDK. For an equal field in every one of the 27 channels, the asynchronous Potts step retains candidate label zero as the argmax, even if the site previously had a different value. Lean proves the strict-improvement tie rule for every list of tied candidates.

Source details — LIVNIUM/ZIPS/by-original-location/test/livnium-crux-main.zip (lib/src/potts.dart:208–234, test/). Original atlas record (`LIVNIUM_IDEA_ATLAS/09_PRESERVE_HISTORY_AND_OPEN_QUESTIONS/IDEAS/hist-crux-01-crux-01-release-mining-before-rewriting.md`)

Lean checks — [tied_field_keeps_first](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-crux-02"></a>

## HIST-CRUX-02 · Runtime/API version contract

**Declared SDK range admits unsupported API levels.** The public dependency bound admits Dart 3.3, 3.4 and 3.5, yet the bridge indexes and assigns JSArray elements. The installed SDK marks these operators @Since(3.6). Lean verifies the three minor versions in this gap. The 32-test current-SDK run did not compile the bridge on every older release.

Source details — LIVNIUM/ZIPS/by-original-location/test/livnium-crux-main.zip (web/bridge.dart, pubspec.yaml); Dart SDK lib/js_interop/js_interop.dart. Original atlas record (`LIVNIUM_IDEA_ATLAS/09_PRESERVE_HISTORY_AND_OPEN_QUESTIONS/IDEAS/hist-crux-02-crux-02-runtime-api-version-contract.md`)

Lean checks — [sdk_gap](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-dem-02"></a>

## HIST-DEM-02 · Epoch-zero and multi-initialization controls

**Holds for the nominated seed; training necessity fails.** The nominated run scored 100% before and after eight epochs. Across 100 initializations, mean accuracy changed from 43.32% to 95.91%, with 17 final runs below 90%. The direct sign rule scored 100% on these examples. Lean derives the exact squared-distance difference 4a(x+y) for antipodal anchors (a,a) and (−a,−a).

Source details — test/demo_learning.py; LIVNIUM_MEMORY/DEMOS_AUDIT_PROBE.py:141–210. Original atlas record (`LIVNIUM_IDEA_ATLAS/03_BUILD_MEMORY_AND_AGENTS/IDEAS/hist-dem-02-dem-02-epoch-zero-and-multi-initialization-controls.md`)

Lean checks — [antipodal_boundary](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-dem-03"></a>

## HIST-DEM-03 · Outcome-vector feedback

**Monotone improvement fails.** At seed 42 and 500 online games, beta 0.25 gave 135 wins, 142 losses and 223 draws. At beta 0.5 the counts were 1, 26 and 473. Fewer losses came with fewer wins. Lean checks the comparison on the reproduced counts.

Source details — test/demo_feedback.py; LIVNIUM_MEMORY/DEMOS_AUDIT_PROBE.py:398–423. Original atlas record (`LIVNIUM_IDEA_ATLAS/03_BUILD_MEMORY_AND_AGENTS/IDEAS/hist-dem-03-dem-03-outcome-vector-feedback.md`)

Lean checks — [beta_tradeoff](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-dem-04"></a>

## HIST-DEM-04 · State-variable reachability

**Inactive controls confirmed for the original standalone loop.** In five 500-game karmic sessions, the final global clock and O bad karma both stayed zero. Authority age therefore stayed zero. The scorer reads O bad karma while the game only increases X bad karma. Lean proves that any sequence of nonnegative redemption amounts in the O update keeps a zero initial value at zero. The separate Nova bridge explicitly ticks its clock.

Source details — test/demo_karma.py:73–135,162–201,271–390. Original atlas record (`LIVNIUM_IDEA_ATLAS/03_BUILD_MEMORY_AND_AGENTS/IDEAS/hist-dem-04-dem-04-state-variable-reachability.md`)

Lean checks — [o_stays_zero](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-dem-05"></a>

## HIST-DEM-05 · Paired prequential persistence

**Warm-start advantage on the tested streams; per-seed guarantee fails.** Original live continuation won 474 versus 279 of 1,500, but warm seed 2026 won only 66 versus 93. In a new frozen comparison on identical per-game seeds, warm won 492 versus 17 of 1,500 across the five paired runs. No anchor-center hash changed during frozen evaluation. The benchmark opponent and the five trained snapshots determine the scope.

Source details — test/demo_nova_bridge.py:100–182; LIVNIUM_MEMORY/DEMOS_AUDIT_PROBE.py:314–366,618–676. Original atlas record (`LIVNIUM_IDEA_ATLAS/03_BUILD_MEMORY_AND_AGENTS/IDEAS/hist-dem-05-dem-05-paired-prequential-persistence.md`)

Lean checks — [warm_online_regression](../Livnium/ArchiveMemoryNext.lean) · [frozen_paired_wins](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-dem-06"></a>

## HIST-DEM-06 · Explicit hash-coverage contract

**Complete-state receipt commitment fails.** Two same-center states with harm counts h and h+1 are unequal and have identical inputs to any center-only hash. The saved live-plus-archive chain had zero continuity breaks, yet all 1,108 decay receipts left their center hash unchanged. A native two-anchor decay also produced two unchanged hashes.

Source details — test/nova_basin_store.py; LIVNIUM_MEMORY/DEMOS_AUDIT_PROBE.py:495–614. Original atlas record (`LIVNIUM_IDEA_ATLAS/03_BUILD_MEMORY_AND_AGENTS/IDEAS/hist-dem-06-dem-06-explicit-hash-coverage-contract.md`)

Lean checks — [receipt_omits_harm](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-dem-07"></a>

## HIST-DEM-07 · Reversible court-state transitions

**Promoted status is absorbing.** Six support calls promoted one anchor. After 30 harm calls it still had promoted status, support 6, harm 30, and bad karma 1.0. Native scores were (12,0,12) in both provisional and promoted status. Lean proves that every sequence of the archived court transitions preserves promotion.

Source details — test/nova_basin_store.py:315–352. Original atlas record (`LIVNIUM_IDEA_ATLAS/03_BUILD_MEMORY_AND_AGENTS/IDEAS/hist-dem-07-dem-07-reversible-court-state-transitions.md`)

Lean checks — [promoted_absorbing](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-dem-08"></a>

## HIST-DEM-08 · Responsible-event attribution

**Per-anchor attribution fails.** Start two X anchors at (1,0) and (0,1), both with zero harm. One decay at (1,0) yielded harm counts [1,1] and two decay receipts, although the underlying decay selects the nearest one. Lean contrasts the wrapper [1,1] with the intended [1,0].

Source details — test/nova_basin_store.py; LIVNIUM_MEMORY/DEMOS_AUDIT_PROBE.py:555–613. Original atlas record (`LIVNIUM_IDEA_ATLAS/03_BUILD_MEMORY_AND_AGENTS/IDEAS/hist-dem-08-dem-08-responsible-event-attribution.md`)

Lean checks — [two_anchor_harm](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-dl-02"></a>

## HIST-DL-02 · Deterministic Nova memory

**Engineering suite passes; gold test has a shortcut.** Nine collected tests and all 15 standalone source scripts passed. The default gold pointer selects v0.jsonl. Its three rows use the same query text, <fill query>, and the same single expected node ID. Always returning that ID hits all three. This tests the evaluation shortcut and selected regression suite, not general retrieval quality.

Source details — livnium-SAVES/nova-memory-main/eval/gold/v0.jsonl; livnium-SAVES/nova-memory-main/eval/gold/latest.jsonl; livnium-SAVES/nova-memory-main/tests. Original atlas record (`LIVNIUM_IDEA_ATLAS/03_BUILD_MEMORY_AND_AGENTS/IDEAS/hist-dl-02-dl-02-deterministic-nova-memory.md`)

Lean checks — [constant_gold_matches](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-dl-03"></a>

## HIST-DL-03 · Alpha-ordered archival

**Pruning priority holds under the stated candidate policy.** For two eligible candidates with unequal alpha, the lower alpha compares first, whatever their timestamps and IDs. The full source key is (alpha, last_updated_step, created_step, id). The saved benchmark counts are 199/374 high-alpha and 0/342 low-alpha survivors, totaling 517 pruned. Usefulness was not measured by this ordering test.

Source details — livnium-SAVES/nova-memory-main/livnium/growth.py:606–614,766–775; livnium-SAVES/nova-memory-main/benchmark/benchmark_results.json. Original atlas record (`LIVNIUM_IDEA_ATLAS/03_BUILD_MEMORY_AND_AGENTS/IDEAS/hist-dl-03-dl-03-alpha-ordered-archival.md`)

Lean checks — [pruning_key_first](../Livnium/ArchiveMemoryNext.lean) · [pruning_counts](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-dl-04"></a>

## HIST-DL-04 · Alpha/MPS generalization test

**Saved downstream advantage reverses in Mode B.** Recount of the ten-document saved study: Mode A reports mean gap +0.0068. Mode B kept 366 of 994 technical tokens and 194 of 526 function tokens. Lean verifies 366/994 < 194/526, reversing a general positive-survival interpretation. The ranking or full document evaluation was not retrained.

Source details — livnium-SAVES/results/arxiv_stress_results.json. Original atlas record (`LIVNIUM_IDEA_ATLAS/04_TEST_QUANTUM_AND_SCIENTIFIC_MODELS/IDEAS/hist-dl-04-dl-04-alpha-mps-generalization-test.md`)

Lean checks — [governor_reversal](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-ia-01"></a>

## HIST-IA-01 · Orphan calibrated-error artifact

**All 2,243 errors confirmed; full accuracy remains conditional.** The JSONL contains 2,243 distinct premise/hypothesis pairs, each predicted class differs from its gold, and all probability argmaxes match the stored prediction. Lean checked every saved class pair through packed bit planes. If these are all errors among 9,824, there are 7,581 correct (77.17%). The file alone cannot establish completeness or identify its producing model.

Source details — test/lab/infected/archive/nova_v3/errors_calibrated.jsonl. Original atlas record (`LIVNIUM_IDEA_ATLAS/09_PRESERVE_HISTORY_AND_OPEN_QUESTIONS/IDEAS/hist-ia-01-ia-01-orphan-calibrated-error-artifact.md`)

Lean checks — [all_orphan_rows_are_errors](../Livnium/ArchiveMemoryNextFixture.lean)

<a id="hist-ia-04"></a>

## HIST-IA-04 · Source-only quantum-embed bridge

**Vocabulary-ID misalignment reproduced.** The evaluator restores the checkpoint vocabulary for the embedding matrix, then rebuilds test indices independently. With “amber amber blue” versus “blue blue amber”, the actual builder emits [2,2,1] for both; index 2 names amber in one vocabulary and blue in the other. The empty historical model directories cannot resolve this mismatch or establish the earlier analogy figure.

Source details — test/lab/infected/archive/quantum_embed/eval_quantum_embeddings.py:88–106; test/lab/infected/archive/quantum_embed/train_quantum_embeddings.py:25–72,192–217. Original atlas record (`LIVNIUM_IDEA_ATLAS/04_TEST_QUANTUM_AND_SCIENTIFIC_MODELS/IDEAS/hist-ia-04-ia-04-source-only-quantum-embed-bridge.md`)

Lean checks — [vocab_row_alias](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-mm-01"></a>

## HIST-MM-01 · Conversation-to-graph external memory

**Saved graph structure verified.** Recounted 499 unique nodes and 9,579 unique undirected edges with valid, distinct endpoints. Nineteen nodes were isolated. Lean checks the packed adjacency rows for endpoint range, increasing orientation and the 9,579-edge total. No text retrieval performance follows from these counts.

Source details — test/lab/infected/python/clean-nova-livnium/livnium/tools/visualize/mindmap.json. Original atlas record (`LIVNIUM_IDEA_ATLAS/03_BUILD_MEMORY_AND_AGENTS/IDEAS/hist-mm-01-mm-01-conversation-to-graph-external-memory.md`)

Lean checks — [graph_edges_checked](../Livnium/ArchiveMemoryNextFixture.lean)

<a id="hist-mm-02"></a>

## HIST-MM-02 · Greedy anchor-neighborhood basins

**Saved grouping coverage verified.** Four exported groups contain 10, 7, 22 and 5 nodes. The union has exactly 44 nodes, proving disjointness on the snapshot and coverage of 44/499, about 8.82%. Lean checks all four membership masks against original node numbering.

Source details — test/lab/infected/python/clean-nova-livnium/livnium/tools/visualize/mindmap.json; test/lab/infected/python/clean-nova-livnium/livnium/domains/mindmap/graph/basins.py:22–176. Original atlas record (`LIVNIUM_IDEA_ATLAS/03_BUILD_MEMORY_AND_AGENTS/IDEAS/hist-mm-02-mm-02-greedy-anchor-neighborhood-basins.md`)

Lean checks — [basin_membership_checked](../Livnium/ArchiveMemoryNextFixture.lean)

<a id="hist-mm-03"></a>

## HIST-MM-03 · Pivot-distance interpretation test

**Tension interpretation and monotone stability fail.** On all alignments above 0.40, absolute pivot distance is a−0.38 and increases strictly with a. Stability equals 0.69²−(a−0.69)². Alignment 0.69 gives stability 0.4761, whereas the stronger alignment 1 gives 0.38. The export minimum alignment was 0.40000027418136597.

Source details — test/lab/infected/python/clean-nova-livnium/livnium/domains/mindmap/graph/basins.py; test/lab/infected/python/clean-nova-livnium/livnium/tools/visualize/mindmap.json. Original atlas record (`LIVNIUM_IDEA_ATLAS/03_BUILD_MEMORY_AND_AGENTS/IDEAS/hist-mm-03-mm-03-pivot-distance-interpretation-test.md`)

Lean checks — [tension_increases](../Livnium/ArchiveMemoryNext.lean) · [stability_square](../Livnium/ArchiveMemoryNext.lean) · [stronger_less_stable](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-mm-04"></a>

## HIST-MM-04 · Read-only tentative narration

**Read-only behavior reproduced; narrative can lose the outcome.** The original offline narrator produced four strings of lengths 255, 291, 259 and 241 without changing any of the saved basins, edges, or input nodes. For a one-node basin, “This sentence introduces the experiment. It succeeded.” and the version ending “It failed.” gave exactly the same 227-character narration. Lean verifies the distinct inputs share the selected first sentence.

Source details — test/lab/infected/python/clean-nova-livnium/livnium/domains/mindmap/narrative/basin_narrator.py:31–174. Original atlas record (`LIVNIUM_IDEA_ATLAS/03_BUILD_MEMORY_AND_AGENTS/IDEAS/hist-mm-04-mm-04-read-only-tentative-narration.md`)

Lean checks — [narrator_same_lead](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-nm-03"></a>

## HIST-NM-03 · Cache keys must cover all dependencies

**Weighted embedding cache returns stale data.** At the canonical layout, doubling the weight at (1,1,0) left the cached value at −298.22727272727275. Clearing the cache gave −596.4545454545455. Lean also verifies the one-symbol a example: two alternative weights, 1 and 2, yield −13 and −26 with an identical cell-only key.

Source details — test/livnium-sacred/nova-memory-v2/core/semantic.py:51–81. Original atlas record (`LIVNIUM_IDEA_ATLAS/03_BUILD_MEMORY_AND_AGENTS/IDEAS/hist-nm-03-nm-03-cache-keys-must-cover-all-dependencies.md`)

Lean checks — [cache_collision](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-nm-04"></a>

## HIST-NM-04 · Live, archived, and historical counts are different

**Displayed total omits live entries.** Saving 50 entries at capacity 10 gave 10 live, 40 archived and ledger_total_count 40. Lean proves that old archived count plus new overflow plus the retained live minimum equals all entries; 40 alone misses ten.

Source details — test/livnium-sacred/nova-memory-v2/server/state_store.py:69–110. Original atlas record (`LIVNIUM_IDEA_ATLAS/03_BUILD_MEMORY_AND_AGENTS/IDEAS/hist-nm-04-nm-04-live-archived-and-historical-counts-are-different.md`)

Lean checks — [spill_count](../Livnium/ArchiveMemoryNext.lean) · [reported_total_example](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-ot-05"></a>

## HIST-OT-05 · Joint-state quantum boundary

**Exact false-positive entanglement witness.** Pass amplitudes (1/2,1/2,1/2,1/2), the separable product |++>, to the archived EntangledPair. Native get_concurrence returned 1.0. Lean checks its fallback min(1,2(|b|+|c|)) gives 1 whereas the true pure-state concurrence 2|ad−bc| is exactly 0.

Source details — test/lab/infected/python/clean=noba=back/arch-archive/core-t/quantum/entanglement_manager.py:39–64. Original atlas record (`LIVNIUM_IDEA_ATLAS/04_TEST_QUANTUM_AND_SCIENTIFIC_MODELS/IDEAS/hist-ot-05-ot-05-joint-state-quantum-boundary.md`)

Lean checks — [separable_concurrence_counterexample](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-q-01"></a>

## HIST-Q-01 · Exact small state-vector simulation

**Teleportation branch law holds.** For all four measurement bit pairs and arbitrary real/imaginary coordinates, the checked ideal circuit followed by conditional X/Z recovers the original amplitudes up to common branch normalization. Fresh execution of the original simulator on 200 complex normalized inputs (seed 177) gave minimum fidelity 0.9999999999999996.

Source details — core/learn/quantum/islands/tests/test_teleportation.py:45–151. Original atlas record (`LIVNIUM_IDEA_ATLAS/04_TEST_QUANTUM_AND_SCIENTIFIC_MODELS/IDEAS/hist-q-01-q-01-exact-small-state-vector-simulation.md`)

Lean checks — [circuit_to_bob](../Livnium/ArchiveMemoryNext.lean) · [all_bob_branches](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-q-02"></a>

## HIST-Q-02 · Quantum islands and geometric qubits

**Geometric GHZ reproduction fails.** In the native seed-177 run of 1,000 preparations, the outputs were 508 times 000 and 492 times 110. The ideal distribution has support only at 000 and 111. Lean verifies that 110 violates the equality of all three bits.

Source details — core/learn/quantum/islands/tests/test_ghz_comparison.py:18–75. Original atlas record (`LIVNIUM_IDEA_ATLAS/04_TEST_QUANTUM_AND_SCIENTIFIC_MODELS/IDEAS/hist-q-02-q-02-quantum-islands-and-geometric-qubits.md`)

Lean checks — [geometric_illegal](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-q-03"></a>

## HIST-Q-03 · Hierarchical omcubes and high site counts

**Independent local-site global-state claim fails.** In the architecture limited to independent single-site states, no product of two two-component amplitude vectors can produce the Bell coefficient table (1,0,0,1), even dropping its common normalization. Its determinant is nonzero, whereas every product table has zero determinant. Separate explicit joint pair or MPS representations are outside that product restriction.

Source details — core/learn/quantum/islands/tests/test_ghz_comparison.py; LIVNIUM_MEMORY/IDEA_LEDGER.md (Q-03). Original atlas record (`LIVNIUM_IDEA_ATLAS/04_TEST_QUANTUM_AND_SCIENTIFIC_MODELS/IDEAS/hist-q-03-q-03-hierarchical-omcubes-and-high-site-counts.md`)

Lean checks — [local_states_miss_bell](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-q-04"></a>

## HIST-Q-04 · MPS/DMRG

**A small exact rank counterexample to general bond-two capacity.** Two independent Bell pairs crossing the same cut have four coefficient rows forming a scaled 4×4 identity. Lean proves no nonzero combination of the rows vanishes, giving Schmidt rank four. A bond-two representation across this cut is insufficient, although one GHZ chain has rank two.

Source details — LIVNIUM_MEMORY/IDEA_LEDGER.md (Q-04); test/lab/claims/claim_016_schmidt_spectra_chi_growth/run.py. Original atlas record (`LIVNIUM_IDEA_ATLAS/04_TEST_QUANTUM_AND_SCIENTIFIC_MODELS/IDEAS/hist-q-04-q-04-mps-dmrg.md`)

Lean checks — [two_bells_independent](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-q-05"></a>

## HIST-Q-05 · Quantum applications

**Explicit exponential marking loop confirmed.** Each implemented SAT oracle-marking pass iterates through all 2^n assignments and evaluates the predicate on each. Lean checks the size of the sequence of predicate results for arbitrary n and predicate. The statement is a cost of this simulated pass, not an asymptotic claim about all quantum algorithms.

Source details — uantum/livnium_extension/livnium/grover_sat_solver.py:130–139,157–166. Original atlas record (`LIVNIUM_IDEA_ATLAS/04_TEST_QUANTUM_AND_SCIENTIFIC_MODELS/IDEAS/hist-q-05-q-05-quantum-applications.md`)

Lean checks — [sat_mark_scan](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-q-06"></a>

## HIST-Q-06 · Cortex dynamic-alpha compression

**Reverse CNOT fails in one archived implementation.** Start at |001>, apply CNOT(control=2,target=0). The uantum implementation returned |001>; the later livnium-SAVES copy produced the expected |101>. For a two-site reverse CNOT, the former also raised a reshape ValueError while contracting; the latter returned |11> from |01>. Lean checks the exact controlled bit map.

Source details — uantum/livnium_extension/mps/mps_simulator.py:137–215; livnium-SAVES/livnium_extension/mps/mps_simulator.py. Original atlas record (`LIVNIUM_IDEA_ATLAS/04_TEST_QUANTUM_AND_SCIENTIFIC_MODELS/IDEAS/hist-q-06-q-06-cortex-dynamic-alpha-compression.md`)

Lean checks — [reverse_cnot](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-rl-01"></a>

## HIST-RL-01 · Capacity fixtures must respect representation complexity

**Exact 27-qubit resource lower bound.** A fully materialized 27-qubit vector uses exactly 2,147,483,648 amplitude bytes at complex128, or 1,073,741,824 at complex64. Runtime and temporary gate buffers can add to that payload. This checks byte arithmetic without recreating the formerly killed allocation.

Source details — LIVNIUM_MEMORY/REALCORE_LEGACY_SNAPSHOTS_AUDIT.md, section 1; test/lab/claims/claim_011_state_vector_8gb_cap/run.py. Original atlas record (`LIVNIUM_IDEA_ATLAS/04_TEST_QUANTUM_AND_SCIENTIFIC_MODELS/IDEAS/hist-rl-01-rl-01-capacity-fixtures-must-respect-representation-complexity.md`)

Lean checks — [dense_27_payload](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-sl-05"></a>

## HIST-SL-05 · Eyes source-version museum

**Historical hash-count scope corrected.** All 5,278 Eyes rows were rehashed from their original files and matched their manifest entries. They contain 68 distinct content digests. The full sacred-copy inventory has 5,319 rows and 72 distinct digests. Lean checks both frequency tables. The archived pairing of 5,278 with 72 merges two different scopes.

Source details — LIVNIUM_MEMORY/inventory/source_files.tsv; test/livnium-sacred copy/eyes/. Original atlas record (`LIVNIUM_IDEA_ATLAS/09_PRESERVE_HISTORY_AND_OPEN_QUESTIONS/IDEAS/hist-sl-05-sl-05-eyes-source-version-museum.md`)

Lean checks — [eyes_vs_full_tree](../Livnium/ArchiveMemoryNextFixture.lean)

<a id="hist-sl-07"></a>

## HIST-SL-07 · Basin replacement and failure-memory observer

**Observer-only loss confirmed.** The archived training function computes criterion(logits,labels), calls backward and optimizer.step, then writes failures/successes under no_grad. No call site reads difficulty or its batch boost in this training file. For any criterion, fixed logits and labels, Lean proves that changing this unused observer state leaves the loss identical. The reported cross-run accuracy difference is still not a matched-seed causality test.

Source details — test/livnium-sacred-v2/system/snli/nova_v3/train_snli_vector.py:158–190; test/livnium-sacred-v2/system/snli/nova_v3/core/failure_memory.py:202. Original atlas record (`LIVNIUM_IDEA_ATLAS/03_BUILD_MEMORY_AND_AGENTS/IDEAS/hist-sl-07-sl-07-basin-replacement-and-failure-memory-observer.md`)

Lean checks — [observed_loss_eq](../Livnium/ArchiveMemoryNext.lean)

<a id="hist-snap-01"></a>

## HIST-SNAP-01 · Content delta, not filename, defines a snapshot

**Normalized ZIP manifests reconciled.** The two Core ZIPs share 1,701 normalized paths: bytes matched on 1,691 and differed on 10. Twenty paths were exclusive to multi-basin and 12 exclusive to 0.0.3. All 360 GitNexus and 60 Nova ZIP file contents matched their extracted trees. Lean verifies the reconciliation of the observed counts; the source replay compares bytes per path.

Source details — LIVNIUM/ZIPS/by-original-location/test/ (Core, GitNexus and Nova ZIPs); test/GitNexus-main/; test/nova-memory-main/. Original atlas record (`LIVNIUM_IDEA_ATLAS/09_PRESERVE_HISTORY_AND_OPEN_QUESTIONS/IDEAS/hist-snap-01-snap-01-content-delta-not-filename-defines-a-snapshot.md`)

Lean checks — [zip_reconciliation](../Livnium/ArchiveMemoryNext.lean)

## Reproduction details

- The fresh DEM-05 frozen comparison used five separate 300-game training snapshots with seeds 1, 7, 42, 99, 2026. Both sides used the same per-game RNG seed (20000 + training_seed) × 1000 + game_index, 300 games per pair against the bridge heuristic. The cold field was newly constructed and untrained. Warm win totals by pair were 97, 103, 101, 112 and 79. Cold totals were 4, 2, 4, 5 and 2. The separate online continuation used the archived audit harness.
- The quantum random-input and geometric sampling replays fixed the RNG seed at 177. For the MPS check, the starting basis state was prepared by the native Pauli-X gate. For Q-02 the original GHZ comparison ran all 1,000 preparations.
- Native graph narration used the offline basin_narrator.narrate_basin function with its unmodified default parameters. Deep copies of the original four basin dictionaries, all 499 node records and 9,579 edges compared equal after every narration completed. The teaching examples and frozen comparisons test specific implementations.
- The standard-library source recount can be repeated with checks/replay_memory_history.py and the path to ALL LIVNIUM. The Dart test run resolved dependencies from the local cache. Original source files were read only.
