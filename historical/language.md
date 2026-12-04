# Language and learned representations

[Historical results](../HISTORICAL.md)

<a id="hist-cem-04"></a>

## HIST-CEM-04 · Constraint/evaluation firewall

**Held-out result reproduced.** On the original 131-pair inventory, the SVD counter-fit Spearman correlation was 0.8459 on reused pairs and 0.0337 under five-fold pair holdout. The fitted relation uses the human score to designate high and low constraints. A score of 9 and one of 1 encode opposite relations.

Source details — test/cube_embed/counter_fit.py; LIVNIUM_MEMORY/CUBE_EMBED_AUDIT_PROBE.py:368–503. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-cem-04-cem-04-constraint-evaluation-firewall.md`)

Lean checks — [rating_changes_constraint](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-cem-05"></a>

## HIST-CEM-05 · Identity and random-layout baselines

**Source layout ranks last on this benchmark.** The original holonomy layout scored −0.1133. The worst of 20 random permutations scored −0.1024 and the best scored +0.0652. All 20 beat the source. This is the specified Spearman comparison over these layouts.

Source details — LIVNIUM_MEMORY/CUBE_EMBED_AUDIT_PROBE.py:478–503. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-cem-05-cem-05-identity-and-random-layout-baselines.md`)

Lean checks — [layout_rank_boundary](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-cem-06"></a>

## HIST-CEM-06 · Reproducible OOV identity

**Process-stable encoding falsified.** For “running”, CPython hash seeds 0 and 1 send its first trigram ^ru to table rows 53770 and 55477. Float64 bits of coordinate zero are 0xbfdcd0c024831d76 and 0x3f8d2fdd748bcd97. Full-vector cosine was −0.020775.

Source details — test/cube_embed/char_embed.py:77–100; LIVNIUM_MEMORY/CUBE_EMBED_AUDIT_PROBE.py:314–339. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-cem-06-cem-06-reproducible-oov-identity.md`)

Lean checks — [running_changes_with_seed](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-dl-01"></a>

## HIST-DL-01 · Energy-Guided Attractor Network for SNLI

**Checkpoint result reproduced.** At tracked commit 37faef08d3177a5ebbfadc73e11b5a2bbe9a68b8, noise-disabled triple_crown_slow scored 7,513/9,842 dev and 7,459/9,824 test. Sending the same initial state directly to its existing head gave 6,457 and 6,442. This intervention establishes dependence within the trained checkpoint. A separately trained architecture comparison remains open.

Source details — livnium-SAVES/system/snli/model/eval.py at 37faef08; LIVNIUM/MODEL/by-original-location/livnium-SAVES/runs/triple_crown_slow/best_model.pt. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-dl-01-dl-01-energy-guided-attractor-network-for-snli.md`)

Lean checks — [triple_crown_replay](../Livnium/HistoricalLanguageNextScores.lean)

<a id="hist-ecw-01"></a>

## HIST-ECW-01 · Random-seeded Level-0

**Context-force law holds.** The source coefficient is learning rate × context mass × (0.38−cosine). At cosine 0.38 the update is zero for every displacement. Zero context mass also gives zero update. General downstream quality of an ECW-trained table remains untested.

Source details — test/lab/infected/ecw-BT/src/physics.py:61–86; src/trainer.py:72–109. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-ecw-01-ecw-01-random-seeded-level-0.md`)

Lean checks — [context_pivot](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-ecw-02"></a>

## HIST-ECW-02 · SBERT-seeded pairwise distillation

**Positive-pair direction falsified.** For orthogonal unit inputs (1,0) and (0,1), let the learning rate times the positive force be k=1/10. The documented positive-pair branch gives (1.1,−0.1) and (−0.1,1.1), changing their dot product from zero to −11/50. Both norms are positive so row normalization preserves the negative sign. Before normalization, 95% seed fusion scales each student-minus-seed coordinate by 1/20. The witness concerns the update rule, not an estimate of semantic performance.

Source details — test/git-final/ecw-BT/scripts/distill_pairwise.py:104–118,355–365,478–490. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-ecw-02-ecw-02-sbert-seeded-pairwise-distillation.md`)

