# Geometry and dynamics

[Historical results](../HISTORICAL.md)

<a id="hist-ad-01"></a>

## HIST-AD-01 · Slow structure

**Holds in two replays; center decoupling proved.** The 3³ XY graph has 48 included edges, none at the center. An arbitrary center phase cannot change any edge energy. With all outer phases zero, flipping the center changes all-cell coherence from 1 to 25/27, while the measured coupled-only coherence stays 1. On the original temperature schedule, coherence rose from 0.395051 to 0.994982 (seed 7) and 0.422258 to 0.995914 (seed 13).

Source details — test/livnium_slow_structure.py:58–91,126–155,184–196. Original atlas record (`LIVNIUM_IDEA_ATLAS/01_DEFINE_LIVNIUM_FOUNDATIONS/IDEAS/hist-ad-01-ad-01-slow-structure.md`)

Lean checks — [core_absent](../Livnium/ArchiveFoundationsNext.lean) · [isolated_phase_irrelevant](../Livnium/ArchiveFoundationsNext.lean) · [core_coherence_counts](../Livnium/ArchiveFoundationsNext.lean)

<a id="hist-ad-02"></a>

## HIST-AD-02 · “Shell funnel” on synthetic fields

**Width-dependent; exact pooling collision.** Single spikes at flattened cells 0 and 1 have identical 27 block means. In fresh fields the cube beats matched random partitions at width 1 and loses at width 4 on both seeds. At seed 22 the respective cube/random scores were 0.746545/0.581136 and 0.860139/0.906231.

Source details — test/livnium_shell_funnel.py:42–79,88–136. Original atlas record (`LIVNIUM_IDEA_ATLAS/01_DEFINE_LIVNIUM_FOUNDATIONS/IDEAS/hist-ad-02-ad-02-shell-funnel-on-synthetic-fields.md`)

Lean checks — [block_collision](../Livnium/ArchiveFoundationsNext.lean)

<a id="hist-ad-03"></a>

## HIST-AD-03 · Cascade on real digit images

**Replicated; coordinate budget qualified.** On the original digits split at K=10, rectangular/radial/PCA explained 0.595567/0.352771/0.746828 of variance. The grid prefix contains nine independent block means at most. Its tenth coordinate is their weighted mean. The radial prefix already includes five raw pixel values.

Source details — test/livnium_cascade_real.py:39–71,81–114. Original atlas record (`LIVNIUM_IDEA_ATLAS/01_DEFINE_LIVNIUM_FOUNDATIONS/IDEAS/hist-ad-03-ad-03-cascade-on-real-digit-images.md`)

Lean checks — [global_from_grid_sums](../Livnium/ArchiveFoundationsNext.lean) · [ten_coordinate_budget](../Livnium/ArchiveFoundationsNext.lean)

<a id="hist-ad-04"></a>

## HIST-AD-04 · Directional funnel for text

**Source dependency proved; target-disjoint control measured.** A fixed target vector (3,3,3) maps to region 13 among seven equally spaced triples running from 0 to 6 and to region 0 among triples running from 3 to 9. Native place_meaning reproduced both. The separate test in the notes learns bins on training words and scores only the other 27 embedding coordinates.

Source details — test/livnium_funnel_text.py:60–119,129–152. Original atlas record (`LIVNIUM_IDEA_ATLAS/01_DEFINE_LIVNIUM_FOUNDATIONS/IDEAS/hist-ad-04-ad-04-directional-funnel-for-text.md`)

Lean checks — [same_target_distinct_cohort](../Livnium/ArchiveFoundationsNext.lean)

<a id="hist-ad-05"></a>

## HIST-AD-05 · Attractor depth

**Projection identity proved; depth advantage conditional.** Block restriction after broadcast fixes every nonempty coarse block. A +1/−1 pair at cells 0/1 vanishes under restriction. With identical right-hand sides on the structured graph, two-grid reached 10⁻⁶ in 168/160 work units versus 288/288 for three-grid, at seeds 42/43.

Source details — test/livnium_attractor_depth.py:46–79,91–142. Original atlas record (`LIVNIUM_IDEA_ATLAS/01_DEFINE_LIVNIUM_FOUNDATIONS/IDEAS/hist-ad-05-ad-05-attractor-depth.md`)

Lean checks — [restriction_broadcast](../Livnium/ArchiveFoundationsNext.lean) · [block_collision](../Livnium/ArchiveFoundationsNext.lean)

