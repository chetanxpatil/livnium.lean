# Livnium checked in Lean

Lean 4.36.0 checked 37 public theorems across six modules on 27 November 2026. The Dart ledger and the gradient-collapse energy claim both have counterexamples. The recursive address map, the base-27 numeric round trip, and the Python exposure formula have proofs for their full stated domains.

## Findings

| Part of Livnium | What the proof establishes | Check against the original code |
|---|---|---|
| Dart symbolic weights | For every positive odd side length `N`, the raw cell weights sum to `(N+2)³`, strictly greater than the stated ledger target `9N²`. Each axis has one center of weight 3 and `N−1` other positions of weight 1. The triple sum factors into three copies of `N+2`. | On a 3×3×3 cube, Dart returned a raw sum of 125 and an initialized effective sum of 81. Calling `reset()` produced an effective sum of 125. The constructor rescales the weights and reset copies the raw values back. [Raw ledger proof](Livnium/RawLedger.lean) |
| Python symbolic weights | For every odd `N ≥ 3`, summing nine times each cell’s number of boundary coordinates gives `54N²`. Each of the six faces contributes `9N²`. Edges and corners contribute once per incident face, exactly as the source counts them. | Python's cell enumeration and closed form both returned 486, 1,350, 2,646 and 4,374 at sides 3, 5, 7 and 9. The value 2,646 agrees with the correction already in the project. [Exposure proof](Livnium/Exposure.lean) |
| Cube rotations | Any finite sequence of the three coordinate quarter-turns preserves a cell's Dart base weight and its Python boundary weight. Both tests are invariant under coordinate permutations and sign changes. | The Lean module uses the centered-coordinate form of the Dart quarter-turn rules. [Rotation proofs](Livnium/Geometry.lean) |
| Recursive cube addresses | At every finite depth `d`, IDs from 0 through `27ᵈ−1` correspond one-to-one with grid points whose three coordinates range from 0 through `3ᵈ−1`. Both conversions stay in range and undo each other. | Compared Lean directly with both original NumPy conversion functions on every address and every coordinate at depths 1–4. All **551,880 comparisons in each direction** agreed. Exact natural-number arithmetic supports arbitrary finite depth. A signed 64-bit ID covers the full range through depth 13 and only part of the range at depth 14. [Address proofs](Livnium/InwardAddress.lean) |
| Base-27 text codec | Encoding and then decoding recovers every natural number. Addition returns the correct numeric value for every pair of valid spellings. The decoder accepts leading zeros, so `a` and `0a` both decode to 1. | The proof uses the source alphabet `0abcdefghijklmnopqrstuvwxyz` and checks the carries `z + a = a0` and `zz + a = a00`. [Codec proofs](Livnium/Base27.lean) |
| Vector collapse | For the chord update with unit target +1, every rational position on its positive axis from 10⁻¹² through 10 stays fixed. For the separate static gradient update, one default-size step can *increase* logged energy. | Set the anchor to `(1,0)`, the state to `(4/250,3/250)`, and the step size to 0.2. Lean verifies the squared cosine strictly falls with positive initial and final x-coordinates and an inactive norm cap. Energy is minus cosine for this single anchor. The PyTorch ledger went from approximately −0.800000 to −0.602664 and flagged the increase in both float32 and float64. The project’s earlier math audit documents another witness. [Dynamics proofs](Livnium/Dynamics.lean) |

## Reproduce the proof check

With the pinned Lean toolchain available, run these commands from the directory containing this file.

```sh
lake build
lake env leanchecker -v Livnium
```

The first command builds all six modules with warnings treated as errors. The second replays their compiled declarations through Lean’s kernel. Both passed. Inspecting the axioms of all 37 public theorems found only Lean's standard `propext`, `Quot.sound`, and `Classical.choice`, with several results depending on none of them. The project uses the bundled standard library. [Official Lean setup guide](https://lean-lang.org/getting-started/)

## Coverage

Source references in the proof files are relative to `ALL LIVNIUM`. This pass used the Dart core, the consolidated Python core and vector-collapse implementation, the premise-generator chord rule, and the November inward-space address experiment. The maintained Python core suite also ran successfully with **67 tests passed**.

The proofs concern mathematical translations of these source rules. The direct comparisons above check the translations against specific executable behavior. Learned-model accuracy, convergence of complete training runs, physical interpretations, and other parts of the collection remain open in this pass.