Lean checks — [positive_pushes_apart](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-na-01"></a>

## HIST-NA-01 · Process-hashed letter-bag chain

**Anagram collision holds.** Permuting the letters preserves every exact additive letter coordinate for arbitrary fixed embeddings. The source normalizes this sum. Native source with its saved lexicon and hash seed 0 scored 3,999/9,824 on the complete test set. This proof concerns the letter vector; a lexical word lookup can still distinguish spellings.

Source details — test/lab/infected/python/clean=noba=back/arch-archive/experiments/NLI-ALL/nli_simple/native_chain.py:109–147; nli_simple/brain_state.pkl. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-na-01-na-01-process-hashed-letter-bag-chain.md`)

Lean checks — [anagram_coordinates](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-na-02"></a>

## HIST-NA-02 · Supervised word-polarity memory

**Saved lexicon effect reproduced.** Restoring the saved lexicon gave 3,999/9,824 correct. Clearing it gave 3,368/9,824 and all 9,824 outputs were entailment. The restored predictor emitted 8,323 entailments, 1,501 contradictions and zero neutrals.

Source details — test/lab/infected/python/clean=noba=back/arch-archive/experiments/NLI-ALL/nli_simple/classifier.py; nli_simple/brain_state.pkl. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-na-02-na-02-supervised-word-polarity-memory.md`)

Lean checks — [simple_lexicon_ablation](../Livnium/HistoricalLanguageNextScores.lean)

<a id="hist-na-03"></a>

## HIST-NA-03 · Basin, collapse, clarity, and prototype heads

**Default path verified.** Restoring the lexical state and peak_clarity.pkl yielded 3,543/9,824 correct, 1,210 entailments, zero contradictions and 8,614 neutrals. Its default learned-head flag calls peak_clarity.classify. It never reads decision_head.pkl on this path. Accuracy under a separately wired orphan head was not evaluated.

Source details — test/lab/infected/python/clean=noba=back/arch-archive/experiments/NLI-ALL/nli_v3/classifier.py:125–149; nli_v3/peak_clarity.pkl. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-na-03-na-03-basin-collapse-clarity-and-prototype-heads.md`)

Lean checks — [peak_clarity_replay](../Livnium/HistoricalLanguageNextScores.lean)

<a id="hist-na-04"></a>

## HIST-NA-04 · Layered planet trace and supervised rule reader

**Saved tree and separate file reproduced.** The archived decision tree scored 46/100 on features_test.csv. The saved 48.37% number is the training score. The fitting source calls predict on the same X passed to fit, and the 100-row file has no independently established split provenance.

Source details — test/lab/infected/python/clean=noba=back/arch-archive/experiments/NLI-ALL/nli_v4/rule_discovery.py:69–101; nli_v4/discovered_rules_tree.pkl; relocated nli_v4/features_test.csv. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-na-04-na-04-layered-planet-trace-and-supervised-rule-reader.md`)

Lean checks — [tree_holdout](../Livnium/HistoricalLanguageNextScores.lean)

<a id="hist-na-05"></a>

## HIST-NA-05 · Semantic warp sequence alignment

**Zero DTW cost does not identify a sequence.** For unit A=(1,0), the original DTW alignment of [A] with [A,A] has path [(0,0),(0,1)] and cost zero. Both aligned cosine distances are zero although token sequence lengths differ. A difference in held-out classifier accuracy requires a model comparison.

Source details — test/lab/infected/python/clean=noba=back/arch-archive/experiments/NLI-ALL/nli_v5/core/semantic_warp.py:50–163. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-na-05-na-05-semantic-warp-sequence-alignment.md`)

Lean checks — [repeated_token_dtw](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-na-06"></a>

## HIST-NA-06 · Maximum-mismatch fracture

**Fracture-as-negation interpretation falsified.** The source flags [A,B] versus [A,A] for orthogonal unit vectors A,B, with strength 1.0, without any negation symbol. Under the source-default DTW and whitespace tokenizer, 937 of the first 1,000 valid test pairs fired; only 304 had gold contradiction. With warping disabled, 953 fired (318 contradictions). The archived 866 count was not reproduced with these explicit settings.

Source details — test/lab/infected/python/clean=noba=back/arch-archive/experiments/NLI-ALL/nli_v5/core/fracture_dynamics.py:64–152; nli_simple/native_chain.py. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-na-06-na-06-maximum-mismatch-fracture.md`)

