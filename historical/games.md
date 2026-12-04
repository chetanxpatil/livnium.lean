# Games, puzzles and search

[Historical results](../HISTORICAL.md)

<a id="hist-ae-01"></a>

## HIST-AE-01 · Violation-directed Ramsey search

**Saved count holds; checkpoint contains forbidden cliques.** All 136 checkpoint edges were loaded. Lean recounted 7 four-cliques in color 0 and 14 in color 1. Vertices (0,7,12,13) and (0,6,9,16) are explicit examples in the two colors. The archive’s reported 21 violations is correct.

Source details — LIVNIUM/MODEL/by-original-location/core/learn/ramsey/experiments/ramsey/checkpoints/ramsey_k17_k4.ckpt; test/livnium.core-0.0.1/experiments/ramsey/ramsey_checkpoint.py. Original atlas record (`LIVNIUM_IDEA_ATLAS/05_SOLVE_SEARCH_GAMES_AND_RULES/IDEAS/hist-ae-01-ae-01-violation-directed-ramsey-search.md`)

Lean checks — [archived_k17_has_violations](../Livnium/HistoricalSearch.lean)

<a id="hist-ae-03"></a>

## HIST-AE-03 · Coordinate/pair search on a toy cipher

**Claimed inverse fails.** The toy mixing stage sends bytes (1,0,0,0) to (1,0,0,1). Its advertised inverse applies the same map and returns (1,0,1,0). The original program also returned plaintext 1c375b78 after round-tripping its published 9abcdef0 example.

Source details — test/livnium.core-0.0.1/experiments/crypto/aes32_simple.py:89–101,182–198,200–213. Original atlas record (`LIVNIUM_IDEA_ATLAS/05_SOLVE_SEARCH_GAMES_AND_RULES/IDEAS/hist-ae-03-ae-03-coordinate-pair-search-on-a-toy-cipher.md`)

Lean checks — [toy_mixing_fails_inverse](../Livnium/HistoricalGameRules.lean)

<a id="hist-bsh-01"></a>

## HIST-BSH-01 · Basin-owned candidate state

**Independent candidate readout fails.** Both basin IDs A and B decoded the same global cell at weight 15. The native SAT result was true for each and the five-value CSP result was zero for each. Moreover, setting each of the five initial indices i to weight 10i always decodes to zero. A four-value domain decodes to 0,2,0,2.

Source details — Benchmark base test/lab/infected/python/clean=noba=back/arch-archive/benchmark/ — csp/csp_solver_livnium.py:117–153; sat/sat_solver_livnium.py:82–111; ../core/encoder/problem_encoder.py:624–632. Original atlas record (`LIVNIUM_IDEA_ATLAS/05_SOLVE_SEARCH_GAMES_AND_RULES/IDEAS/hist-bsh-01-bsh-01-basin-owned-candidate-state.md`)

Lean checks — [basin_identity_disappears](../Livnium/HistoricalSearch.lean) · [overwritten_candidate](../Livnium/HistoricalSearch.lean) · [domain_five_erases_choice](../Livnium/HistoricalSearch.lean) · [domain_four_erases_two_values](../Livnium/HistoricalSearch.lean)

<a id="hist-bsh-02"></a>

## HIST-BSH-02 · Strict solver-success semantics

**Saved success flags fail witness verification.** Every one of the 10 SAT and six CSP rows records solved=true. Lean validated only 1/10 SAT assignments and 0/6 CSP assignments against the actual inputs. The 30-clause, ten-variable SAT case sets x8=x6=x1=true and falsifies clause 5 (¬x8 ∨ ¬x6 ∨ ¬x1). The four-queens assignment puts all four queens in column zero.