<a id="hist-cg-03"></a>

## HIST-CG-03 · Learned local-filter boundary

**Exact collision; universal layout superiority fails.** For weights a,b on two pixels in one block, adding (b,−a) leaves the code unchanged before or after a nonlinearity. At filter weights (2,3), inputs (1,1) and (4,−1) both give 5. In fresh digits training seed 0 the directional filter scored 0.635693 and one matched random layout 0.637119.

Source details — test/livnium_learned_cube_ae.py:38–49,72–107; LIVNIUM_MEMORY/CUBE_GEOMETRY_AUDIT_PROBE.py:96–176. Original atlas record (`LIVNIUM_IDEA_ATLAS/01_DEFINE_LIVNIUM_FOUNDATIONS/IDEAS/hist-cg-03-cg-03-learned-local-filter-boundary.md`)

Lean checks — [local_filter_kernel](../Livnium/ArchiveFoundationsNext.lean) · [local_filter_example](../Livnium/ArchiveFoundationsNext.lean)

<a id="hist-cg-04"></a>

## HIST-CG-04 · Whole-map equivariance contract

**Full-map equivariance refuted.** Set all decoder weights to zero and the output bias to a unit at pixel 0. Any input and its quarter-turn both decode to pixel 0; rotating the first output instead moves it to 42. The actual source pixel permutation returns 0→42→48→6→0.

Source details — test/livnium_rotation_equivariant.py:33–40,62–76,85–121. Original atlas record (`LIVNIUM_IDEA_ATLAS/01_DEFINE_LIVNIUM_FOUNDATIONS/IDEAS/hist-cg-04-cg-04-whole-map-equivariance-contract.md`)

Lean checks — [decoder_bias_fails_equivariance](../Livnium/ArchiveFoundationsNext.lean) · [constant_decoder_commutes_iff](../Livnium/ArchiveFoundationsNext.lean)

<a id="hist-cg-05"></a>

## HIST-CG-05 · Robust graph denoising, not truth

**Exact-recovery claim refuted; smoothing conditional.** Any exact fit to the reports in one IRLS solve requires Lx=0. For a ±1 checkerboard at a degree-three corner with value +1, its three neighbors sum to −3. The added graph term is 30 for every diagonal weight. The original 343-cell decoder had clean-checkerboard relative error 0.637322 and clean-smooth error 0.016258.

Source details — test/livnium_geometry_direct.py:33–66. Original atlas record (`LIVNIUM_IDEA_ATLAS/01_DEFINE_LIVNIUM_FOUNDATIONS/IDEAS/hist-cg-05-cg-05-robust-graph-denoising-not-truth.md`)

Lean checks — [exact_fit_needs_harmonic](../Livnium/ArchiveFoundationsNext.lean) · [corner_checker_cannot_fit](../Livnium/ArchiveFoundationsNext.lean)

<a id="hist-cg-06"></a>

## HIST-CG-06 · Algebraic feature-independence preflight

**Holds algebraically.** The square of the displacement norm and both local cosine numerators are exactly determined by the two origin norms and the original dot product. The cosine guard returns zero at zero norm. Across 1,000 native random pairs the largest reconstruction error was 3.75×10⁻¹⁵.

Source details — test/livnium_om_lo_3d.py:73–90; LIVNIUM_MEMORY/CUBE_GEOMETRY_AUDIT_PROBE.py:242–279. Original atlas record (`LIVNIUM_IDEA_ATLAS/01_DEFINE_LIVNIUM_FOUNDATIONS/IDEAS/hist-cg-06-cg-06-algebraic-feature-independence-preflight.md`)

Lean checks — [observer_gram](../Livnium/ArchiveFoundationsNext.lean) · [guarded_sign](../Livnium/ArchiveFoundationsNext.lean) · [zero_observer](../Livnium/ArchiveFoundationsNext.lean)

<a id="hist-ot-02"></a>

## HIST-OT-02 · Energy/force single source of truth

**Counterexample proved and reproduced.** Below unit-sphere contact the density kernel is constant 1 while its source derivative is −3/4. For an interior separation r=3/2, the total source force is 217 against 250 from the logged energy. Any symmetric secant staying in the overlap region differs from the source force by exactly 33.