Lean checks — [fracture_first_thousand](../Livnium/HistoricalLanguageNextScores.lean)

<a id="hist-na-07"></a>

## HIST-NA-07 · Signed opposition axis

**Version equality reproduced.** The v6 and v7 label vectors were identical at all 9,824 test rows. Both scored 3,521 correct, with 5,602 entailments, 4,222 contradictions and no neutrals. This checks the saved implementations, not the causal effect of separately retraining their divergence terms.

Source details — test/lab/infected/python/clean=noba=back/arch-archive/experiments/NLI-ALL/nli_v6/classifier.py; nli_v7/classifier.py; corresponding brain_state.pkl. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-na-07-na-07-signed-opposition-axis.md`)

Lean checks — [estimator_changes_by_version](../Livnium/HistoricalLanguageNextScores.lean)

<a id="hist-na-08"></a>

## HIST-NA-08 · Per-example geometry shaping

**Instance-local update cannot affect later predictions.** The v7 loop creates a classifier, predicts, then reinforces that instance. For every fixed encoder, initial state and local update, Lean shows that recreating an instance for each row yields the same sequence as predicting all rows from the initial state. The native v6/v7 test predictions also matched exactly.

Source details — test/lab/infected/python/clean=noba=back/arch-archive/experiments/NLI-ALL/nli_v7/train_v7.py:177–207. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-na-08-na-08-per-example-geometry-shaping.md`)

Lean checks — [discarded_updates](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-na-09"></a>

## HIST-NA-09 · Geometry teacher and artificial force labels

**Self-label and gold targets differ.** The stored per-class agreements are 3,154/3,336, 81/3,329 and 178/3,323. Lean recounts 3,413/9,988 (34.17%) overall, with 2.43% for contradiction. The separate 82.32% classifier statistic in this file concerns prediction of its generated geometry targets.

Source details — test/lab/infected/python/clean=noba=back/arch-archive/experiments/NLI-ALL/nli_v5/patterns/geometry_alignment.json. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-na-09-na-09-geometry-teacher-and-artificial-force-labels.md`)

Lean checks — [generated_labels_recount](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-nli-01"></a>

## HIST-NLI-01 · Same-representation classifier control

**Matched feature comparison reproduced.** On the same 1,500 balanced development rows, logistic regression gave 797 correct and the stored unplanted basins gave 634, 634 and 624 correct (pull, both and karmic). All used the source 20-feature input. These results compare the saved basins with the fitted linear baseline.

Source details — LIVNIUM_MEMORY/NLI_LANGUAGE_AUDIT_PROBE.py:395–446; test/experiment_snli.py; test/state/exp_snli/. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-nli-01-nli-01-same-representation-classifier-control.md`)

Lean checks — [matched_basin_baseline](../Livnium/HistoricalLanguageNextScores.lean)

<a id="hist-nli-02"></a>

## HIST-NLI-02 · Answer-injection kill test

**Planted answer recoverable for every class.** When a label is supplied, the source appends its one-hot code. Lean recovers all three labels from the suffix for an arbitrary base vector. Each of the three stored planted-answer basins scored 1,500/1,500 on the balanced development sample.

Source details — test/experiment_snli.py:314–341; LIVNIUM_MEMORY/NLI_LANGUAGE_AUDIT_PROBE.py:399–446. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-nli-02-nli-02-answer-injection-kill-test.md`)

Lean checks — [appended_answer](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-nli-03"></a>

## HIST-NLI-03 · Hash buckets versus geometry

**Exact occupancy collision.** The distinct words “young” and “to” hash to cube cell 12,317. Their original 19,683-dimensional sparse occupancy rows are identical. Lean checks the two MD5 prefix integers reduce to the same index. MD5 evaluation itself was performed natively.

Source details — test/livnium_word_decisive.py:52–69. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-nli-03-nli-03-hash-buckets-versus-geometry.md`)

