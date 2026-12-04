# Detailed verification results

Each entry identifies a source rule, its assumptions, and the result of checking it. A Lean proof covers every input quantified in its statement. A native replay runs the cited original implementation on the specified examples. A saved-data recount checks historical outputs. Source paths start at the supplied `ALL LIVNIUM` folder unless the section gives a narrower base.

[New historical checks](HISTORICAL.md) · [Results overview](README.md) · [Coverage by atlas record](COVERAGE.md)

## Contents

- [Graph certificates and the search objective](#finding-1)
- [Lattice size, inheritance and readouts](#finding-2)
- [Input collisions, streaming and learned readouts](#finding-3)
- [Games and Sudoku](#finding-4)
- [Historical geometry and cyclic flow constraints](#finding-5)
- [Numbered interference and Qiskit claims](#finding-6)
- [Numbered claims 008–012](#finding-7)
- [Quantum benchmark claims 013–017](#finding-8)
- [Replay of the saved formula-recovery predictions](#finding-9)
- [Rigid rotations, face turns and spatial moments](#finding-10)
- [Spin lifts and orientation lookup](#finding-11)
- [Moving frames and streaming traversal](#finding-12)
- [Product spectrum and arithmetic degeneracy](#finding-13)
- [Collapse observability and historical rules](#finding-14)
- [Chord descent and the November 22 matter models](#finding-15)
- [Rule 30 and quantum simulation](#finding-16)
- [Historical language representations](#finding-17)
- [Bit-block compression and foveal addresses](#finding-18)
- [CUR-33 semantic retention and sensor X-ray](#finding-19)
- [Native pile, Nova memory, and thread readouts](#finding-20)
- [Holocron, Ansible, and Precog](#finding-21)
- [Governance and incentives (HIST-GOV-01 through HIST-GOV-10)](#finding-22)

<a id="finding-1"></a>

## Graph certificates and the search objective

The original saved COMPASS certificate is `Livnium-Project/research/ramsey/witness_n24.json`. Its 276 edge colors are encoded as symmetric row masks in [Ramsey.lean](Livnium/Ramsey.lean), with the source SHA-256 beside them. The `no_red_four` and `no_blue_five` theorems quantify over every increasing tuple of valid vertices. On 24 vertices this covers all 10,626 four-sets and all 42,504 five-sets. The original independent checker returned zero forbidden cliques.

The separate seed-zero run of `research/ramsey/cayley_cube_ramsey.py:38–93` returned connection indices 3, 6, 7, 12, 14, 16, 19, 20, 22, 23. Lean checked the adjacency rows extracted from that run, symmetry, degree ten at every vertex, and the same clique exclusions. The saved COMPASS graph has varying degrees. These are two independent colorings. Lean also verified the 5-cycle and Paley(17) lower-bound examples from lines 23–35. The archived Paley(43) claim is recorded in `docs/history/FINDINGS.md:47–51`. Modulo 43, 1 is a nonzero square and −1 is a nonsquare. Even after imposing increasing endpoint order, all ten positive differences among 0, 1, 10, 11 and 24 are squares.

In the separate stochastic R(5,5) solver, flipping one edge changes the objective only through five-sets containing its endpoints. Lean proves that summing the corresponding changes equals a full objective recount. The proof assumes the supplied incidence list contains exactly those sets. I compared the original delta routine with full recounts for all 15 edges on 64 seeded six-vertex graphs. All 960 agreed. This establishes the update arithmetic and leaves the search for a new bound open. Source `uantum/ramsey/livnium_ramsey_v2_stochastic.py:61–117`. [Edge-flip proof](Livnium/EdgeFlip.lean)

<a id="finding-2"></a>

## Lattice size, inheritance and readouts

| Claim or interpretation | Verdict and evidence |
|---|---|
| The four exposure classes have the stated sizes. | **Holds.** With k = N−2 interior positions on each axis, summing indicators over all three axes gives k³, 6k², 12k and 8. At N=5 a fixed 27-symbol alphabet cannot cover all 125 cells one-to-one. The older recovered generalized implementation explicitly scales the alphabet with N³. The unqualified fixed-alphabet wording occurs in `Livnium-Project/docs/core/FORMULAS.md:13–18,46–95`. [Hierarchy proofs](Livnium/Hierarchy.lean) |
| The nested ledgers add. | **Holds for the stated branching convention.** With all 27 cells hosting a side-three cube, the two-level ledger is 13,608. With only 26 doorways hosting a child it is 13,122. The retained center count for the latter satisfies 25 × centers + 1 = 26ᵈ. Source `packages/livnium-core/src/livnium_core/hierarchy.py:20–34` under `Livnium-Project` and `docs/core/REARRANGEMENT.md:50–59`. [Hierarchy proofs](Livnium/Hierarchy.lean) |
| A root sum plus all retained details recovers the original field. | **Holds at every finite depth** in the exact integer model, including negative leaf values. Within each block, subtracting the sum of the first 26 entries from the total recovers the last. Induction recovers every complete leaf field. Storing the root and all details takes exactly 27ᵈ scalar slots. The original NumPy transform restored every tested leaf through depth four in a new seeded run. Source `Livnium-Project/research/inward-space-check-2026-11-22/test_inward_space.py:143–186`. [Sum-tree proof](Livnium/SumTree.lean) |
| A parent’s weight passes to its children. | **Conditional.** The recovered implementation normalizes the shares of a positive budget. At zero budget it gives each child 1/n. Native code returned 1 from a zero parent with 27 children, and 9 from a parent of weight 9 with the same child count. Source `Livnium-Project/recovered/quantum/python-lab/core/recursive/inheritance.py:29–39,79–107`. [Budget proofs](Livnium/Conservation.lean) |
| The Dart floor and fixed global ledger hold together. | **Counterexample.** In a 3³ cube set two raw-weight-one cells to 0.1 and 1,000, and keep the other cells at their base values. Applying the floor and then normalization changed the first cell to 0.00721218057 and restored the total to 81 within rounding. At side 85 and every larger positive odd side, the default 10% floors themselves exceed the 9N² budget. Every smaller allowed odd side passes the total-floor feasibility inequality. Source `core/lib/src/conservation.dart:19–36`, `basin.dart:78–81`. [Floor proofs](Livnium/Conservation.lean) |
| Two tunneling swaps undo each other. | **False for the effective weights at default cost.** For adjacent corner and edge cells the native corner weight went from 0.648 to 0.5866503491 after two swaps, with total approximately 81. This distinguishes the underlying exchange from the full costed update. Source `core/lib/src/tunneling.dart:21–48`. [Exact witness](Livnium/Conservation.lean) |
| Layer expressions compose and transfer depth information. | **Qualified.** Both signed-depth change and symbolic-weight change add over consecutive transitions. The base-27 magnitude decodes exactly. The expressions `*1\|*2` and `*5\|*6` yield the same full result, including delta 1 and weight change 9. Source `Livnium-Project/packages/livnium-core/src/livnium_core/layer_language.py:43–77`. [Layer proofs](Livnium/Readouts.lean) |
| Frame-fixed pruning leaves a short spine. | The exact count is **mᵈ** when m local doorways clear the threshold. Query (1,0,0) at threshold ½ admits nine doors. Native counts were 1, 9, 81, 729 and 6,561 at depths 0–4. This gives an exponential survivor set for that query. Source `Livnium-Project/packages/livnium-core/src/livnium_core/ping.py:327–349`. [Pruning proof](Livnium/Readouts.lean) |
| A Hebbian threshold of three requires three distinct coactivation events. | **False for the public iterable API.** One call containing A,A,A,B reaches the threshold. The source counts pairs of positions; the contribution of two distinct cells is the product of their multiplicities. The native callback reported strength 0.30000000000000004. The image encoder enumerates each pixel coordinate once. Its direct Z-axis turn also preserves z, so the direct move stays on the input face. Source `core/lib/src/hebbian_learner.dart:48–78`, `concept_encoder.dart:30–41`. [Input proofs](Livnium/Readouts.lean) |
| A shared classical table and two bits suffice for reconstruction. | **Holds for four agreed labels.** With the shared state fixed independently of the input, five distinct possible basins cannot all decode correctly from two bits. The classical proposal appears in `Livnium-Project/recovered/quantum/python-lab/core/QUANTUM_INTERNET_IDEAS.md:62–81,148–166`. [Finite-channel proof](Livnium/Channels.lean) |

<a id="finding-3"></a>

## Input collisions, streaming and learned readouts

- **Spelling fingerprint.** The ASCII branch filters nonletters and uses at most 18 letters. PyTorch returned exactly equal 256-dimensional fingerprints for `cat` and `c-a-t`, and for `abcdefghijklmnopqrs` and `abcdefghijklmnopqrt`. Lean shows the equality of effective inputs for every choice of letter anchors. See `research/chat-brain/char_fingerprint.py:29–59` under `Livnium-Project`. [Input proofs](Livnium/ModelInputs.lean)
- **Word order.** The directed-pair probe distinguishes AB from BA. ABBA and BAAB instead have the same counts for every ordered pair. The original function returned AA=1, BB=1, AB=2 and BA=2 for both. The separate mean-pooled NLI input also gives the same exact vector when subject and object swap positions in one sentence. See `research/language-probes/relational_sentence_embed.py:56–74` and `models/collapse-nli/train_collapse_embeddings.py:275–279`. [Input proofs](Livnium/ModelInputs.lean)
- **Qwen evaluation harness.** In a local test of the actual parser, “not entailment; the answer is contradiction” was scored as entailment. Lean checks the priority of the substring loop on this concrete response. This tests evaluation logic; model inference was outside the check. See `research/qwen-hook/qwen_probe.py:45,71–80`. [Parser witness](Livnium/ModelInputs.lean)
- **Image updates.** For unit pixel values and equal positive unit wells, initial state −¼ and strength ½, two one-pixel steps end at ¾. Fusing the pair into one chunk ends at 7/4. I ran the original PyTorch span function and observed 0.75 and 1.75. This quantifies the implementation’s documented change of step granularity. See `research/vision/img_collapse_pure.py:206–224`. [Pixel witness](Livnium/ModelInputs.lean)
- **Color groups.** Any shared group shift accompanied by the opposite shift in all its color offsets preserves the materialized color vectors. Initializing offsets from the old checkpoint reproduces the old raw wells exactly only when the added group vectors are zero. The code samples small random groups. See `research/vision/pixel_color_group.py:100–102,125–135`. [Color algebra](Livnium/ModelInputs.lean)
- **Streamed noun scores.** At every score threshold, chunked top-k and global top-k retain the same number of scores above threshold, provided the logits are the same. This determines their score multisets. Equal-scoring items admit multiple valid ID choices. A fresh CPU comparison using the stored weights for “cat dog” returned identical states, five IDs and loss. This example tests parity, not model quality or timing. See `lets_clean_it/livnium/benchmarks/trained-streaming/model.py:72–96,108–135`. [Ranking proof](Livnium/StreamingScores.lean)

<a id="finding-4"></a>

## Games and Sudoku

[Games.lean](Livnium/Games.lean)

Lean module: `Livnium/Games.lean`. The Sudoku fixture is the saved `example.puzzle` and `example.solution` pair in `test/_ORGANIZED/02_Experiments/Sudoku/livnium_sudoku_policy_rl_g60_e5000.json`. Paths are relative to ALL LIVNIUM.

| Atlas record | Result |
|---|---|
| HIST-SUD-05, puzzle identity | The saved puzzle has exactly 40 givens. Lean checked two distinct completions against all nine rows, all nine columns, all nine blocks, and every given. Their top-left digits are 7 and 2. Exact match to the stored answer rejects the second valid completion. The native independent counter returned 2 with its cap set to 2. See `LIVNIUM_MEMORY/SUDOKU_AUDIT_PROBE.py:31–88`. |
| HIST-SUD-04, repeated rejected action | The archived environment rejects a digit that differs from its stored solution, even when that digit begins another valid completion. Sending the alternative top-left digit 2 for all 123 allowed steps earned −1 each time and left the board unchanged. Lean proved that any deterministic policy using only the board remains stuck for any remaining budget once its selected action leaves that board unchanged. The archive's own trace independently shows zero board changes over 123 steps. See `test/_ORGANIZED/02_Experiments/Sudoku/livnium_sudoku_policy_rl.py:149–173,194–214`. |
| HIST-SUD-02, first wrong commitment | The pure solver chooses an empty cell and fills it once. Lean proved that a nonzero wrong digit precludes exact equality with the stored solution at every later step. With multiple completions, this theorem concerns the exact-source metric. See `test/_ORGANIZED/02_Experiments/Sudoku/livnium_sudoku_pure.py:166–195`. |
| HIST-SUD-03, candidate ordering | Lean proved that permuting the legal candidate list leaves unchanged whether any branch admits a completion. It says nothing about the work to find one. The source sorts the same candidate set and then tries all branches until success. See `test/_ORGANIZED/02_Experiments/Sudoku/livnium_sudoku_hybrid.py:101–121`. |
| HIST-GAM-05, sliding-puzzle features | Lean found the same per-slot feature (0,1,1,0,2,0,0,0,1), in units of one quarter, for the two reachable layouts 152430786 and 152436708 (0 is the blank). Exhaustive legal blank swaps in Lean give optimal solution lengths 5 and 7. The source audit's independent BFS over all 181,440 reachable states confirmed both distances and feature vectors. See `test/_ORGANIZED/02_Experiments/Games/experiment_sliding.py:52–63,82–96,100–118` and `LIVNIUM_MEMORY/GAMES_AUDIT_PROBE.py:517–559`. |
| HIST-GAM-01, chess symbol transport | Lean proved two-sided inversion for any sequence of the primitive symbol swaps, allowing identical endpoints. In the original continuous chess harness, all 1,000 random transitions and 22 targeted transitions matched the position reference, with zero symbol-multiset failures on the random replay. After e2–e4, e7–e5, Python-chess reported clocks (0,2), while the decoder yielded (0,1). Rules and special-move classification came from Python-chess. See `test/livnium/transforms.py:44–71`, `test/evaluate_chess/decoding.py:53–67` and `LIVNIUM_MEMORY/GAMES_AUDIT_PROBE.py:130–207,253–265`. |
| HIST-GAM-02, mate ranking | Under the check-and-reply-count definition, a top-ranked move must be mate whenever any legal move mates. Lean proved this for arbitrary candidate lists. The original baseline selected a mate on 15/15 retained handcrafted puzzles and 100/100 seeded generated puzzles. See `LIVNIUM_MEMORY/GAMES_AUDIT_PROBE.py:209–232,267–293`. |

<a id="finding-5"></a>

## Historical geometry and cyclic flow constraints

[ArchiveGeometry.lean](Livnium/ArchiveGeometry.lean) · [BlockFlow.lean](Livnium/BlockFlow.lean)

| Record | Checked result |
|---|---|
| HIST-CG-01 | Taking the minimum key over all 24 proper cube rotations is invariant to a prior rotation. Lean checks that multiplication by each rotation permutes the full enumeration, then proves that this permutation preserves the minimum for arbitrary fixed-width world keys. The historical training split used the same 40 underlying worlds in both sets. Its 720 test rows changed the orientations. See `test/.codex_memory_staging/CUBE_GEOMETRY_LINEAGE_AUDIT.md:141–163`. |
| HIST-CG-02 and HIST-AE-02 | Lean proves the directional partition identity (2m+1)³ = 1+6m+12m²+8m³ for every natural m. A cell lies at a cube's exact geometric center precisely when each index i satisfies 2i+1 = side. Such an index exists exactly for odd side lengths and is unique. See `LIVNIUM_MEMORY/CUBE_GEOMETRY_AUDIT_PROBE.py:24–38` and `test/.codex_memory_staging/IDEA_LEDGER.md:762–771`. |
| HIST-OT-01 | The unit-sphere cap budget accepts 14 neighbors and rejects 15. For n ≥ 2, moving the nonnegative terms and squaring reduces the cap inequality to 4(n−2)² ≤ 3n², which Lean checks at each endpoint. The original implementation returned 1.875644347 and 2.009618943 against its cutoff of 2. Even **two** unit neighbors can overlap. Put their centers at (2,0,0) and (8/5,6/5,0). Both have squared distance 4 from the core; their squared distance from each other is only 8/5. The native cap check accepts them with total 0.267949192. |
| HIST-OT-03 | I ran all 12 archived tetrahedron matrices and compared every ordered product with the stored table at absolute tolerance 10⁻⁹. **50 of 144 products were missing.** Two matrices, indices 3 and 7, send tetrahedron vertices outside the vertex set. Each floating coefficient lay within 2.78×10⁻¹⁶ of its nearest signed-coordinate coefficient. Lean checks the rounded table in exact integer arithmetic, reproducing both bad indices and all 50 missing products. For example, index 3 sends (1,1,1) to (−1,1,1). |
| HIST-R30-01 | In every cyclic binary row, the number of triples ending at a given two-bit vertex equals the number starting there. The proof closes an arbitrary walk and cancels its endpoint terms, covering empty rows and singleton rows as well. Balance alone allows one 000 loop and one 111 loop, but neither ordering of those loops can form the windows of a width-two binary ring. See `core/learn/rule30/PHASE1/docs/DEBRUIJN_STATUS.md` and `core/learn/rule30/PHASE1/code/verify_invariants_are_flow.py`. |

The cap and tetrahedron sources are under `test/lab/infected/python/clean=noba=back/arch-archive/`, in `core-o/classical/livnium_o_system.py:51–93` and `core-t/classical/livnium_t_system.py:104–120,173–258`, respectively.

<a id="finding-6"></a>

## Numbered interference and Qiskit claims

[Interference.lean](Livnium/Interference.lean)

All seven native Python runners passed their own checks in this audit. Each ran from a byte-identical local copy using the archive’s embedding-benchmark Python environment. All three Qiskit scripts ran. The Lean 4.36.0 module `Livnium/Interference.lean` also compiled with warnings treated as errors. The claim index at `test/lab/claims/README.md:12–19` lists the first three cards. The numbered directories supply the other four. All paths in the table are relative to `test/lab/claims/`.

| Card and source | Native result and scope |
|---|---|
| CLAIM-001 · `claim_001_interference_exists/run.py:162–177` | **Passed.** Seeds 0, 1 and 2, each with 800 burn-in steps and 120 evaluation steps, yielded mean decision L1 gaps of 0.01572, 0.02761 and 0.00987 and argmax disagreement rates of 8.33%, 18.33% and 6.67%. All exceed 0.008 and 5% respectively. Maximum initial A/B mass mismatch was under 2.4 × 10⁻¹⁶. The analogous mass-cloud L1 gaps were 0.41069, 0.68854 and 0.22033. |
| CLAIM-002 · `claim_002_decoherence_collapses_to_mixture/run.py:22–45` | **Passed.** At K = 64 independent phase scrambles per readout, decision gaps fell to 0.00431, 0.00484 and 0.00425 on the same seeds. Each was below both the runner’s 70%-of-coherent threshold and half the original gap. Flip rates fell to 1.67%, 5.00% and 6.67%. The last seed had equal flip rates in both conditions, which the runner accepts. A positive residual remained on all three seeds. |
| CLAIM-003 · `claim_003_k_convergence/run.py:19–39` | **Passed for its endpoint criterion.** For K = 8, 32 and 128 the gaps were 0.008649, 0.005186 and 0.004157 on seed 0, and 0.010783, 0.005838 and 0.004034 on seed 1. Both final gaps fell below 80% of their starting values. These finite observations leave the asymptotic decision-readout rate open. |
| CLAIM-004 · `claim_004_scaling_robustness/run.py:24–54` | **Passed at the three tested sizes.** Across 16, 64 and 256 agents, seeds 0 and 1, K = 32, each coherent gap exceeded 0.006 (range 0.01003–0.03293). The decohered/coherent gap ratios ranged from 0.2002 to 0.3567, below the 0.85 cutoff in all six cases. |
| CLAIM-005 · `claim_005_k_sensitivity_at_scale/run.py:20–46` | **Passed on four comparisons.** Moving from K = 16 to 128, the two gaps at 64 agents went from 0.006439 to 0.003876 and 0.006930 to 0.003623. At 256 agents they went from 0.005140 to 0.003493 and 0.004511 to 0.002594. All ratios were below 0.85. |
| CLAIM-006 · `claim_006_phase_ablation_effect/run.py:24–48` | **Passed.** Mean phase coherence was 0.256 in full mode, 0.191 after scrambling and 1.000 with phases zeroed. The thresholds apply to the scrambled (< 0.35) and zeroed (> 0.80) conditions. Lean also proves squared phase coherence equals one for every nonempty collection of zero phases. |
| CLAIM-007 · `claim_007_qiskit_benchmark/run.py:18–38` | **Passed the execution check.** All three scripts completed on Qiskit ad hoc data. Livnium test accuracy was 51.25% in v1, 50.00% in v2 and 48.75% under both v3 readouts. On the v3 comparison, logistic regression scored 58.75% and the RBF SVM 65.00%. The runner sets no performance threshold. This experiment uses a generated classical dataset and classical software classifiers. It measures no hardware quantum advantage. |

### What Lean establishes

1. Multiplying a scalar complex amplitude by a unit phase preserves squared magnitude. Adding two amplitudes introduces exactly twice the dot product of their real/imaginary pairs. The cross terms cancel exactly on averaging opposite relative phases **before normalization**. A two-mode example with A = (1, 1) and B = (1, −1) proves a coherent first-mode probability of one while each individual cloud assigns one half. The source uses separate class decisions, with agent weights proportional to absolute amplitude, and a cloud observable based on squared magnitude. See `test/lab/idea/accuracy_court_v0_2_complex.py:241–260` and `test/lab/idea/interference_test_v2.py:40–56,142–145,166–187,205–218`.
2. The source normalizes each superposition before reading it. For two unequal positive starting mass weights and unequal positive scramble gains, Lean factors the exact difference between averaging normalized fractions and normalizing the average. An explicit two-mode example with starting masses 4:1 and independent, equally likely unit phases drawn from the four combinations of real part ±3/5 and imaginary part ±4/5 has mean first-mode mass **517/680** (0.760294). The original mixture assigns **4/5**. This rules out a universal claim that phase cancellation automatically commutes with normalization. These finite phases differ from the source’s continuous phase sampler.
3. An additional native control used the source’s actual uniform phase sampler and mass readout. Two identical L2-normalized copies of (2, 1) give mixture first-mode mass 0.8. Over 50,000 independent scrambles at seed 1102, the average first-mode mass was **0.70370** (Monte Carlo standard error 0.00127). This isolates the cloud observable with fixed starting states. The decision experiments in the table also evolve distinct A, B and superposed states.
4. For independent fair signs, Lean proves that the sum of n terms has mean squared magnitude n, giving mean square 1/n for the sample mean when n is positive. A specific sample path (+1, −1, +1) goes from squared mean zero after two draws to 1/9 after three. An average-case sampling rate does not guarantee a monotone error on each realized path. Applying a rate to the court’s normalized class readout would need additional assumptions.
5. The source computes phase coherence as the absolute mean of the unit phase directions. Resetting all phases to zero aligns every direction with (1, 0) and gives coherence one for any nonempty sample. The scrambled value is empirical. See `test/lab/idea/phase_ablation_sweep.py:50–53,74–90`. The Qiskit dataset and v3 baseline comparison are in `test/lab/idea/qiskit_benchmark_v3_baseline_phasegate.py:164–239`.

<a id="finding-7"></a>

## Numbered claims 008–012

[ClaimControls.lean](Livnium/ClaimControls.lean)

Paths below are relative to `ALL LIVNIUM/test/lab`. The five numbered atlas cards point to these archived claim directories. `Livnium.ClaimControls` passed Lean 4.36.0 with warnings treated as errors.

| Claim | Disposition and evidence |
|---|---|
| **CLAIM-008** | **Reward arithmetic verified.** `claims/claim_008_reward_engine_alignment/reward_system.py:28–53` computes w·alignment·correctness + rate·time, returning the full result and recording rounded components. Lean proves the separate alignment and time differences. At defaults w=2 and rate=−0.005, increasing alignment helps a correct prediction, has no effect at zero correctness, and increasing time strictly reduces reward. All three original Python tests passed. The slope signs depend on constructor arguments. |
| **CLAIM-009** | **A faster learning rate is unestablished.** In `claims/claim_009_alignment_reward_training_snli/run.py:126–143` the “reward-controlled” branch computes the scalar into unused `_r`, then zeroes all phases after every step independent of correctness. The README describes scrambling wrong predictions. The saved two-seed curves were higher at checkpoints 1 and 2 and lower at each of the remaining four. Mean final dev accuracy was 0.328125 against baseline 0.337890625, down 0.9765625 percentage points. Lean verifies that this decrease still passes the allowed 0.02 margin. Coherence rose from 0.51843 to 0.99903. Lines 198–212 require a coherence increase exceeding 0.05 and allow up to 0.03 lower accuracy at checkpoint 3. These are stored training results; training was not rerun. |
| **CLAIM-010** | **Local bound proved and simulation threshold reproduced.** For every deterministic ±1 response assignment Lean proves signed CHSH is −2 or +2. Every finite mixture with nonnegative rational weights summing to one has signed expectation in [−2,2] when the same mixture is used for all settings. The archived `claims/claim_010_lhv_falsifier_chsh/lhv_sampler.py:15–40` gave 2.0000 on 200,000 draws. The runner requires ≤2.000001 on its local sampler and >2.2 on its quantum simulator. Direct replay of the relocated `chetan's core/livnium_core/tests/demo_chsh.py` with seed 416 and 20,000 trials per setting gave **2.8245**. This was a two-qubit state-vector simulation; the finite-mixture theorem concerns expectations. |
| **CLAIM-011** | **Payload ceiling proved; the RSS sweep did not establish a simulator ceiling.** `claims/claim_011_state_vector_8gb_cap/run.py:32–54,72–96` fills an array with ones and samples the process's current RSS. With 8 GiB solely for amplitude data, 29 complex128 qubits and 30 complex64 qubits use exactly 8 GiB. The next qubit doubles that payload. At N=32 Lean verifies 64 GiB and 32 GiB respectively. The saved sweep labels 32 the maximum observed for both types, but it stops at 32 and stores respective RSS snapshots of only 828,506,112 and 4,051,140,608 bytes. The measurements can describe this storage pattern and instrument; they do not show arithmetic-intensive general evolution under an 8 GiB resident budget. No large state-vector allocation was performed in this pass. |
| **CLAIM-012** | **Constructed GHZ representation and Z-basis correlations verified.** `claims/claim_012_mps_capacity_100_layers/run.py:42–99,115–147,175–179` writes a bond-two GHZ network directly. “100 layers” sets the chosen node count, 4×26×100=10,400, with no sequence of 100 entangling circuit layers. Lean proves the binary support along a surviving bond path and tensor payload 64(N−1) bytes for N≥2. A fresh construction at 10,400 sites used **665,536 tensor bytes**. In a small native 26-site replay, 50 trials at sites (0,13,25) split 25 all-zero and 25 all-one, with no mixed triples. The saved 10,400-site run had 22 and 28 across 50 trials; its marginal gate is an absolute count difference ≤20. Tensor storage excludes Python container overhead and contraction work. |

<a id="finding-8"></a>

## Quantum benchmark claims 013–017

[QuantumBench.lean](Livnium/QuantumBench.lean)

The proof module is `Livnium/QuantumBench.lean`. Each source path below is under `test/lab/claims/` in ALL LIVNIUM. Claims 013–016 were rerun from byte-for-byte copies of their original scripts; result files were written in the workspace.

| Record | Reproduction and scope |
|---|---|
| CLAIM-013, TFIM ground state | At N=10 and J=h=1, the chi≤32 imaginary-time run gave energy error per site 4.852×10⁻⁸ against dense diagonalization. The mean-X and mean-ZZ errors were 1.639×10⁻⁴ and 1.822×10⁻⁴. All three source thresholds (10⁻³, 0.02, 0.02) passed. Lean independently proved that the J=1 diagonal Ising term on any open chain has energy −(N−1)+2 times its number of domain walls. The transverse-field benchmark is numerical. See `claim_013_tfim_ground_state/run.py:141–162,248–297`. |
| CLAIM-014, real-time quench | For N=8, h=0.7→1.4, dt=0.05, 40 steps, the chi=32 run had minimum fidelity 0.9999683 versus the dense reference. The central entropy rose from 0.620751 to a maximum of 0.921642 nats, passing the 0.05 minimum increase. That run used maximum bond dimension 16. The chi=8 run also observed 16 during initialization because preparation uses max(chi,16). Entropy here is calculated from the dense, normalized final-state snapshot at each time. See `claim_014_tebd_quench_entanglement/run.py:109–121,189–195,227–305`. |
| CLAIM-015, GHZ stabilizers | In the N=50, chi=2 contraction, the global X string and all 49 adjacent ZZ products gave 0.9999999999999998, within the 10⁻¹² tolerance. Lean proved why any positive-length GHZ state is stabilized: X exchanges the two equal-weight strings, and any two valid Z positions produce net sign +1 on each string. See `claim_015_ghz_stabilizers/run.py:29–72,75–110`. |
| CLAIM-016, Schmidt spectra | Across every nonempty bipartition, Lean established a two-product decomposition of the unnormalized GHZ amplitude, an identity 2×2 minor, and two normalized squared Schmidt weights of 1/2. This gives rank 2, singular values 1/√2, and entropy one bit by the entropy formula. At N=12, all 11 native GHZ cuts had rank 2. The depth-six, seed-zero circuit attained ranks 2,4,8,16,32,64,32,16,8,4,2. The random-state result is for that circuit and threshold. See `claim_016_schmidt_spectra_chi_growth/run.py:46–91,110–125`. |
| CLAIM-017, entropy scaling | The source computes entropy from the most recent two-site update's singular values, then compares its peak across bonds against log N. The acceptance condition only checks positive slope. Lean constructed two gauges of the same three-site state with local squared weights (1/2,1/2) and (1/5,4/5), while the physical squared Schmidt weights stay (1/2,1/2). Local update singular values require the appropriate canonical environments to represent a global bipartition. See `claim_017_tfim_entanglement_scaling/run.py:81–112,128–168,180–203,228–250`. |

The 017 measurement discrepancy also occurs in the original implementation. At h=J=1, chi_max=128, dt=[0.08,0.04,0.02] and 80 steps per stage, a dense reconstruction and SVD of **the same final MPS** gave:

| N | Script maximum entropy (bits) | Dense maximum entropy (bits) |
|---:|---:|---:|
| 6 | 1.996545 | 0.473057 |
| 8 | 2.994241 | 0.515146 |
| 12 | 4.989633 | 0.571917 |

The archived 017 claim directory contained no saved fit result. This comparison uses three smaller chains; the original 20-point N=32–256 sweep was not rerun. The reported entropy observable already disagrees with its defining Schmidt calculation on those smaller chains. Neither a positive fitted slope nor the hard-coded zero `discarded_weight_maxbond` field (`run.py:143–153`) establishes the claimed critical scaling.

<a id="finding-9"></a>

## Replay of the saved formula-recovery predictions

[BenchmarkEvidence.lean](Livnium/BenchmarkEvidence.lean) · [BenchmarkData.lean](Livnium/BenchmarkData.lean)

The inputs were the NPZ files referenced at `Livnium-Project/docs/FORMULA_RECOVERY_CHECK.md:136–141`. The original experiment wrote the row indices, gold class IDs, and mode-specific predicted class IDs at `Livnium-Project/research/formula-recovery/check_recovery.py:318`. This replay independently counted those labels. It executed no model inference or training.

| Archived static comparison | Correct / total | Accuracy |
| --- | ---: | ---: |
| April cross-encoder, reference | 8,282 / 9,824 | 84.3037% |
| April cross-encoder, shuffled final states | 8,282 / 9,824 | 84.3037% |
| April cross-encoder, constant final state | 8,282 / 9,824 | 84.3037% |
| April cross-encoder, repository analytical replacement | 8,287 / 9,824 | 84.3546% |
| April bi-encoder, reference | 7,489 / 9,824 | 76.2317% |
| April bi-encoder, repository analytical replacement | 6,757 / 9,824 | 68.7805% |
| April bi-encoder, printed-energy exact-gradient replacement | 6,730 / 9,824 | 68.5057% |
| March joint-retrained analytical reference, development | 8,148 / 9,842 | 82.7881% |
| March joint-retrained analytical reference, test | 8,084 / 9,824 | 82.2883% |

The cross-encoder reference and shuffled runs agree on **every predicted class ID**. The constant control changed one predicted class ID and preserved the number correct. The bi-encoder repository replacement changed 1,916 predicted class IDs, including 1,210 examples that became incorrect and 478 that became correct. The net loss was 732 correct predictions, or 7.4511 percentage points. For the joint-retrained checkpoint, the original `full` column denotes its intended analytical reference. The two April `full` columns denote the learned static collapse reference. See `check_recovery.py:219–270` and `docs/FORMULA_RECOVERY_CHECK.md:41–61,92–98` for those distinctions.

### Data binding and machine checks

Each archive path below is relative to `Livnium-Project/.local/verification/formula-recovery/`.

| Saved archive | SHA-256 |
| --- | --- |
| `cross-test/predictions.npz` | `f93b036c92e8b34b9e4593ded10d12219b5564aed774c2eab7d5a36e1055127c` |
| `bi-test/predictions.npz` | `6e0d8a6afbc6a8f2c5c00a999a91b4c3cef7b9423aaf880cce7b8cbbec105392` |
| `joint-test/predictions.npz` | `003da0194bb25d54f103eb6e0c306cd76030232975d56e221f42afa5732080c3` |
| `joint-dev/predictions.npz` | `2d4ee7b037e625ae98feabacd6d70392aa598823857671509e40f468d594bc12` |

NumPy loaded the originals using `allow_pickle=False`. Their row indices were unique and strictly increasing. All three test archives had identical gold labels and row indices, permitting one shared test-label column. Every selected source column was a 1D integer array of IDs 0, 1, or 2. A direct equality count in NumPy gave the results above. Independently, I packed each ID column into a low and a high bit plane and decoded it back to the original array, checking every row.

`Livnium/BenchmarkData.lean` contains the resulting class-ID columns, their NPZ key names, and the archive hashes. Bit i in each plane describes row i. `Livnium/BenchmarkEvidence.lean` verifies valid IDs and width, compares the two class bits at each row, counts mismatches, and verifies correctness switches. A fresh `lake build Livnium.BenchmarkEvidence` passed, including all kernel-reduced proofs. The saved prediction replay establishes the empirical counts on these arrays. The saved deployment summaries, trained dynamics, performance on other samples, and generalization across seeds are outside these proofs.

<a id="finding-10"></a>

## Rigid rotations, face turns and spatial moments

[CubeMoves.lean](Livnium/CubeMoves.lean)

All Python references in this section are relative to `lets_clean_it/livnium/packages/livnium-core/` under ALL LIVNIUM. The Lean module is `Livnium/CubeMoves.lean`.

| Source claim | Result |
|---|---|
| Three 90° generators form the 24-element cube rotation group, acting as S₄ on its four body diagonals. `src/livnium_core/rotations.py:2–10,19–55` | Lean verified 24 distinct coordinate actions. Each appears as an explicit generator word, all 576 products lie in the table, and every entry has a two-sided inverse. Closure under the three generators proves that every finite word belongs to the table. The action realizes each permutation of the four undirected body diagonals exactly once. |
| The six layer moves permute 27 cells, preserve exposure, fix the core and six face centers, and are reversible. `src/livnium_core/moves.py:9–15,28–69` | Lean checked all six moves on all positions. Each has exact order four. It proved that reversing an arbitrary finite scramble and applying the inverse moves recovers every position. |
| A rigid rotation transforms the dipole as a vector and the quadrupole as a rank-two tensor. `src/livnium_core/lattice.py:90–96,112–135` | Lean proved the component transformation laws for every list of integer charges and every generated signed-permutation matrix. Positions and moments use exact integers. |
| The monopole survives any permutation. The module summary singles it out as the only quantity surviving every move. `src/livnium_core/lattice.py:81–98` and `tests/test_moments.py:4–11` | Lean proved that the trace of the quadrupole also survives every sequence of the six face turns for every integer charge field. Each turn preserves squared distance to the origin cell by cell, and tr(Q) is the sum of charge times squared distance. On the 3×3×3 grid this squared distance equals the exposure class. |
| A face turn can change the dipole and quadrupole. `tests/test_moments.py:96–109` | Two unit charges at (1,1,0) and (0,1,0) give an exact example. A right face turn takes squared dipole magnitude from 5 to 3 and Qyy from 2 to 1. Mass stays 2 and trace stays 3. The implemented state pullback moves a token by the inverse of the slot map. Either direction gives these same four scalar results. |

Original Python tests for rotations, moves and moments ran with 17 passes. Independent calls to the original implementations confirmed all 576 group products, all 24 distinct actions on diagonals, six permutations of order four and 162 trace checks (one unit charge on each of 27 cells and each of six turns). Python also reproduced the two-charge witness.

The source compares the face moves to the physical Rubik's cube with about 4.3×10¹⁹ states (`moves.py:17–20`). Its `solved_state` records a position for each token and omits cubie orientation (`moves.py:59–69`). Because the seven centers/core are fixed and corners and edges stay in their own classes, the represented labelled states have at most 8! × 12! = 19,313,344,512,000 possibilities even before parity constraints. This is a counting upper bound from the checked class restrictions. The exact order of the face-turn permutation group was not established here.

<a id="finding-11"></a>

## Spin lifts and orientation lookup

[Orientation.lean](Livnium/Orientation.lean)

All source paths below are relative to `Livnium-Project/` under ALL LIVNIUM. The proof module is `Livnium/Orientation.lean`.

**Composition requires a sign.** The history table describes an SO(3)→SU(2) homomorphism (`docs/history/FINDINGS.md:36`). The lift uses the angle-halving formula and acknowledges the double cover (`recovered/simulation/cortex-v1/mps/rotation_to_pauli.py:22–32,153–189`). Its original T10 test accepts equality up to global phase on 20 sampled pairs (`recovered/simulation/cortex-v1/mps/tests/test_rotation_to_pauli.py:251–283`).

Lean checked all 24 canonical lifts using primitive integer multiples of unit quaternions. The omitted scale is positive. All 48 signed representatives are distinct, the two signs have the same spatial matrix, and the 24 projected matrices cover the rigid group. Exact matrix entries have zero division remainder. All 576 canonical products compose correctly after identifying the two signs. For the source convention on half-turn axes, 368 products keep the canonical sign and 208 require a minus sign. The x-axis half-turn gives a short counterexample to strict composition. Both possible lifts square to −1, while the spatial half-turn squared is the identity. Choosing the other sign cannot repair strict multiplicativity.

Running the archived v1 Python functions gave the same 368/208 split. All 576 pairs agreed up to sign within 5.67×10⁻¹⁶ in the largest component. The x half-turn squared had maximum componentwise distance 2.0 from +I and 1.23×10⁻¹⁶ from −I. The exact finite proof concerns the 24 cube orientations.

**T13 applies to uniform, position-based readouts.** The historical statement is at `docs/core/FORMULAS.md:132–142`. The implemented alpha averages absolute directional cosines over the moved positions (`recovered/simulation/cortex/lattice.py:104–120,167–177`). Lean verified that all 24 starting orientations permute the 27 positions. Consequently every position-based sampling function, including one that skips fixed cells, produces exactly the same multiset of values for a given move, and an order-insensitive statistic has the same exact result. A distinguished token initially at +x moves under a z-turn. It stays fixed under the same z-turn when a y-oriented start has placed it on the z-axis. This limits the inference for label-dependent observables.

The original v2 `Lattice.apply` matched explicit coordinates on all 576 transitions, with max absolute alpha discrepancy 0.0. On the seeded 4,096-move stream it matched all responses and final coordinates, again with max discrepancy 0.0. The composition and alpha arrays occupy 576 and 192 bytes respectively. Repeating the nine-repetition protocol using the benchmark's original direct/lookup functions gave median 9.975 µs and 0.118 µs per move, or 84.8× in this run. The saved run reported 90.1× for this comparator. The cited 497× value belongs to a different historical comparison. Timings depend on the machine and run. Sources: `benchmarks/geometry/benchmark_orientation_lookup.py:26–54,56–103` and `docs/ORIENTATION_LOOKUP_CHECK.md:20–27,30–55`.

<a id="finding-12"></a>

## Moving frames and streaming traversal

[PingFrames.lean](Livnium/PingFrames.lean)

Paths here are relative to `lets_clean_it/livnium/` under ALL LIVNIUM. The Lean module is `Livnium/PingFrames.lean`.

The reference algorithm stores the initial frame and one additional prefix product for each nested step, then transports each doorway with the frame *before* its step. Its final direction uses the frame *after* the last step. See `packages/livnium-core/src/livnium_core/ping.py:24–45,135–154`. The streaming implementation instead carries the current frame and position and adds each transported doorway as it arrives (`benchmarks/core-streaming/streaming.py:19–59`).

Lean proved that, at every finite depth, the streaming doorway sequence has the same order as the reference list. The final frame and position equal the last entries of the two reference histories for every initial pose. Pausing after any prefix and resuming from its pose gives the same result as running the concatenated steps. For valid cube rotations, the final frame stays in the group, the final direction retains its squared length, and supplying the known steps in reverse undoes the traversal exactly.

Two verified examples give the limits of the summary and of the similarity score.

- From the identity pose, the local steps +x, −x, +z and +y, −y, +z end at (0,0,1) in the same frame. Their intermediate world positions differ. Lean proved that no function of this final pose can reconstruct both paths. The original Python matcher assigns them prefix agreement 0 and mean alignment 1/3. The original regression fixture uses these paths (`benchmarks/core-streaming/test_streaming.py:88–95`).
- For a one-step +x doorway, choose the identity child frame on the first ping and a y quarter-turn on the second. Their first world doorways are identical unit vectors. Lean computes different final directions, +x and −z. The original matcher returns score 1.0 with prefix agreement 0, consistent with the score only using shared world doorways (`packages/livnium-core/src/livnium_core/ping.py:295–312`).

The original streaming regression file passed all 27 cases, including all 624 doorway/frame pairs with all 26 terminal directions and 1,000 seeded paths at depths 0–80 (`benchmarks/core-streaming/test_streaming.py:19–64`). Lean establishes functional equivalence for finite sequences. The historical allocation percentage in CUR-22 is a runtime measurement, outside that exact argument.

<a id="finding-13"></a>

## Product spectrum and arithmetic degeneracy

[Spectrum.lean](Livnium/Spectrum.lean)

The archived experiment builds the unweighted combinatorial graph Laplacian on the 343 points of the 7×7×7 grid (`test/livnium_symmetry_spectrum.py:30–44`). Its interpretation connects the multiplicities to irreducible representations of the proper cube group (`test/livnium_symmetry_spectrum.py:4–16,96–105`). The later audit identifies a Cartesian product of paths and complementary one-dimensional eigenvalues (`LIVNIUM_MEMORY/SYMMETRY_SPECTRUM_LINEAGE_AUDIT.md:100–175`). The new proof is `Livnium/Spectrum.lean`.

**The grid has 70 distinct product eigenvalues.** Lean proved entry by entry that the grid Laplacian is the sum of three copies of the path Laplacian, one acting along each axis. It checked the seven one-dimensional eigenvectors at all seven sites, including both endpoints, checked that each has first component 1, and checked their mutual orthogonality. The product-eigenvalue identity gives the three-dimensional value as a sum of one eigenvalue per axis.

The computation works with integer triples a+b·t+c·t² with t³=t²+2t−1. For t=2cos(π/7), the seven path values follow the cosine recurrence. The separate eigenvector checks avoid relying on numerical cosine approximations. Lean counted the 343 ordered sums and obtained the following histogram.

| Multiplicity | Number of levels |
|---:|---:|
| 1 | 7 |
| 3 | 36 |
| 6 | 20 |
| 15 | 6 |
| 18 | 1 |

Every pair of distinct level triples has an exact separation certificate. Lean checked that multiplying their difference by an explicit cubic-algebra element gives a nonzero integer constant. Thus two distinct triples cannot evaluate to the same number at a real root of the defining cubic. This argument uses no eigensolver tolerance.

**The levels of multiplicity 15 and 18 combine different axis-permutation families.** Lean proved μ₁+μ₆ = μ₂+μ₅ = μ₃+μ₄ = 4. The level at 4 includes exactly the sorted mode triples (0,1,6), (0,2,5), and (0,3,4), each with six coordinate permutations. The level at 4+μ₁ includes (1,1,6), (1,2,5), and (1,3,4), contributing 3+6+6=15. The equalities arise from arithmetic even between triples that cannot be related by permuting the axes.

The original audit probe was rerun against the archived source (`LIVNIUM_MEMORY/SYMMETRY_SPECTRUM_AUDIT_PROBE.py:117–167`). Its numerical eigensolver reproduced the histogram, with maximum discrepancy 2.67×10⁻¹⁴ from the analytic sums. It found 84 unordered index triples and seven collisions of families. All 24 proper and 24 improper signed-axis transformations had zero measured Laplacian commutator. The archived random graph had five connected components; all ten connected control graphs and the anisotropic separable control had 343 distinct numerical levels. These are results of that finite probe. The formal proofs above concern the isotropic grid.

<a id="finding-14"></a>

## Collapse observability and historical rules

[Ledger.lean](Livnium/Ledger.lean)

Lean 4.36.0 accepted `Livnium/Ledger.lean` with warnings treated as errors. Sources below start at `ALL LIVNIUM`.

### CUR-35 · The historical 0.38 ring

A fresh counterexample uses the full routed update, its default strengths, zero residual, and three distinct unit anchors. The label anchor is E, the initial state is (1, 0, 0, 0), and the following rows give the anchors.

| Anchor | Coordinates |
| --- | --- |
| E | (19, 43, 17, 1) / 50 |
| C | (19, −43, 17, 1) / 50 |
| N | (7, 24, 0, 0) / 25 |

Initially, both E and C have cosine 0.38 with the state. The routed label force vanishes. The neutral-boundary multiplier is one, leaving an active neutral pull of strength 0.05. The new state is exactly (0.97, 0.04, 0, 0). Lean checks all four unit norms, the normalized neutral direction, the inactive clamp, and a strict increase in squared E cosine. The new cosine differs from 0.38, so V = (0.38 − cosine)² rises from zero. The archived `collapse_dynamic` invocation yielded 0.41511111931543143 for the new cosine and 0.001232790699582462 for V. It ran one layer with an E basin seeded to the E anchor and with spawning and adaptation disabled.

This counterexample rules out the full-map equilibrium and universal zero-residual descent interpretations. The ring is the exact zero set of the isolated label divergence. The historical document itself gives the combined-force fixed-point equation and labels its sampled decreases as empirical. See `livnium-sacred/archive/runs/livnium_collapse_equation.md:7–24,63–103`, `DOCUMENTS SAVES/livnium-sacred/system/snli/nova_v3/core/vector_collapse_engine.py:38–46,160–200`, and `sacred_ring_counterexample`.

The archived proximity function claims a range of [0, 1] and returns 1 − |a − b|. Its exact range for a, b ∈ [−1, 1] is [−1, 1]. The lower endpoint is attainable with the state parallel to one anchor and antiparallel to the other. Native `boundary_proximity(1, -1)` returned −1. In the full update a negative multiplier reverses the neutral boost. Source at `DOCUMENTS SAVES/livnium-sacred/system/snli/nova_v3/core/physics_laws.py:89–108`, theorems `boundary_range`, `boundary_can_be_negative`.

### CUR-07 · Ledger monotonicity

The ledger filters exact-tagged energy records and compares adjacent batch means with an additive tolerance. Lean verifies two limitations. Every one-record trace passes for every possible energy. A two-record trace can pass with a strictly falling mean while an individual member increases. The exact example changes sample energies (0, 0) to (½, −1). Source at `lets_clean_it/livnium/packages/vector-collapse/src/vector_collapse/ledger.py:82–108,131–140`; theorems `singleton_always_passes` and `batch_mean_masks_increase`.

A native static gradient run used one anchor (1, 0), one layer, α = 0.2, and a three-member batch with inputs (0.016, 0.012), (0, 1), (0, 1). Its recorded means fell from −0.26666668 to −0.33163223. The first sample’s energy rose from −0.8 to −0.60266438, while `energy_monotone()` returned true. Running the first sample alone in the routed branch produced that increase and returned true again. This branch recorded only the final energy. Source at `Livnium-Project/packages/vector-collapse/src/vector_collapse/engine.py:284–315`. The earlier audit documented these measurement effects with a different batch at `Livnium-Project/research/math-audit/audit_vector_collapse.py:129–134,177–187`.

### CUR-06 · Zero-initialized residual

Lean verifies that every output coordinate of a fully zero-weight, zero-bias final affine layer contributes exactly zero on any list of finite rational hidden activations. The source separately subtracts anchor forces in the update. Zeroing the learned residual therefore leaves those forces active. Source at `lets_clean_it/livnium/packages/vector-collapse/src/vector_collapse/engine.py:52–62,175–182`, theorem `zero_final_residual`. The modern one-minus-cosine rule’s nonunique aligned fixed states are addressed in the separate Dynamics module.

### CUR-12 · Ideal and implemented cosine gradients

For any finite list of rational state and gradient coordinates satisfying h·g = 0, Lean proves ‖h − αg‖² = ‖h‖² + α²‖g‖². Thus an ideal tangent Euler step generally increases squared norm. The writer’s additive 10⁻⁸ denominator yields a separate exact counterexample to the claim that the implemented formula is everywhere the ideal cosine gradient. For h = target = (1, 0), the ideal gradient vanishes. At strength 0.2 the source formula gives a positive outward displacement below the clamp. The native `PureReplyBrain.collapse_step` returned first coordinate 1.0000000039999999 in float64. See `lets_clean_it/livnium/research/exact-gradient/pure_reply.py:343–352,418–434`, `tangent_step_norm`, and `writer_epsilon_moves_aligned`. None of these algebraic checks measures the trained system’s reply quality.

<a id="finding-15"></a>

## Chord descent and the November 22 matter models

[Chord.lean](Livnium/Chord.lean) · [Physics.lean](Livnium/Physics.lean)

Both modules passed Lean 4.36.0 with warnings treated as errors. Source locations are relative to `ALL LIVNIUM/Livnium-Project`.

### Chord distance

For a fixed unit target, let r > 0 be the initial state norm, c ∈ [−1, 1] its directional cosine, d ≥ 0 its distance to the target, and s ∈ [0, 1] the strength. The unit-target law of cosines gives d² = r² + 1 − 2rc. The raw step advances s(1−c) along the chord. Lean proves the new squared distance (d − s(1−c))² is at most d². The lemma works over a linearly ordered field with those scalar hypotheses. Euclidean geometry supplies the distance identity and straight-line update. The norm clamp, numerical normalization, varying anchors, and learned drift are outside this lemma. See `Livnium/Chord.lean`, `bounded_chord_descent`; source algorithm at `models/premise-generator/premise_from_hyp.py:114–119`; author’s audit at `docs/VECTOR_COLLAPSE_MATH_AUDIT.md:13–41`.

A Lean-checked counterexample explains the strength hypothesis. From −0.1 with target +1 and strength 1.2 the distance grows from 1.1 to 1.3. I ran the original method with this strength supplied explicitly and reproduced the increase. The model’s learned-strength sigmoid at `models/premise-generator/premise_from_hyp.py:97–99` keeps that value outside its trained range. A separate float64 run of the original method tested 81 angles × 7 radii × 5 strengths from 0 through 1. Across 2,835 steps, the maximum observed increase was zero.

### Matter and cosmology

All references in this section start at `research/sponge-physical-maths-2026-11-22/`.

| Finding | What was checked |
| --- | --- |
| Equation-of-state matching | The chosen default constants give transition pressure 192, energy densities 696.96 and 996.96, and chemical potential 1389 on both sides. The low-phase sound-slope algebra gives 0 ≤ cₛ²/c² < 1 throughout 0 < n ≤ 0.64 when evaluated on that branch. The implemented coexistence interval, inclusive at both ends, has slope zero; the high phase has slope 1/3. Lean declarations are `eos_transition_matching`, `default_low_phase_causal`, and `plateau_and_high_slope`. Source definitions appear at `eos_check.py:35–69,88–98,128–144`. |
| Endpoint discrepancy | `REPORT.md:39–52` gives a row for n = 0.64 with slope 0.647948 and bulk modulus 576. These are the limiting low-branch values, exactly 300/463 and 576. The actual source assigns that point to coexistence and returns 0 and 0. The `low_side_and_endpoint` theorem checks both meanings. Native calls at the predecessor floating-point value and at exactly 0.64 gave (0.6479481641468681, 575.9999999999997) and (0, 0), respectively. Pressure agrees on both sides. |
| Classical FLRW bounce | With positive density, positive scale factor, the supplied homogeneous Friedmann and acceleration equations, and no separate cosmological constant, H = 0 and positive acceleration require k > 0 and ρ + 3p < 0. A flat classical patch satisfying H² = ρ with ρ > 0 cannot have H = 0. Lean checks the pointwise algebra over a linearly ordered field. Source at `REPORT.md:56–72` and `gr_check.py:38–67`. |
| Effective corrected model | Given the separate effective flat equations H² = ρ(1−ρ), 2Ḣ = −3(1+w)ρ(1−2ρ), and w > −1, critical density ρ = 1 implies H = 0 and Ḣ > 0. See `effective_critical_bounce` and `gr_check.py:79–125`. The equations are assumptions of this model. The theorem concerns the instantaneous criterion and does not prove existence of a spacetime trajectory. |

I reran the source’s 5,000-point default EOS variant, its three matched classical and effective trajectories (w = 0, 1/3, 1), and its closed de Sitter control in memory. The classical flat controls continued contracting to their finite cutoff. At the effective bounce the returned densities were within 9 × 10⁻¹³ of one, and the reported analytic Ḣ values were 1.5, 2, and 3. The closed classical de Sitter control also bounced while saturating the null energy condition. These conditional equations and bounded simulations do not test a physical substrate or the formation of a new universe.

<a id="finding-16"></a>

## Rule 30 and quantum simulation

[Rule30.lean](Livnium/Rule30.lean) · [Quantum.lean](Livnium/Quantum.lean)

Lean 4.36.0 accepted both modules with warnings treated as errors. Source paths below start at `ALL LIVNIUM`. All native measurements in this note were rerun against the source files.

### Rule 30

| Finding | Result and scope | Evidence |
| --- | --- | --- |
| Recovered Boolean rule | The reported algebraic normal form gives the original truth table on all eight neighborhoods. Its cyclic rollout therefore agrees at every step, for every finite starting row. | `Livnium/Rule30.lean`, theorems `extracted_eq_table`, `table_as_xor_or`, `rollouts_agree`. Original table and boundary code at `test/lab/livnium/packages/livnium_core/src/livnium_core/emergence/rule30.py:25–35,48–87`. Extractor at `lets_clean_it/livnium/archive/rule30/extract_formula_rule30.py:37–69,90–104`. |
| Predicting next population | For every cyclic row, summing the counts of 001, 010, 011 and 100 gives the exact number of ones after one step. Lean generalizes a previously bounded check to all widths. | `next_population`. Source check at `Livnium-Project/benchmarks/rule30/check_research.py:104–125`. |
| Predicting the next histogram | Rows 001011 and 001101 have identical three-bit pattern counts and different successor counts. Hence every deterministic predictor that sees only these eight counts must fail on some row. Both rows nevertheless have four ones after the step. | `collision`, `no_histogram_forecaster`. Original witness at `Livnium-Project/benchmarks/rule30/check_research.py:92–102`. |

The archived training function, run afresh with its original settings, predicted `01111000` in lexicographic input order and returned the ANF `R ⊕ C ⊕ C·R ⊕ L`. The source primitive independently matched the next-population formula on all 2,047 rows of widths 0 through 10. Exhaustive native enumeration found no histogram collisions with different successor histograms below width six. The Lean file proves the width-six obstruction. Center-column periodicity, balance, and shortcut complexity remain outside these statements. The source discusses those questions at `Livnium-Project/docs/RULE30_RESEARCH_CHECK.md:143–160`.

### Quantum and capacity

| Finding | Result and scope | Evidence |
| --- | --- | --- |
| Recursive capacity | A 5³ root and 3³ subdivision per cell give 94,625 total cells through depth two and 2,555,000 through depth three. The depth-two loop creates 10,513 registers of up to ten qubits when it processes every geometry successfully. | `Livnium/Quantum.lean`, `hierarchy_counts`. `Livnium-Project/recovered/quantum/python-lab/core/recursive/recursive_geometry_engine.py:115–142,161–173` and `Livnium-Project/recovered/quantum/python-lab/quantum_core/test_true_quantum_recursive_accurate.py:21–76`. These are counts of cells and sequential operations. |
| Dense storage | At 16 bytes per complex entry, the square single-qubit-gate operator uses exactly 16 × 4ⁿ bytes, including 256 MiB at 12 qubits and 16 GiB at 15. | `dense_operator_scaling`, `dense_operator_examples`. `Livnium-Project/recovered/quantum/python-lab/core/quantum/true_quantum_layer.py:35–43,69–85`. Other memory use adds to the operator size. |
| GHZ circuit | On each Hadamard branch, the adjacent CNOT chain copies the first basis bit into its initially zero suffix at any length. The inverse cascade restores every basis input. | `ghz_branch`, `chain_roundtrip`. Cortex gate and circuit at `Livnium-Project/recovered/simulation/cortex/mps.py:26–28,146–153,193–199`. The proof concerns ideal basis-state gates. |
| Historical MPS | Its two-qubit helper returns copies of its input tensors. For the post-Hadamard probabilities (½, 0, ½, 0), preserving those values fails the CNOT Bell target (½, 0, 0, ½). | `copying_fails_bell`. `Livnium-Project/recovered/quantum/python-lab/quantum_computer/geometry/level1/mps_geometry_in_geometry.py:25–51,70–92`. The direct probe found the tensors unchanged and fidelity 0.24999999999999994, reproducing the documented failure. |
| Dense CNOT threshold | A new exact counterexample starts from a normalized state with a positive amplitude below 10⁻¹². The first CNOT discards it and two CNOTs fail to restore it. This tests an exact reversibility interpretation of the dense gate. | `dense_cutoff_counterexample`. The explicit threshold is at `Livnium-Project/recovered/quantum/python-lab/core/quantum/true_quantum_layer.py:108–131`. Native execution on valid control 0 and target 1 sent the initial `10` amplitude of about 2 × 10⁻¹⁴ to zero. |

The existing Cortex benchmark prepared GHZ on 8, 500, and 1,000 sites with maximum bond dimension two. Each run returned fidelity 1.0 to the printed precision, zero invalid results among 64 measurements, and inverse all-zero fidelity 1.0. The tensor arrays occupied 896, 63,872, and 127,872 bytes, respectively. The checks and tolerance appear in `Livnium-Project/benchmarks/quantum/check_capacity.py:83–128`. They concern those circuits and settings. General entangled-state accuracy, quantum hardware capacity, and maximum feasible site count remain unestablished.

<a id="finding-17"></a>

## Historical language representations

[HistoricalLanguage.lean](Livnium/HistoricalLanguage.lean)

Lean 4.36.0 accepted `Livnium/HistoricalLanguage.lean` with warnings treated as errors. Paths below are relative to `ALL LIVNIUM`.

| Atlas record | Result | Original source |
| --- | --- | --- |
| HIST-IA-02 | For every pair of nonempty tokens over the source’s 27-digit alphabet, cube coordinates agree **if and only if the initial digits agree**. The remaining three geometric features are functions of those coordinates because the token signatures are nonnegative. This gives exactly 27 possible nonempty six-feature token types, including the apostrophe initial. | `test/lab/infected/archive/nova_v3/text/geom_encoder.py:22–27,94–147` |
| HIST-IA-03 | Permuting the non-padding characters preserves every projected coordinate's exact arithmetic mean for arbitrary fixed projection outputs. Pooling also removes token boundaries. Splitting the same characters as `["a","bc"]` or `["ab","c"]` gives the same vector. | `test/lab/infected/archive/nova_v3/text/sanskrit_encoder.py:53–85,121–150` |
| HIST-CEM-01 | In the orthonormal probe basis, injection at position p multiplies its p-th coefficient by 1+α. Lean proves that independent sign flips of arbitrary input coefficients preserve **every unnormalized pairwise dot product**, including both squared norms. Consequently each exact normalized angle is preserved. | `test/cube_embed/angle_ops.py:100–121,165–193`, `test/cube_embed/field.py:93–109` |
| HIST-CEM-02 | For symmetric scalar edge weights, traversing the edges in reverse order with reversed endpoints leaves their arithmetic mean unchanged. The archived angle is symmetric because it uses the dot product of the two unit states. This computation supplies an unsigned loop statistic. | `test/cube_embed/field.py:104–109,137–149` |
| HIST-CEM-03 | Lean checks all 13 archived cycles, including closing edges. Every step uses one of the 54 measured undirected lattice edges. Thus the loop block is computable from the edge angles. The source also computes every neighbor mean from those edges' cosines. Storing the angles as float32 introduces rounding when reconstructing the other blocks. | `test/cube_embed/field.py:113–170`, `test/cube_embed/loops.py:24–89` |
| HIST-NM-05 | For each coordinate of nonempty token rows centered on its exact arithmetic mean, the residual sum is zero. Subtracting that mean translates the maximum and preserves the variance numerator. Adding the mean back to the residual maximum recovers the original maximum. Thus the observer vector and the original (mean, max, standard deviation) carry the same exact summary information. | `test/observer_vision_test.py:10–17` |

**Native checks.** The geometric encoder produced 27 distinct initial feature vectors. Appending either of two suffixes left every one unchanged. The archived phoneme encoder with a seeded 12-dimensional projection differed by 4.47 × 10⁻⁸ on the anagram `cat/tac`; the token-boundary example matched bit for bit.

On a seeded 27D unit input, negating the base vector left the entire 94-component angle signature bit-identical. Independently flipping selected probe-axis signs changed it by at most 5.41 × 10⁻⁷. Across all 13 loops the maximum native reversal difference was 2.78 × 10⁻¹⁷. Reconstructing the loop and neighbor blocks from the float32 edge block gave maximum errors of 1.50 × 10⁻⁸ and 7.73 × 10⁻⁸, respectively.

I ran the two original observer feature functions in isolation with a supplied 37-by-9 float64 embedding fixture, bypassing the script’s historical dataset and model loaders. Maximum absolute errors were 1.03 × 10⁻¹⁶ for the zero residual mean, 4.45 × 10⁻¹⁶ for reconstructed maxima, and zero for the standard deviations. These checks cover the representations. They do not establish a trained classifier's accuracy or compare downstream semantic quality.

<a id="finding-18"></a>

## Bit-block compression and foveal addresses

[Representations.lean](Livnium/Representations.lean)

All source paths are relative to `ALL LIVNIUM`. The accompanying Lean module is `Livnium.Representations`.

| Claim | Result and source |
|---|---|
| Default basis-block codec | `core/lib/src/quantum_compression.dart:16–41` reads qubits 0 through 4 in big-endian order via `true_quantum_register.dart:35–39,127–140`. Lean proves the code is floor(x/32), gives all 32 preimages of every code, and shows reconstruction error x mod 32. Uniform input blocks have mean absolute error 15.5 and mean squared error 325.5 in integer block units. An exhaustive native register run returned zero mismatches across all 1,024 inputs. |
| Actual transmitted framing | `core/lib/src/quantum_compression.dart:30–40,77–91,94–109,129–144`. Padding rounds both input and output up, and the block count caps at 255 even though the encoder writes every code. Dart produced two wire bytes and two decoded bytes for one-byte input [255], reconstructing [248,0]. For 320 zero bytes Dart produced header 255, 161 wire bytes and 319 decoded bytes. Lean checks both length examples. |
| Optional Hadamard mixing | `core/lib/src/quantum_compression.dart:44–59` describes mixing low qubits, but its gate loop and measurement both use 0 through 4, the five most significant qubits. For basis inputs the ideal H-tensor model in Lean gives every measured code probability 1/32, independently of the input. Gate signs follow `core/lib/src/quantum_gates.dart:12–18`. For inputs 0, 31, 512 and 1023 the original simulator's 32 marginal probabilities differed from 1/32 by at most 2.43×10⁻¹⁷. This says nothing about arbitrary superposed inputs. |
| Position representation | `lets_clean_it/livnium/research/vision/img_fovea.py:47–61,176–183` quantizes radius and angle and adds a learned projection of a normalized view ray. With S=64, rings=32, angles=64 and focal=32, original Python produced 1,488 distinct ring-angle pairs and 4,096 distinct rays for 4,096 pixels. Pixels (0,0) and (1,0) both used pair (31,8). Lean proves the projective ray uniqueness argument under nonzero focal distance and gives the bin collision condition when the learned ray projection vanishes. Repeated bins alone cannot predict equality of the final trained addresses. |
| Color assignment and reconstruction | `lets_clean_it/livnium/research/vision/img_fovea.py:176–206` adds color to the position even under multiplicative ring/angle binding. Lean proves a pair swap disappears from a sum of additive composites with common normalization and equal gain. For multiplicative content the coordinate difference is k(p−q)(a−b) under the same common-scale condition. All 14 maintained Python regressions passed, including exact reconstruction of two controlled Walsh patterns under multiplicative content at `Livnium-Project/research/vision/test_fovea.py:12–37`. A direct CPU replay of the historical checkpoint for cached images 0, 1 and 2 predicted just one of 13 colors on each image. Accuracies were 36.3%, 17.8% and 51.0% against per-image majority baselines of 51.6%, 31.7% and 51.0%. The run used `Livnium-Project/research/vision/img_fovea.py:291–335` and its original cached model assets. These three cases do not estimate accuracy on unseen images. |

<a id="finding-19"></a>

## CUR-33 semantic retention and sensor X-ray

[Sensing.lean](Livnium/Sensing.lean)

All source paths are relative to `ALL LIVNIUM`. The new module `Livnium.Sensing` compiled under Lean 4.36.0 with warnings as errors. The Python replay used the installed local GloVe-50 cache.

**The mock benchmark scores the ten answers in advance.** `uantum/livnium_extension/benchmark/benchmark_retrieval_triage.py:48–78,163–189,197–243` assigns one of three fixed scores to each token. Every gold word is in its 0.95 table. The 50-token stream has exactly 20 high-scoring occurrences and exactly 20 slots. Lean and original Python both give 10/10 distinct facts for alpha and 4/10 for FIFO. The write-only “LRU” baseline also gives 4/10. With a budget of one on [“quantum”, “isotope”], setting “isotope” as the retrieval target gives zero hits for alpha and one for FIFO; both implementations reproduced the reversal.

**The cosine reference vanishes under exact centering.** `uantum/livnium_extension/semantic_bridge.py:131–148` subtracts the fitted vocabulary's mean, projects those centered vectors onto three linear PCA components, then averages those same projections. Lean proves each centered feature's weighted sum is zero and that summing across the features yields zero in every projected coordinate. With that reference, the cosine dot product is zero for every known word, giving α²=1/2 by the half-angle formula used at lines 210–213 and 277–293. An unknown word instead returns the fixed 0.722 fallback.

On the original 64-word seed fit, float32 arithmetic yielded a reference-vector norm of **3.58×10⁻⁷** before normalization. The threshold at `semantic_bridge.py:144–147` is 10⁻¹⁰, so the implementation normalized that residual to a unit direction. The native X-ray then gave mean cosine scores of 0.8354 for facts and 0.3629 for fillers; the document-expanded benchmark fit recovered 6/10 facts. Converting the same cached vectors to float64 before invoking the same feature-fitting code gave a reference-vector norm of **2.93×10⁻¹⁶**. All 42 known probe words then scored in **[0.7071067811865475, 0.7071067811865476]**. The IDF branch uses frequency in the provided seed vocabulary; the original X-ray gave means of 1.0000 and 0.9998, respectively.

**The sensor's verdict compares means.** `uantum/livnium_extension/sensor_xray.py:145–173` prints “SENSOR OK” when the fact mean exceeds the filler mean by more than 0.10. Lean checks that fact scores 0.95 and 0.25 versus filler scores 0.50 and 0.25 pass this rule even though a filler outranks a fact. The saved 150-document evaluation in `LIVNIUM_MEMORY/UANTUM_AUDIT.md:157–174` reports identical P@5/P@10 of 0.0093/0.0120 for Alpha-Only and LIVNIUM-B. Those are historical metrics, distinct from the freshly replayed pilot.

<a id="finding-20"></a>

## Native pile, Nova memory, and thread readouts

[Memory.lean](Livnium/Memory.lean) · [Thread.lean](Livnium/Thread.lean)

Paths below are relative to `ALL LIVNIUM/Livnium-Project`. Both Lean files compiled with Lean 4.36.0 and warnings as errors.

| Result | Source and verification |
|---|---|
| Hard observer navigation is reversible for every finite path, and every source cell can reach each of the 27 destinations. Shift and reorientation order matters. | `research/native-pile/livnium_native/geometry.py:28–69,102–127`. Lean constructs a route by moving each axis separately. The native Python validator passed all 216 cell/action inverses and 729 ordered start/end pairs. At the origin, Oy+ then Rx+ yields (0,0,1). Reversing those operations yields (0,1,0). |
| The two-level address recovers both indices. A valid two-leaf swap is its own inverse, preserves which payloads occur, and reads every other leaf at its old position. | `research/native-pile/livnium_native/pile.py:70–74,128–145`. The Python method rejects overlapping batched addresses. On a pile containing 0 through 728 the endpoint swap produced 728 and 0, retained its multiset hash, and restored the original inventory hash on the second swap. The Lean proof models a single swap of the payload lookup. Training, checkpoints, and batched updates have separate behavior. |
| Nova's canonical constructor places ‘n’ at the center and ‘0’ at (2,2,2). Its conservation predicate alone accepts an erased label. | `research/nova-memory/core/lattice.py:17,88–114` enumerates ‘a’ through ‘z’ followed by ‘0’, with x fastest. `research/nova-memory/core/conservation.py:24–30` reads only weights. In the native canonical state, replacing ‘b’ at (1,0,0) with ‘a’ from (0,0,0) leaves the sum at 486.00000000000006. The conservation predicate returned true, and the separate full verifier returned false. Lean proves the label collision and equality of the two weight sums. |
| In the same-axis experiment, any two event streams with equal signed sum have equal unwrapped phase at every sample in the exact rational-phase model. The net count loses prefix order. | `benchmarks/geometry/benchmark_thread_computation.py:48–62,69–88,114–120,154–167`. Lean checks all 256 length-eight streams: 70 have zero net count, 14 are balanced, 56 yield false positives. Native `order_test()` reproduced 14 true positives, 186 true negatives, 56 false positives and zero false negatives. For ‘()’ and ‘)(’, the decoded counts were 0 and 0 and the maximum curve difference was 3.14×10⁻¹⁶. |
| Applying the inverse transverse rotation restores a point for all rational coefficients satisfying c²+s²=1. | `research/math-audit/audit_thread_winding.py:36–56,66–67`. The unchanged axis lets the inverse reuse its angle. The Lean statement concerns the exact matrix algebra for rational coefficients. Physical ropes, numerical phase unwrapping, and the real trigonometric library are outside this proof. |
| A position-only uniform mean survives a permutation of the positions. A chosen label's response may change. | `recovered/simulation/cortex/lattice.py:47–52,92–101,108–120`. Lean proves equality of rational means after filtering the moved positions and gives exact squared cosine scores 1/4 and 1/2 for the same label at (1,0,1) and its X-quarter-rotated position (1,−1,0), followed in each case by a Z quarter turn. The finite Python composition table agreed with sequential permutations for all 576 entries. The Lean mean theorem supplies the permutation argument, not a floating-point accuracy or timing bound. |

<a id="finding-21"></a>

## Holocron, Ansible, and Precog

[Demos.lean](Livnium/Demos.lean)

All source paths are relative to `ALL LIVNIUM`. `Livnium.Demos` compiled with Lean 4.36.0 and warnings as errors. The checks used the local Dart package. Ansible's transition logic was exercised in memory without starting a server.

### Holocron (CUR-25)

`core/example/holocron.dart:21–39,54–81,84–97,109–150` truncates the input, assigns successive first-seen characters palette values 10,15,…, and retains a character-to-weight dictionary after normalization. It adds links at offsets one and two. The executable chooses **ceil(40% × length)** damaged locations. The comments mention 50%, while `core/example/SCIFI_README.md:11` says 70% and a complete graph. On the default 23-character message, the native demo created 43 links, erased 10 positions and reported partial recall. Its random erasure mask changes between runs.

Lean proves an exact ambiguity for the four-character messages **AABA** and **ABAA** with their middle two positions erased. Both assign A=10 and B=15, use the same five links, share the same original total, and have the same surviving data, retained palette, damage mask and normalization factors. Consequently one readout of that information cannot recover both originals. `core/lib/src/growth_mind.dart:40–46` and `bell_pair.dart:19–28` store link endpoints and strengths. Using the native implementation with the specified mask and common random seed 416, the retained dictionary values, all 125 damaged weights, and all 125 post-healing weights matched across the two messages. The readout returned **AAAA** for both.

### Ansible (CUR-26)

`core/example/ansible.dart:19–31,55–67,80–95,108–126` applies a stimulus locally and sends only coordinate values when a peer socket is available. Lean proves the conditional result that equal initial states with the same deterministic handler and ordered delivered events remain equal.

On a fresh 5³ Ansible lattice, **every displayed numerical weight remains fixed for every click sequence**. `core/lib/src/lattice.dart:43–65,89–108` creates weights proportional to 3 raised to the number of central coordinates, then swaps cells with their rotated partners. `core/lib/src/rotation.dart:26–32` maps (x,y,z) to (y,4−x,z) for a Z quarter turn. Lean proves the positive and negative moves preserve each weight and applies that argument to arbitrary sequences, including partner updates. The source marks active flags separately at `core/lib/src/growth_mind.dart:53–59`. A native replay of all 25 surface clicks activated 25 cells, changed 0 of 125 numerical weights, and kept total energy at 225.00000000000068. The browser code at `core/example/ansible.dart:216–240` also implements a temporary local click highlight.

### Precog (CUR-27)

`core/example/precog.dart:45–69,71–97` schedules a price multiplication by 0.4 at tick 50 in crypto-like mode. It prints its crash announcement at tick 50 in **both** modes. The encoder at `core/lib/src/concept_encoder.dart:21–41` emits Z rotations; under the canonical weights these leave the entire weight field fixed, even when optional partner rotations fire. Under zero energy change, Lean simplifies the alert to a trend magnitude greater than 2, a price strictly between 60 and 140, and a tick from 11 through 47. No lattice-energy input is then needed. Lean also checks that the random-walk branch announces a crash without invoking the crash injection.

Both original 80-tick modes were rerun. The crypto-like mode emitted 8 tension warnings, all with measured energy delta 0.0. The random-walk mode emitted no warnings; it printed the same crash announcement. Both reported final energy 225.00. These results test the scripted mechanism and supply no evidence of future-market prediction.

<a id="finding-22"></a>

## Governance and incentives (HIST-GOV-01 through HIST-GOV-10)

[Governance.lean](Livnium/Governance.lean)

All paths below are relative to `ALL LIVNIUM`. The Lean formalization uses exact rational values. The native comparison reran `LIVNIUM_MEMORY/GOVERNANCE_AUDIT_PROBE.py` against the archived originals in `test/_ORGANIZED/02_Experiments/Rule-Economy-Governance`.

| Record | Checked conclusion |
|---|---|
| HIST-GOV-01 and 02 | Native source inspection and rerun. In `test/livnium_cube_economy.py:54`, the election never reads its observations. Reversing their values left the winner and complete trajectory unchanged for the audit fixture. In `test/livnium_cube_economy_judges.py:70–82` every monitor uses the same median-anomaly vector plus noise. The loop does not read a judge's identity or use a separate local observation. |
| HIST-GOV-03 | Exact lower weighted median for the two-point oracle case in `test/livnium_anchor_showdown.py` and `LIVNIUM_MEMORY/GOVERNANCE_AUDIT_PROBE.py:80–108`. With honest weight h at zero, cartel weight c at five and oracle weight w at zero, the implementation returns zero exactly when w ≥ c−h. With h=12 and c=28, 16 suffices including the tie; native checks immediately below and above the boundary agree. |
| HIST-GOV-04 | Under independent per-round detection probability 0<q≤1, positive gain g, multiplier p and collectible stake S, the exact one-round expected net is g−q·min(pg,S). Lean proves net ≤ 0 exactly when p ≥ 1/q **and** S ≥ g/q. In the archived example q=0.1, g=20 and p=100, stake 80 gives a positive net of 12, and stake 200 breaks even even though the full fine is 2,000. For any finite horizon with positive caught-gain mass, the uncapped threshold is cumulative expected gain divided by expected accumulated gain on detection. At q=0.15 and 40 rounds Lean bounds it strictly between 1.009109 and 1.009110; the native audit returns 1.0091096050972133 and escape probability 0.001502301249891433. These are risk-neutral expected payoffs under the specified detection law. `test/livnium_lie_deterrence.py:36–56`, `LIVNIUM_MEMORY/GOVERNANCE_AUDIT_PROBE.py:130–157`. |
| HIST-GOV-05 | For captured coalitions, `test/livnium_shared_fate.py:61–65` inserts the formula g−κEr. Lean proves deterring in this formula requires and suffices that κ ≥ g/(Er) when loss E times retained share r is positive. At r=0 the payoff equals g at every coupling. Native saved-grid thresholds with full retention range from 0.2001476 to 0.2026696, so a grid increment of 0.01 first passes at 0.21. |
| HIST-GOV-06 | `test/livnium_purge_and_rest.py:39–53` sets the detection probability to zero for an unanchored liar majority, and directly draws reformations with probability 1−(1−v)ᴰ after D deletions. Lean confirms 0.51 and 0.657 for two and three deletions at v=0.3. These numbers are assigned by the simulation. |
| HIST-GOV-07 | `test/livnium_purge_and_rest.py:87–104` preselects the noisiest participants, holds this mask fixed across independent replicates, and records the literal error 9.99 whenever fewer than three voters remain. With 41 voters and a 95% silence cap Python rounds to 39 resting, leaving two. Lean checks both the 39-person failure case and the 38-person boundary, with a general participation criterion. The script has no round index, observation delay, cooldown or staggered scheduling. The native rerun at 95% returned mean 9.989999999999998 over ten replicates. |
| HIST-GOV-08 through 10 | The native probe returned rank 10 in all 500 sampled distributed placements and rank 6 for the concentrated block in `test/livnium_same_layer.py`. The scalar and vector prior ranks were 21 and 42 in the audit of `test/livnium_selector_clean.py:54–96` and `test/livnium_vector_decode.py:46`, respectively. A small Lean lemma states the logical limit: a projector fixing two distinct vectors preserves both distinct outputs; membership alone cannot identify the correct one. The particular rank calculations are native results. |
