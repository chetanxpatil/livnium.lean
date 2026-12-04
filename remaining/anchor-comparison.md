# Anchor count and classifier accuracy

The original training and prediction functions ran on 2,000 training pairs per class. Each pass was scored on the same 500 development pairs per class. The final frozen model from each run also predicted all 9,824 valid SNLI test pairs. Gold labels were withheld from input features. Each table value is a count of correct predictions.

| Change from baseline | Final anchors E/N/C | Dev pass 1 / 1,500 | Dev pass 2 / 1,500 | Dev pass 3 / 1,500 | Final test / 9,824 |
|---|---|---:|---:|---:|---:|
| Handcrafted baseline | 8 / 8 / 8 | 610 | 630 | 608 | 3,912 |
| Threshold 0.15 | 8 / 8 / 8 | 674 | 528 | 534 | 3,546 |
| Threshold 0.10 | 8 / 8 / 8 | 694 | 612 | 520 | 3,476 |
| Threshold 0.15 and cap 16 | 16 / 16 / 16 | 590 | 516 | 520 | 3,464 |
| Constant reward and ongoing decay | 8 / 8 / 8 | 610 | 588 | 614 | 4,040 |
| Pull-only scoring and training | 8 / 8 / 8 | 561 | 623 | 631 | 4,259 |
| Pull/push scoring and training | 8 / 8 / 8 | 561 | 623 | 631 | 4,259 |
| MiniLM features | 6 / 5 / 5 | 684 | 650 | 507 | 3,245 |
| MiniLM, threshold 0.15, cap 16, constant reward and ongoing decay | 16 / 16 / 16 | 645 | 747 | 718 | 4,587 |

At fixed threshold 0.15, raising the cap from 8 to 16 per label changed 578 test predictions. The larger bank corrected 159 previously wrong predictions and lost 241 previously correct predictions, a net loss of 82. The recorded final predictions and reference labels for all nine runs are embedded as two integer bit planes per column. Lean recounted each column. [Kernel proofs](../Livnium/ResidualAnchorScores.lean) · [Column comparison](../checks/check_anchor_columns.py)

Two exact examples show both directions. Row indices below start at zero in the shuffled test replay. The source line is one-based in snli_1.0_test.jsonl.

| Replay row / source line / SNLI pair ID | Premise | Hypothesis | Gold | 24 anchors | 48 anchors |
|---|---|---|---|---|---|
| 170 / 3,016 / 8151603778.jpg#4r1n | An older man wearing stars and stripes rides a bike. | The man wearing stars and stripes on a bike is in a parade. | neutral | neutral | entailment |
| 259 / 8,152 / 7513059830.jpg#3r1e | A short-haired man is jumping while on top of a huge boulder. | The man is on the rock. | entailment | contradiction | entailment |

The baseline uses the archive’s 20 handcrafted features, karmic scoring, spawn threshold 0.30 and a cap of eight per class. The reward sequence is 1, 0.35, 0.15. Mistakes receive decay 0.30 on the first pass only. The constant-reward arm uses reward 1 with decay 0.20, 0.10, 0.05. The MiniLM arm uses the archived light-feature path with a 64-dimensional projection and 259 final features. The combined setting tests these choices jointly. It does not isolate their individual contributions.

Each run started with empty stores. The source loaded and shuffled the balanced training subset with seed 42 and the development subset with seed 99. Each arm used fresh seed-42 objects for the field and training order. The original experiment file also contains an unrelated module-level training loop. The replay loaded its unchanged functions and provided isolated temporary state paths. The light runs used the existing local paraphrase-MiniLM-L3-v2 snapshot 4ca70771034acceecb2e72475f72050fcdde4ddc and the archived embedding-benchmark Python environment, with offline model loading.

The March program reproduced 702 correct on the third karmic development pass. The newer baseline scored 608. Lean checked all 1,500 paired predictions and all eight combinations of scoring, reinforcement and decay changes. These tests concern one training seed and one language-inference dataset. [Recovered source and exact comparison](../CLASSIFIER-702.md)

## Reproduce

From the project directory, replace the archive and local MiniLM paths below. The ordinary arms use the current Python with NumPy. The light arms use the archived Python with sentence-transformers 5.2.0. Each command saves its final prediction columns in the specified working directory.

```sh
archive="/path/to/ALL LIVNIUM"
snapshot="/path/to/paraphrase-MiniLM-L3-v2/snapshots/4ca70771034acceecb2e72475f72050fcdde4ddc"
rows="/tmp/livnium-anchor-audit"
python_light="$archive/Livnium-Project/.local/venvs/embedding-benchmark/bin/python"
export OMP_NUM_THREADS=1 OPENBLAS_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1 TOKENIZERS_PARALLELISM=false
for arm in baseline near nearest expanded annealing; do
  python3 checks/replay_anchor_limits.py "$archive" --arm "$arm" --train-per-label 2000 --eval-per-label 500 --export-dir "$rows"
done
for mode in naive_pull naive_both; do
  python3 checks/replay_anchor_limits.py "$archive" --arm baseline --mode "$mode" --train-per-label 2000 --eval-per-label 500 --export-dir "$rows"
done
for arm in baseline combined; do
  "$python_light" checks/replay_anchor_limits.py "$archive" --arm "$arm" --light-model "$snapshot" --train-per-label 2000 --eval-per-label 500 --export-dir "$rows"
done
python3 checks/check_anchor_columns.py "$rows"
lake build Livnium.ResidualAnchorScores
```