Lean checks — [young_to_bucket_collision](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-nli-04"></a>

## HIST-NLI-04 · Predictive code length versus emitted compression

**Byte-for-byte reconstruction verified in the subsequent pass.** The original K=4 script gave 1.781674954338 ideal bits per byte on 389,335 bytes. Its reported 86,709 bytes came from rounding the ideal score. A new coding implementation produced an 86,728-byte stream. An independent Lean decoder restored the original 389,335 bytes with zero differences. [Complete sizes, checksums and tests](../compression/README.md)

Source details — test/rung2_honest_compression.py:42–97,174–182; LIVNIUM_MEMORY/NLI_LANGUAGE_AUDIT_PROBE.py:114–146. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-nli-04-nli-04-predictive-code-length-versus-emitted-compression.md`)

Lean checks — [first_byte_length_collision](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-nli-05"></a>

## HIST-NLI-05 · Surprise concentration is not semantic importance

**Surprise counts reproduced.** In the same 389,335-byte corpus, 172,564 bytes cost less than one ideal bit under K=3. They accounted for 6.7902009734% of the ideal length. The 44.32% fraction is a count on that stream; semantic dispensability remains untested.

Source details — test/rung2_honest_compression.py; LIVNIUM_MEMORY/NLI_LANGUAGE_AUDIT_PROBE.py:126–144. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-nli-05-nli-05-surprise-concentration-is-not-semantic-importance.md`)

Lean checks — [easy_byte_fraction](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-nli-06"></a>

## HIST-NLI-06 · Nested feature ablation and saturation

**Redundant aligned-energy features verified.** For a common list of valid aligned cosines c, Lean proves sum(1−c)=length−sum(c), giving the mean identity on a nonempty path. In the first 500 valid test rows the original mean- and maximum-energy residuals were at most 8.95×10⁻⁸ and 5.97×10⁻⁸. Fracture triggered on 489/500. This run checks the readout redundancy.

Source details — test/nli_v8_nova.py:334–373; test/lab/nova-snli/physics_embed/model_full_physics/physics_embeddings_final.pt. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-nli-06-nli-06-nested-feature-ablation-and-saturation.md`)

Lean checks — [aligned_complement_sum](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-nli-07"></a>

## HIST-NLI-07 · Checkpoint payload accounting

**Model-storage accounting reproduced.** On 300,059 held-out bytes the restored neural model gives 1.617459320095 predictive bpc. Its 88,655 float16 parameters cost 1,418,480 bits, bringing the ideal total to 6.344796277160 bpc. The 2,842,696-byte original NPZ costs 22,741,568 bits, bringing the total to 77.407780556918 bpc. These calculations use the ideal data cost.

Source details — test/rung3_ckpt.npz; test/rung3_learned_model.py; LIVNIUM_MEMORY/NLI_LANGUAGE_AUDIT_PROBE.py:279–321. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-nli-07-nli-07-checkpoint-payload-accounting.md`)

Lean checks — [actual_container_overhead](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-nli-08"></a>

## HIST-NLI-08 · Artifact/source chronology binding

**Historical ranking reverses under the replayed source.** The archived CSV puts data_driven at 4.1418 bpc versus Livnium at 3.9429. The current matched rerun puts the learned partition at 3.752239276909 versus Livnium at 3.942856289681, reversing which has lower cost. The old CSV does not identify its generating revision.

Source details — test/livnium_decisive_test.csv; test/livnium_decisive_test.py; LIVNIUM_MEMORY/NLI_LANGUAGE_AUDIT_PROBE.py:164–207. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-nli-08-nli-08-artifact-source-chronology-binding.md`)

Lean checks — [partition_ranking_reversal](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-nm-01"></a>

## HIST-NM-01 · Target-blind representation firewall

**Gold-dependent routing changes output.** On the same Nova-SNLI weights and 9,824 valid test pairs, 7,094 labels changed between the static route and the route given the gold class. Correct answers rose from 3,241 to 8,899. A globally shuffled routing vector scored 4,860 with generator seed 42.

Source details — test/lab/nova-snli/nova_v3/core/vector_collapse_engine.py:85–152; training/train_snli_vector.py:239–287. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-nm-01-nm-01-target-blind-representation-firewall.md`)

Lean checks — [nova_checkpoint_routes](../Livnium/HistoricalLanguageNextScores.lean)

<a id="hist-nm-02"></a>