Source details — Benchmark base test/lab/infected/python/clean=noba=back/arch-archive/benchmark/ — sat/sat_results.json and sat/satlib/test/*.cnf; csp/csp_results.json and csp/csplib/test/*.json. Original atlas record (`LIVNIUM_IDEA_ATLAS/05_SOLVE_SEARCH_GAMES_AND_RULES/IDEAS/hist-bsh-02-bsh-02-strict-solver-success-semantics.md`)

Lean checks — [saved_sat_scores](../Livnium/HistoricalSearch.lean) · [saved_csp_scores](../Livnium/HistoricalSearch.lean)

<a id="hist-bsh-03"></a>

## HIST-BSH-03 · Objective-identity preflight

**Unsigned and signed scores disagree.** On the exact saved G11 greedy cut, 1,294 edges cross. Of those, 661 have weight +1 and 633 have weight −1, giving a signed cut of 28. G12 gives 1,374 crossings but signed score 8. G13 gives 1,332 and 18. The three solver partitions have signed scores 18, 6 and 12.

Source details — Benchmark base test/lab/infected/python/clean=noba=back/arch-archive/benchmark/ — max_cut/max_cut_solver_livnium.py:78–99; max_cut/max_cut_results.json; max_cut/gset/G11, G12 and G13. Original atlas record (`LIVNIUM_IDEA_ATLAS/05_SOLVE_SEARCH_GAMES_AND_RULES/IDEAS/hist-bsh-03-bsh-03-objective-identity-preflight.md`)

Lean checks — [signed_cut_recounts](../Livnium/HistoricalSearch.lean)

<a id="hist-bsh-04"></a>

## HIST-BSH-04 · Tiny exhaustive oracle before scale

**Tiny exact oracles hold; a partition alone certifies no optimum.** On the four-cycle 0101 and 1010 cut all four edges. The all-zero partition is equally complete and cuts none. Lean checked all 16 partitions. A triangle with two colors has no proper coloring, regardless of whether a solver has returned a candidate.

Source details — Benchmark base test/lab/infected/python/clean=noba=back/arch-archive/benchmark/ — max_cut/max_cut_solver_livnium.py and csp/csplib/test/graph_coloring_triangle.json. Original atlas record (`LIVNIUM_IDEA_ATLAS/05_SOLVE_SEARCH_GAMES_AND_RULES/IDEAS/hist-bsh-04-bsh-04-tiny-exhaustive-oracle-before-scale.md`)

Lean checks — [all_four_cycle_cuts](../Livnium/HistoricalSearch.lean) · [two_color_triangle_impossible](../Livnium/HistoricalSearch.lean)

<a id="hist-gam-03"></a>

## HIST-GAM-03 · Online adaptation versus frozen policy

**Online and frozen policies can give different outcomes.** Two copies of one trained field played the same 64 per-game seeds against Random. Updating after every game gave X/draw/O counts 49/3/12. Freezing gave 32/11/21. At seed 8125 the former won and the latter drew. Against Heuristic and Minimax, both arms drew 64/64 in this setup. Lean recounted the recorded outcomes.

Source details — test/evaluate_tictactoe.py:204–241,248–279; LIVNIUM_MEMORY/GAMES_AUDIT_PROBE.py:325–335,384–421. Original atlas record (`LIVNIUM_IDEA_ATLAS/05_SOLVE_SEARCH_GAMES_AND_RULES/IDEAS/hist-gam-03-gam-03-online-adaptation-versus-frozen-policy.md`)

Lean checks — [paired_random_opponent_recount](../Livnium/HistoricalGameRules.lean)

<a id="hist-gam-04"></a>

## HIST-GAM-04 · Transition-aware credit assignment

**A starting-state key cannot give correct credit to every move.** From 123/456/7_8, moving the blank right decreases Manhattan distance from 1 to 0. Moving it up raises it to 2. Both moves use exactly the same stored pre-action feature. In a matched frozen sign-of-progress control on 2,668 moves, state-only inputs scored 1,537 correct and before/after features scored 2,668.

Source details — test/experiment_sliding.py:131–157,197–230; LIVNIUM_MEMORY/GAMES_AUDIT_PROBE.py:517–559. Original atlas record (`LIVNIUM_IDEA_ATLAS/05_SOLVE_SEARCH_GAMES_AND_RULES/IDEAS/hist-gam-04-gam-04-transition-aware-credit-assignment.md`)

Lean checks — [state_key_ambiguous_credit](../Livnium/HistoricalGameRules.lean) · [move_credit_needs_more_than_start](../Livnium/HistoricalGameRules.lean)

<a id="hist-gam-06"></a>

## HIST-GAM-06 · Search-demo versus algorithm boundary

**The source starts admit short exact solutions.** The archived sliding start 25_/163/478 reaches the target in 8 moves and cannot do so in 7. The sorting start [8,3,1,4,7,0,9,6,2,5] is a single ten-cycle. Lean proved that nine direct swaps sort it and no shorter arbitrary-swap sequence can. The archive reports 3,714 and 1,345 annealing iterations respectively; iterations include proposals and do not measure minimum moves.

Source details — test/demo_sliding_puzzle.py; test/demo_sorting.py; LIVNIUM_MEMORY/GAMES_AUDIT_PROBE.py:613–633,665–710. Original atlas record (`LIVNIUM_IDEA_ATLAS/05_SOLVE_SEARCH_GAMES_AND_RULES/IDEAS/hist-gam-06-gam-06-search-demo-versus-algorithm-boundary.md`)

Lean checks — [saved_shortest_path_eight](../Livnium/HistoricalGameRules.lean) · [nine_direct_swaps](../Livnium/HistoricalGameRules.lean) · [nine_is_optimal](../Livnium/SwapDistance.lean)

<a id="hist-r30-03"></a>

## HIST-R30-03 · Pattern-frequency manifold diagnostics

**Current histogram projections cannot predict every next histogram.** On cyclic rows 00010011 and 00011001 all 16 four-bit counts agree. Their next rows are 10111110 and 10110111, with two versus one occurrences of 1111. No deterministic projection and decoder of those input counts can recover that count on both. A fresh predictor reached one-step R² 0.6205 on separate test trajectories; this is compatible with the collision.

Source details — core/learn/rule30/PHASE3/code/extract_pca_trajectories.py:45–77; core/learn/rule30/PHASE3/code/fit_full_dynamics.py:37–75; test/lab/livnium/packages/livnium_core/src/livnium_core/emergence/rule30.py:48–68. Original atlas record (`LIVNIUM_IDEA_ATLAS/05_SOLVE_SEARCH_GAMES_AND_RULES/IDEAS/hist-r30-03-r30-03-pattern-frequency-manifold-diagnostics.md`)

Lean checks — [fourgram_collision](../Livnium/HistoricalGameRules.lean) · [sixgram_collision](../Livnium/HistoricalGameRules.lean) · [no_projected_fourgram_rollout](../Livnium/HistoricalGameRules.lean)

<a id="hist-rl-03"></a>

## HIST-RL-03 · Representation-collision kill test

**The complete-coloring coordinate map collapses.** Integer weights times binary colors have zero fractional part, so every complete binary coloring has coordinates (0,0,0). The all-zero K5 has a monochromatic triangle. Coloring a five-cycle separately from its complement avoids one. The original coordinate method gave both the identical triple.

Source details — test/livnium.core-0.0.1/archive/pre_core_systems/quantum/hierarchical/examples/ramsey_number_solver.py:180–214. Original atlas record (`LIVNIUM_IDEA_ATLAS/05_SOLVE_SEARCH_GAMES_AND_RULES/IDEAS/hist-rl-03-rl-03-representation-collision-kill-test.md`)

Lean checks — [every_coordinate_collapses](../Livnium/HistoricalSearch.lean) · [same_coordinates_opposite_validity](../Livnium/HistoricalSearch.lean)

<a id="hist-rl-04"></a>

## HIST-RL-04 · Separate validator value from search narrative

**Compiled validator agrees on the full small input domains tested.** All 67,720 comparisons with an independent clique enumerator agreed, checking every coloring for n=3 through 6 and k=3 through min(n,4). Exactly 12 of the 1,024 K5 colorings avoid monochromatic triangles, a count Lean recomputed. No K6 coloring avoids them; the native minimum is 2, attained by 1,760 colorings.

Source details — test/livnium.core-0.0.1/archive/ramsey/ramsey_core.c:71–145,209–296; test/livnium.core-0.0.1/archive/ramsey/setup_ramsey_core.py. Original atlas record (`LIVNIUM_IDEA_ATLAS/05_SOLVE_SEARCH_GAMES_AND_RULES/IDEAS/hist-rl-04-rl-04-separate-validator-value-from-search-narrative.md`)

Lean checks — [exhaustive_five_vertex_oracle](../Livnium/HistoricalSearch.lean)

<a id="hist-sud-01"></a>

## HIST-SUD-01 · Local candidate-context learner

**The 27 local bits cannot identify every forced digit.** Two uniquely completable boards give identical row, column and box presence vectors at the top-left cell. The forced answers are 1 and 2. Lean checked all 729 possible triples for the three holes on each board. On the same 2,907 held-out cells, the original model got 1,547 correct and smallest legal digit got 1,540. Training resubstitution was 25,929/44,240.

Source details — test/livnium_sudoku.py:72–104,137–164; LIVNIUM_MEMORY/SUDOKU_AUDIT_PROBE.py:151–191. Original atlas record (`LIVNIUM_IDEA_ATLAS/05_SOLVE_SEARCH_GAMES_AND_RULES/IDEAS/hist-sud-01-sud-01-local-candidate-context-learner.md`)

Lean checks — [same_input_unique_sudoku_targets](../Livnium/HistoricalGameRules.lean) · [local_predictor_misses_one](../Livnium/HistoricalGameRules.lean)

## Reproduction details

### Solver and graph fixtures

The SAT evaluator uses a positive and a negative variable mask per source clause. The CSP evaluator checks each original distinctness or diagonal constraint against the saved assignment. The graph evaluator reads the endpoints, crossing status and signed weight of every edge in G11, G12 and G13 against both saved partitions. The extractor checks archive keys, lengths and domains. Source SHA-256 digests are embedded beside the checked data. [Lean fixtures](../Livnium/HistoricalSearchData.lean) · [Fixture extractor](../checks/historical/rebuild_search_fixture.py)

In the SAT table, the ten correct-clause counts in archive order are 3/3, 26/30, 34/40, 47/50, 91/100, 51/60, 67/80, 107/120, 128/150 and 82/90. For the two-color triangle, 4-, 5-, 6- and 8-queens and 4×4 Sudoku, the six correct-constraint counts are 2/3, 6/7, 5/11, 14/16, 27/29 and 1/12. A failed assignment leaves open whether a different assignment solves that instance. The two-color triangle also has an independent impossibility proof.

The K17 record uses all 136 edges from the checkpoint rather than its metadata count. The native validator comparison built the original C extension in a temporary directory. A separate enumeration computed every monochromatic clique of the tested size and compared results coloring by coloring. [C validator replay](../checks/historical/replay_ramsey_validator.py)

### Game controls

For tic-tac-toe, a field trained for 500 games at seed 42 was copied twice. Both copies received the same seeds, 8120 through 8183, for each opponent. One copy updated its field after each game and the other copy stayed frozen. Against Random, the X and O anchor counts in the online arm finished at 192 and 142. The frozen arm kept its initial field. A seed identifies the RNG stream; the two policies can reach different positions as soon as their actions diverge. [Paired game replay](../checks/historical/replay_games.py)

For the sliding-puzzle control, the two classifiers used the same labels and the same disjoint boards. A seed-17 shuffle of all reachable boards supplied 4,000 training starts and 1,000 test starts. All legal one-move successors supplied 10,597 training and 2,668 test transitions. A frozen logistic classifier saw either the nine original distance features or those nine features for both ends of a move. Its target was the sign of the change in Manhattan distance. This measures the information available for assigning that label. [Matched sliding control](../checks/historical/replay_sliding.py)

### Two Sudoku puzzles with forced, different answers

Start with this puzzle. The second puzzle interchanges every given 1 and 2 and keeps all three blanks in place.

```text
..3456789
456789123
789123456
.34567891
567891234
891234567
345678912
678912345
912345678
```

At the top left, each of the row, column and box contains precisely digits 3 through 9 in both puzzles. The original 27-bit feature vector is therefore `001111111` repeated three times. For the blanks at row/column (1,1), (1,2), (4,1), the only legal fillings are **(1,2,2)** and **(2,1,1)** respectively. The Lean test checks all 9³ fillings of each board. This differs from the earlier counterexample using a single puzzle with two valid completions.

The seed-zero model replay used the original training routine (44,240 cells), then 20 fresh solution-generation calls with four masks per solution. Every control used the same 2,907 empty cells. Model and legality-masked model both scored 1,547 correct, smallest legal digit 1,540, and a location-frequency model 300. Choosing uniformly among legal candidates gave 1,522.28 expected correct. Those differences describe this split. [Model and puzzle replay](../checks/historical/replay_games.py)

### Rule 30

At width eight, the two cyclic rows in R30-03 have identical current four-bit histograms. The impossibility proof allows any deterministic transformation of that histogram, including a fitted linear PCA map. A separate width-eleven example has identical six-bit histograms: `00001000101` and `00001010001`. Their successor counts for `100111` are 1 and 0.

The saved linear one-step predictions on 499 archived phase-3 rows give R² = 0.582373. The archived phase-2 state includes frequencies from two consecutive times and the phase-3 PCA used the complete trajectory. For a separate current-information-only control, I fitted an eight-component PCA and a linear decoder using 16 width-63 trajectories (seeds 0–15). On 16 unseen trajectories (seeds 16–31), each with 64 transitions, one-step R² on the full 16-bin next histogram was 0.620467. Carrying the current histogram forward gave −1.231490. [Rule and codec replay](../checks/historical/replay_rule_controls.py)
