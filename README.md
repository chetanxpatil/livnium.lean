# livnium.lean

A Lean 4 library from `ALL LIVNIUM/lean`. It includes proofs of reversible base-27 encoding, reconstruction of 27-way sum trees, and finite Ramsey coloring certificates.

**Livnium's original code and proof scripts are available for noncommercial research only.** Commercial use requires separate prior written permission. Bundled third-party benchmark data carries its own terms. [Research license](LICENSE) · [Third-party notices](THIRD_PARTY_NOTICES.md)

## Use the library

With Lean 4.36.0, add this dependency to your project's `lakefile.toml` and run `lake update`.

```toml
[[require]]
name = "livnium.lean"
git = "https://github.com/chetanxpatil/livnium.lean.git"
rev = "v0.1.1"
```

```lean
import Livnium

#check Livnium.SumTree.full_tree_roundtrip
```

For a smaller import, use the module directly, for example `import Livnium.SumTree`.

## Verification results

The March classifier reproduced 702/1,500, and Lean compared all 1,500 predictions with the 608/1,500 run. Lean 4.36.0 checked **625 public theorems across 65 proof modules**. [Classifier recovery and exact differences](CLASSIFIER-702.md) · [All 28 follow-up results](RESIDUAL.md) · [All 160 entries](REMAINING.md) · [Compression round trip](compression/README.md) · [Earlier historical claims](HISTORICAL.md)

## Which claims hold?

| Claim | What holds | Where the limit appears |
|---|---|---|
| A 24-vertex Livnium coloring witnesses the Ramsey lower bound | Both the saved COMPASS coloring and the independently generated cube-group coloring have **zero red four-cliques and zero blue five-cliques**. The latter is 10-regular. The pentagon and Paley(17) certificates also pass. | The older Paley(43) difference rule depends on endpoint order. With increasing endpoint order, **0, 1, 10, 11, 24** form a monochromatic five-clique. The valid 24-vertex witnesses establish a lower bound; the upper bound requires a separate proof. [Ramsey proofs](Livnium/Ramsey.lean) |
| Recursive aggregation preserves information | A root sum and 26 retained child details at each internal node recover every integer leaf, at any finite depth. The representation uses exactly as many scalar slots as leaves. | A sum alone loses positions. Moving a single 1 from the first to the second child keeps the sum unchanged. [Round-trip proof](Livnium/SumTree.lean) · [Slot count and collision](Livnium/Hierarchy.lean) |
| Cube rotations and face moves are reversible | The generators yield all 24 proper cube rotations. Reversing any finite face scramble restores every position. Every scramble preserves mass and the trace of the second-moment matrix for integer charges. | A right face turn on unit charges at (1,1,0) and (0,1,0) changes squared dipole magnitude **5 → 3** and the yy second moment **2 → 1**. For the spin lifts, 208 of 576 canonical products require a minus sign. [Cube moves](Livnium/CubeMoves.lean) · [Spin lifts](Livnium/Orientation.lean) |
| Energy is conserved across recursive children | A positive parent budget split into normalized positive shares sums back to that budget in exact arithmetic. | The recovered inheritance code gives each of 27 children **1/27** when the parent has **0**. The native sum was **1**. In Dart, the 10% minimum cell weights exceed the entire ledger at every allowed side **85 or larger**. [Conservation proofs](Livnium/Conservation.lean) |
| Collapse moves toward its target | For the raw chord update, one fixed unit target, a nonzero starting state and strength in [0,1], the squared distance to the target cannot increase. | This guarantee is specific to that update. The separate batch ledger can report monotonicity while one example's energy rises. In the archived Sacred model, the neutral force moves a state off the proposed equilibrium ring even with zero learned residual. [Chord proof](Livnium/Chord.lean) · [Ledger and Sacred witnesses](Livnium/Ledger.lean) |
| An analytical update preserves the trained model's predictions | On the saved April cross-encoder test run, shuffling final states preserved **all 9,824 labels**. The March analytically trained checkpoint's development count was **8,148/9,842**. | On the April bi-encoder the repository replacement fell from **7,489 to 6,757 correct** on 9,824 examples. This is a recount of saved predictions for specific checkpoints and controls. [Benchmark proofs and fixture](Livnium/BenchmarkEvidence.lean) |
| The recovered Rule 30 formula predicts the next state | It matches the original truth table in all eight cases and therefore reproduces every cyclic rollout. The eight neighborhood counts determine the next population of ones. | **001011** and **001101** have the same neighborhood counts and different successor counts. A predictor given only those counts cannot recover every next histogram. The infinite center-column questions remain open here. [Rule 30 proof](Livnium/Rule30.lean) |
| The 7×7×7 grid has a structured spectrum | Exact product arithmetic gives **70 levels among 343 modes**, including one of multiplicity 18. | The 18-fold level combines three different six-permutation families with equal sums. Axis permutations alone cannot account for the full multiplicity. [Spectrum proofs](Livnium/Spectrum.lean) |
| The simulations preserve quantum information | The ideal CNOT cascade reverses every basis input. The current Cortex implementation reproduced the selected GHZ benchmark at 1,000 sites with bond dimension two. | A recovered dense CNOT drops amplitudes below its cutoff. Two applications erased an amplitude near **2×10⁻¹⁴**. The older MPS helper reproduced Bell fidelity **0.25** in its test. [Quantum proofs](Livnium/Quantum.lean) |
| Names and compact representations preserve identity | The default 10-bit codec encodes exactly the high five bits. The streaming noun scorer preserves the top-k score multiset for fixed scores. | **32 input blocks** map to each code. The spelling model gives **cat** and **c-a-t** the same well. Holocron maps damaged **AABA** and **ABAA** to identical observations and returned **AAAA** for both. [Codec](Livnium/Representations.lean) · [Model inputs](Livnium/ModelInputs.lean) · [Holocron](Livnium/Demos.lean) |
| The quantum tests measure their stated quantities | The original TFIM ground-state and quench comparisons passed their thresholds (013–014). The ideal GHZ stabilizers and two equal squared Schmidt weights have exact proofs (015–016). | At eight sites, claim 017 reports maximum entropy **2.994241 bits**. A dense Schmidt calculation on the **same final state** gives **0.515146 bits**. Lean exhibits two tensor representations of the same state with different local spectra. [Quantum benchmark proofs](Livnium/QuantumBench.lean) · [Reproduction script](checks/check_entropy17.py) |
| The game scorer recognizes a valid solution | Both submitted Sudoku completions satisfy all 40 givens and every row, column and box. The sliding-puzzle and mate-ranking rules also have exact checks. | The completions start with **7** and **2**. The archived environment rejects **2** because it compares moves with its single stored answer. Two sliding-puzzle positions have identical distance features but require **5** and **7** optimal moves. [Games proofs](Livnium/Games.lean) |
| The archived tetrahedron rotations form a group | All 12 source matrices lie within 2.78×10⁻¹⁶ per coefficient of signed-coordinate matrices. | The exact table misses **50 of 144 products**. Rotation 3 sends vertex (1,1,1) to (−1,1,1), outside the tetrahedron. The floating implementation reproduced both the vertex and closure failures. [Geometry proofs](Livnium/ArchiveGeometry.lean) |