## HIST-NM-02 · Hash-to-permutation is identity, not semantics

**Exact reversible-text claim falsified.** 27 lowercase a characters and 54 lowercase a characters both produce the 27-symbol output “uqik mcngzdostrhbxvlyfapwje”. Neither input is padded. Each letter contributes integer zero to XOR folding, giving the same slots, MD5 seed and shuffle. Native code reproduced identical output.

Source details — test/livnium-sacred/nova-memory-v2/ai/encoder.py:57–99. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-nm-02-nm-02-hash-to-permutation-is-identity-not-semantics.md`)

Lean checks — [long_a_collision](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-nm-06"></a>

## HIST-NM-06 · Angular potential as a controlled candidate

**Epsilon term changes exact tangency.** For unit state (1,0), its sole identical anchor, beta=eta=1, the exact unit-sphere tangent gradient vanishes. The source divides the state by 1+10⁻⁸, producing a positive parallel component (2.0000×10⁻⁸ in float64). Lean proves the component is positive in rational arithmetic. Relative classification quality and selected hyperparameters remain unverified.

Source details — test/_ORGANIZED/02_Experiments/Nova-and-Misc/test_gradient_large.py:62–80. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-nm-06-nm-06-angular-potential-as-a-controlled-candidate.md`)

Lean checks — [aligned_epsilon_bias](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-ns-01"></a>

## HIST-NS-01 · Physics-wrapped skip-gram embeddings

**Full saved embedding equality reproduced.** A fresh elementwise PyTorch comparison found zero differences across all 12,800,000 entries of the 50,000×256 epoch-one and final embedding tables. Lean checks the shape arithmetic. Separately trained skip-gram comparisons and semantic superiority remain open.

Source details — LIVNIUM/MODEL/by-original-location/test/lab/nova-snli/physics_embed/model_full_physics/{physics_embed_epoch1.pt,physics_embeddings_final.pt}. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-ns-01-ns-01-physics-wrapped-skip-gram-embeddings.md`)

Lean checks — [frozen_table_shape](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-ns-02"></a>

## HIST-NS-02 · Ground-truth-routed SNLI basins

**Complete routing replay reproduced.** Noise-disabled static routing on the saved SNLI checkpoint scored 3,241/9,824; passing the real class scored 8,899/9,824. Global shuffling with torch seed 42 gave 4,860/9,824. This seed-specific shuffled count can differ from the archived 48.85% figure.

Source details — LIVNIUM/MODEL/by-original-location/test/lab/nova-snli/nova_v3/model/snli_physics/best_model.pt; test/lab/nova-snli/nova_v3/training/train_snli_vector.py. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-ns-02-ns-02-ground-truth-routed-snli-basins.md`)

Lean checks — [nova_checkpoint_routes](../Livnium/HistoricalLanguageNextScores.lean)

<a id="hist-sl-01"></a>

## HIST-SL-01 · Static pretrained collapse plus supervised NLI head

**Static saved classifier rerun.** The frozen collapse1-static classifier scored 7,481/9,842 dev and 7,478/9,824 test. Bypassing collapse and sending h₀ to its existing head gave 4,453/9,824 test. Training-time causal attribution requires matched retraining.

Source details — LIVNIUM/MODEL/by-original-location/test/livnium-sacred/snli-models/collapse1-static/best_model.pt; test/livnium-sacred copy/system/snli/nova_v3/test_snli_vector.py. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-sl-01-sl-01-static-pretrained-collapse-plus-supervised-nli-head.md`)

Lean checks — [static_checkpoint](../Livnium/HistoricalLanguageNextScores.lean)

<a id="hist-sl-02"></a>

## HIST-SL-02 · Dynamic label-specific BasinField

**Surviving checkpoint rerun.** The surviving collapse4-dynamic-038 model scored 7,399/9,824 with static routing, 7,399 with gold routing and 7,398 with seed-42 shuffled routing. Two row predictions change between static and gold despite the equal score. These weights cannot substantiate the separately cited 96.07%.

Source details — LIVNIUM/MODEL/by-original-location/test/livnium-sacred/snli-models/collapse4-dynamic-038/best_model.pt; test/livnium-sacred copy/system/snli/nova_v3/test_snli_vector.py. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-sl-02-sl-02-dynamic-label-specific-basinfield.md`)