Source details — test/lab/infected/python/clean=noba=back/arch-archive/core-o/classical/forces.py:24–81,103–174. Original atlas record (`LIVNIUM_IDEA_ATLAS/01_DEFINE_LIVNIUM_FOUNDATIONS/IDEAS/hist-ot-02-ot-02-energy-force-single-source-of-truth.md`)

Lean checks — [overlap_secant](../Livnium/ArchiveFoundationsNext.lean) · [overlap_force_discrepancy](../Livnium/ArchiveFoundationsNext.lean) · [overlap_force_at_three_halves](../Livnium/ArchiveFoundationsNext.lean)

<a id="hist-ot-04"></a>

## HIST-OT-04 · Immutable law versus mutable task state

**Counterexample proved and reproduced.** At zero curvature the default correct updates on vertices 1 and 2 add 1/10 to each of their structural weights. The source tetrahedron therefore moves from total 108 to 541/5 = 108.2. Its native verify_ledger() returns false.

Source details — test/lab/infected/python/clean=noba=back/arch-archive/core-t/search/native_dynamic_basin_search.py:276–324; test/lab/infected/python/clean=noba=back/arch-archive/core-t/classical/livnium_t_system.py:452–459,511–534. Original atlas record (`LIVNIUM_IDEA_ATLAS/01_DEFINE_LIVNIUM_FOUNDATIONS/IDEAS/hist-ot-04-ot-04-immutable-law-versus-mutable-task-state.md`)

Lean checks — [reinforcement_breaks_ledger](../Livnium/ArchiveFoundationsNext.lean)

<a id="hist-rl-02"></a>

## HIST-RL-02 · Dual-cube state machine, not semantic physics

**Copy semantics confirmed; balance does not imply cancellation.** A positive +1 at score 1 remains positive and gains a negative-cube copy of amplitude +1 and phase π. The native counts are one positive and one negative. For amplitudes +1 and −1 the magnitude-based balanced flag is true but the signed amplitude readout is 2.

Source details — test/lab/flutter/realcore/learn/quantum/hierarchical/geometry/dual_cube_system.py:18–40,141–177. Original atlas record (`LIVNIUM_IDEA_ATLAS/01_DEFINE_LIVNIUM_FOUNDATIONS/IDEAS/hist-rl-02-rl-02-dual-cube-state-machine-not-semantic-physics.md`)

Lean checks — [twin_copy_readout](../Livnium/ArchiveFoundationsNext.lean) · [magnitude_balance_without_cancellation](../Livnium/ArchiveFoundationsNext.lean)

<a id="hist-sym-03"></a>

## HIST-SYM-03 · Connected and anisotropic controls

**Seeded graph connectivity checked exactly.** The 882-edge seed-zero control has four isolated vertices 33, 34, 80, 152. Every other vertex can reach and return from 0 along certified source edges, giving component sizes 339,1,1,1,1. Functions constant on each component are in the Laplacian kernel and their five values can be recovered independently. Native diagonalization reports 339 distinct levels at the source tolerance.

Source details — test/livnium_symmetry_spectrum.py:31–62,70–77. Original atlas record (`LIVNIUM_IDEA_ATLAS/01_DEFINE_LIVNIUM_FOUNDATIONS/IDEAS/hist-sym-03-sym-03-connected-and-anisotropic-controls.md`)

Lean checks — [major_component](../Livnium/ArchiveFoundationsNextGraph.lean) · [major_component_returns](../Livnium/ArchiveFoundationsNextGraph.lean) · [isolated_component_singleton](../Livnium/ArchiveFoundationsNextGraph.lean) · [sizes_from_certificate](../Livnium/ArchiveFoundationsNextGraph.lean) · [component_values_in_kernel](../Livnium/ArchiveFoundationsNextGraph.lean) · [component_values_recover](../Livnium/ArchiveFoundationsNextGraph.lean)

<a id="hist-sym-04"></a>

## HIST-SYM-04 · Structure-before-utility boundary

**Spectral invariance holds; fixed readout can differ.** Swapping vertex 0 with center 171 preserves each transported grid eigenmode and its speed. Applied to a unit at the fixed input vertex 0, the original and relabeled Laplacians return 3 and 6 there. Native eigenvalue lists differ by at most 3.20×10⁻¹⁴. This separates the spectra from a specified fixed-coordinate readout.