## Evidence and coverage

- [Detailed findings and source locations](EVIDENCE.md) includes the other checks, native reproductions, and assumptions. Topics include observer frames, native pile, winding, semantic sensing, image readouts, physical models, and the Ansible and Precog demos.
- [Atlas coverage](COVERAGE.md) indexes all **418 idea records** across nine areas. It gives individual findings or remaining questions for **40 curated research records, 17 numbered scientific claims and 142 historical records**. Product and family entries link to relevant checks where available. Open questions include generalization to new data, the large-system quantum scaling law and the infinite Rule 30 center column.
- [First-pass results](BASELINE.md) describes the original 37 theorems, including the Python weight total, the Dart raw-weight discrepancy, the base-27 codec, and the address-to-grid bijection.

## Reproduce

Run the following commands from the repository root with the pinned toolchain. All inputs for these proof checks are included. The historical reports also cite files by path in the separate `ALL LIVNIUM` archive. Some optional replay scripts read datasets or models from that archive.

```sh
lake build
lake env python3 checks/replay_kernel.py
lake env lean checks/Axioms.lean
```

All 65 proof modules plus the import file are part of the default build. Warnings are treated as errors. The kernel replay succeeded for all of them. The dependency audit of the 625 public theorems found only Lean's standard `propext`, `Quot.sound` and `Classical.choice` where axioms were used. The benchmark fixture includes the hashes of its original prediction archives. [Official Lean setup guide](https://lean-lang.org/getting-started/)