Lean checks — [dynamic_checkpoint](../Livnium/HistoricalLanguageNextScores.lean)

<a id="hist-sl-03"></a>

## HIST-SL-03 · Corrected discrete-time attractor equation

**Single-step non-contraction witnessed.** For the saved collapse1-static update in one-step mode, compare 256-dimensional e₁ and e₁+0.0001 e₀ (indices from zero). The float32 input separation measured 0.00009999999747; output separation measured 0.00072649593. The ratio exceeds seven. Lean checks the strict numerical gap at conservative reported bounds. This witness covers one update, not six-step behavior or the archived sample’s mean Jacobian norm.

Source details — test/livnium-sacred copy/system/snli/nova_v3/core/vector_collapse_engine.py:196–263; collapse1-static/best_model.pt. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-sl-03-sl-03-corrected-discrete-time-attractor-equation.md`)

Lean checks — [one_step_gap](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-sl-04"></a>

## HIST-SL-04 · Repaired label-blind retraining branch

**Repaired checkpoint rerun.** With the fixed nli_epoch23.pt checkpoint and original label order remapped to the shared test convention, direct static inference scored 6,866/9,842 development and 6,766/9,824 test. These counts reproduce this frozen model; they do not identify the selection split or isolate the repair’s training effect.

Source details — test/collapse_retrain/eval_nli.py:69–117; LIVNIUM/MODEL/by-original-location/test/collapse_retrain/model_nli_v1/nli_epoch23.pt. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-sl-04-sl-04-repaired-label-blind-retraining-branch.md`)

Lean checks — [repaired_checkpoint](../Livnium/HistoricalLanguageNextScores.lean)

<a id="hist-sl-06"></a>

## HIST-SL-06 · Repeated learned residual with torque overlay

**Fixed-force inference ablations reproduced.** On 9,824 test examples, zeroing all four stored static force coefficients (entailment, contradiction, neutral and torque) changed correct counts from 7,466 to 7,466 for v1, 7,449 to 7,448 for replace-256, and 7,507 to 7,510 for 256-memory. The learned residual remained active. Separate training interventions remain open.

Source details — test/livnium-sacred-v2/system/snli/nova_eye/core/vector_collapse_engine.py:248–307; model/torque-256-memory; model/torque-replace-256; snli-models/torque-v1. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-sl-06-sl-06-repeated-learned-residual-with-torque-overlay.md`)

Lean checks — [torque_ablation](../Livnium/HistoricalLanguageNextScores.lean)

<a id="hist-sl-08"></a>

## HIST-SL-08 · Nova Eye raw-character and watcher branch

**Clipped-character representation loses identity.** The tested ordinal channel maps distinct single characters é (U+00E9) and ê (U+00EA) to the same maximum. Every ordinal ≥128 does so. This proves a collision for the input rule; an end-to-end watcher retention or accuracy claim remains open.

Source details — test/livnium-sacred-v2/system/snli/nova_eye/test_signal.py:42–48. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-sl-08-sl-08-nova-eye-raw-character-and-watcher-branch.md`)

Lean checks — [ordinal_collision](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-sm-01"></a>

## HIST-SM-01 · Online tabula-rasa distributional learner

**More than 99% of variance lies in one direction in each saved bank.** For all 16,589×64 original float32 entries in each bank, fixed integer directions capture 99.6640066% of centered variance in the backup and 99.6405140% in the current bank. Lean verified these shares to one part per million from the integer sufficient statistics. Thus the optimal first component captures at least those shares. The separate float64 PCA gave 99.664008% and 99.640516%. Semantic retrieval quality requires a task evaluation.

Source details — LIVNIUM/MODEL/by-original-location/test/lab/infected/workspace/clean-nova-livnium/archives-public/semantics/backups/pure_100k/emergent.pt; LIVNIUM/MODEL/by-original-location/test/lab/infected/workspace/clean-nova-livnium/archives-public/semantics/01_organism/models/emergent.pt. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-sm-01-sm-01-online-tabula-rasa-distributional-learner.md`)

Lean checks — [centered_identity](../Livnium/HistoricalBankVariance.lean) · [backup_concentration](../Livnium/HistoricalBankVariance.lean) · [current_concentration](../Livnium/HistoricalBankVariance.lean)

<a id="hist-sm-02"></a>

## HIST-SM-02 · Sharded per-word metabolic state

**Graduation count reproduced.** Across 256 archived shards and 16,381 records, maximum mass was 1.2999999999999998. Exactly zero records satisfy mass >2 and radius <0.2, even before imposing an external quality metric. Lean proves mass ≤1.3 alone rules out graduation.

Source details — test/lab/infected/python/clean-nova-livnium/archives-public/semantics/packages/livnium_reasoner/cli/verify_graduates.py:29–42; archived 01_organism/models/manifolds/shard_*.pt. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-sm-02-sm-02-sharded-per-word-metabolic-state.md`)