Source details — test/livnium_symmetry_spectrum.py:29–44; LIVNIUM_IDEA_ATLAS/01_DEFINE_LIVNIUM_FOUNDATIONS/IDEAS/hist-sym-04-sym-04-structure-before-utility-boundary.md. Original atlas record (`LIVNIUM_IDEA_ATLAS/01_DEFINE_LIVNIUM_FOUNDATIONS/IDEAS/hist-sym-04-sym-04-structure-before-utility-boundary.md`)

Lean checks — [relabel_involution](../Livnium/ArchiveFoundationsNext.lean) · [relabel_transports_eigenmode](../Livnium/ArchiveFoundationsNext.lean) · [corner_label_separates](../Livnium/ArchiveFoundationsNext.lean)

## Reproduction details

* **Slow structure.** Both chains used the 40 linearly spaced temperatures from 3.0 down to 0.05, 400 burn-in and 400 measurement sweeps per temperature, carrying the state from one temperature to the next. This is the source schedule. Each flipped-center native energy was −92.72887932375056. The plotted coherence excludes the center.
* **Shell fields.** The source Gaussian blur generated 750 training and 250 held-out fields per width and seed. Each five-partition matched random control used the same region sizes. For seeds 22/23 the directional, random-mean and PCA scores were 0.7465/0.5811/0.7964 and 0.7484/0.5835/0.8036 at width 1, and 0.8601/0.9062/0.9611 and 0.8414/0.8918/0.9564 at width 4. Flattened cells 0 and 1 lie at (−3,−3,−3) and (−3,−3,−2).
* **Digits.** The original 1,797 bundled digit images were cropped to 7×7. Each shuffled split has 1,300 training images and 497 evaluation images, each set centered on its own pixelwise mean as in the source. Split seed 13 yielded 0.594147/0.344965/0.744100 for grid/radial/PCA. The masked-filter experiment used split seed 0, two training seeds, 4,000 training epochs, and two matched random layouts per seed. Each seed beat one random layout and lost to the other. PCA-9 scored 0.718083.
* **Word funnel.** The original 40,000 retained sentences, 2,000-word vocabulary and 30 SVD dimensions used the recovered SNLI training file under LIVNIUM/DATABANK/by-original-location/test/data/. The original all-dimension mean score over five held-out-word splits was 0.078765 for meaning-based placement and -0.020791 for spelling hashes. In a separate control, only coordinates 0–2 determined placement, quantile boundaries or 27 k-means centers were fitted on the training words, and only coordinates 3–29 were scored. Mean held-out variance explained was 0.008236 for the directional bins and 0.077929 for k-means. Embeddings still come from the same corpus. This comparison addresses direct reuse of coordinates, not independent corpus generalization.
* **Multigrid.** The native source generated its usual seed-zero random graph, then each of its five solvers saw the same right-hand side within seed, using fresh normal draws at seeds 42 and 43. Work counts use the archive’s own accounting. Its flat 40-iteration run finished at relative errors 0.01955 and 0.00107 on the two structured problems, above 10⁻⁶ in both. For the random graph, three-grid reached the source threshold in 192 and 180 work units, respectively. Timings and behavior on other right-hand sides remain empirical.
* **Learned geometry.** For the archive’s seeded independent biases and dense decoder, the weight-only encoder equivariance residual was 8.08×10⁻¹⁶, the biased-encoder error was 4.2760, and the full-map relative error was 1.7675. Centering a checkerboard at amplitude ±1/√343 gives the native denoiser magnitude tested above. Exact recovery is impossible for any nonzero scaling of that checkerboard.
* **Force and ledger.** The two unit spheres had centers (r,0,0) and (0,0,0), default repulsion 500, default density coefficient 2 and target 12. With central-difference step 10⁻⁵, the original source-force/energy-slope pairs were 467/500 at r=1, 217/250 at r=1.5, and −28/5 at r=1.99. At r=2.01, outside overlap, both were −32.857538 within 2×10⁻⁹. Native Livnium-T reinforcement used the original apply_dynamic_basin and verify_ledger methods. The dual-cube balance test uses the unmodified source threshold of 0.01.
* **Spectral controls.** The Lean certificate stores the source’s 343 adjacency row masks and explicit outbound and return paths. The reported eigenvalue grouping is the original numerical tolerance of 10⁻⁶. For the relabeling test, the native comparison uses the unmodified grid Laplacian L and the simultaneous row/column permutation exchanging 0 and 171. The fixed-input observable reads (L e₀)₀. It is a control for label alignment, not a reported downstream benchmark.