Lean checks — [nongraduate_of_mass_bound](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-sm-03"></a>

## HIST-SM-03 · Effective-rank collapse guard

**Numerical spectra reproduced.** Centered-covariance effective ranks exp(entropy of normalized eigenvalues) were 1.036983 for backup embeddings, 1.039332 for current embeddings and 1.005968 for manifold centroids. Each stored vector has 64 coordinates. As an exact illustration, every 2×2 Gram minor of a rank-one family vanishes, irrespective of the stored width.

Source details — LIVNIUM/MODEL/by-original-location/test/lab/infected/workspace/clean-nova-livnium/archives-public/semantics/01_organism/models/emergent.pt; backups/pure_100k/emergent.pt; archived manifold shards. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-sm-03-sm-03-effective-rank-collapse-guard.md`)

Lean checks — [rank_one_gram_minors](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-sm-04"></a>

## HIST-SM-04 · Artifact compatibility ledger

**Shape incompatibility reproduced.** The saved projection weight shape is (3,6) with a three-element bias, and the saved sentence-pair cache rows are length 256. A direct 6-input linear head cannot consume a length-256 row or an 18-input row without a specified feature map. Lean checks these dimensions differ. The producing evaluator remains unidentified.

Source details — LIVNIUM/MODEL/by-original-location/test/lab/infected/workspace/clean-nova-livnium/archives-public/semantics/02_reasoner/models/{snli_classifier.pt,cache_10000_1000.pt}. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-sm-04-sm-04-artifact-compatibility-ledger.md`)

Lean checks — [incompatible_head_widths](../Livnium/HistoricalLanguageNext.lean)

<a id="hist-sm-05"></a>

## HIST-SM-05 · Hypothesis-only semantic control

**Cached-feature control reproduced.** Using the stored 10,000 fitting and 1,000 held-out cache entries, train-standardized logistic regression got 495/1,000 with all 256 features, 335 premise-only, 488 hypothesis-only, 407 absolute-difference-only and 446 product-only. These are the saved cache partitions. Their equivalence to the official independent SNLI test split has not been established.

Source details — LIVNIUM/MODEL/by-original-location/test/lab/infected/workspace/clean-nova-livnium/archives-public/semantics/02_reasoner/models/cache_10000_1000.pt; LIVNIUM_MEMORY/SEMANTICS_MINDMAP_AUDIT.md:253–274. Original atlas record (`LIVNIUM_IDEA_ATLAS/02_BUILD_REASONING_AND_LANGUAGE/IDEAS/hist-sm-05-sm-05-hypothesis-only-semantic-control.md`)

Lean checks — [feature_block_replay](../Livnium/HistoricalLanguageNextScores.lean)

## Reproduction details

The class certificates use one byte per original prediction to form a SHA-256 provenance tag, then pack the two label bits into separately checked planes. Each of the 47 columns carries its row count and SHA-256 in the proof module. Comparisons count differences over the original row order. The 9,824 test examples and 9,842 development examples retain their valid SNLI rows in file order. The historical program inputs were taken from the relocated model and data banks in ALL LIVNIUM. The source class for the triple-crown replay came from the local Git commit named in the table.

Python used NumPy, SciPy, scikit-learn and CPU PyTorch. The collapse replays disabled encoder noise. The false-positive rate for the fracture recognizer is sensitive to tokenization, hashing, warping and representation. The two settings counted here are identified explicitly. The clean test files were read locally and the source artifacts were left intact.
