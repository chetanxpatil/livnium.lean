# Reproducing the March classifier’s 702/1,500

The March 10, 2026 program reproduced **617 → 701 → 702 correct** on its three development passes. The newer program, on the same 6,000 training pairs and the same ordered 1,500 development pairs, reproduced **610 → 630 → 608**. Every one of its 1,500 final predictions matched the saved fixture from the prior audit. Both runs used the same 20 text features with the gold label withheld, the same seeds, and eight anchors per class. [Browse the 781 changed predictions](remaining/classifier-differences.html) · [Lean proofs](Livnium/ClassifierHistory.lean) · [Download all 1,500 pairs as JSONL](remaining/classifier-rows.jsonl)

The March session preserved three complete Python source files as tool results, the original terminal output pasted by the user, and the exact subsequent source edit. Running the original command from a clean directory reproduced all 144 pasted output lines after normalizing within-line whitespace. That includes all 18 pass scores, six confusion matrices and six anchor-status summaries across the original configurations. The two original naive scoring modes both reproduced 641/1,500 on pass three. With the answer deliberately added to the input, all three modes reproduced 1,500/1,500 on every pass. Applying only the recorded scoring edit also reproduced the subsequent command’s captured 60-line output tail **byte for byte**. The transcript preserves aggregate output. The individual historical predictions below come from the reproduced program. [Captured CLI replay and source hashes](checks/replay_classifier_cli.py)

## Where the 94 answers went

The SNLI sentence pairs and reference labels carry the Stanford NLP Group's CC BY-SA 4.0 license. [Source and attribution](THIRD_PARTY_NOTICES.md#stanford-natural-language-inference)

| Gold class, 500 pairs each | March correct | Newer correct | Newer minus March |
|---|---:|---:|---:|
| Entailment | 318 | 348 | +30 |
| Neutral | 200 | 214 | +14 |
| Contradiction | 184 | 46 | −138 |
| **Total** | **702** | **608** | **−94** |

The newer run lost **337** answers the March run got right and corrected **243** of its errors. Both got 365 right. Both got 555 wrong, agreeing on the wrong class for 354 and choosing different wrong classes for 201. Across all categories **781 labels changed** and **719 stayed the same**. [Kernel recount](Livnium/ClassifierHistory.lean)

| Gold class | March predicts entailment | Neutral | Contradiction | Newer predicts entailment | Neutral | Contradiction |
|---|---:|---:|---:|---:|---:|---:|
| Entailment | 318 | 87 | 95 | 348 | 129 | 23 |
| Neutral | 170 | 200 | 130 | 230 | 214 | 56 |
| Contradiction | 167 | 149 | 184 | 244 | 210 | 46 |

Three development pairs illustrate each way the final decision could change. Row indices start at zero in replay order. The downloadable rows include the one-based line number in the original SNLI file. The Lean file reader verified every ID, both sentences, the source gold label, and both predictions. [Row-by-row Lean check](checks/CheckClassifierRows.lean)

| Row and SNLI pair ID | Premise | Hypothesis | Gold | March → newer |
|---|---|---|---|---|
| 0 · 2623930900.jpg#0r1n | A man who has a gray beard and gray hair laughs while wearing a purple shirt. | A man is laughing at a woman who has fallen over. | neutral | neutral → contradiction |
| 7 · 628483212.jpg#4r1c | Two teen girls relax on a black futon. | Two young girls are running outside. | contradiction | neutral → entailment |
| 9 · 3078844565.jpg#0r1n | A man in jeans and a white shirt is standing near a rock formation with his back to the camera. | A man asks his friend to record him climbing a rock wall. | neutral | contradiction → neutral |

## How training diverged

On the very first training pair, both empty models assigned zero to every class. The first class, entailment, won the tie and was correct. The March program reinforced every gold label and immediately created an entailment anchor with authority 0.08. The newer program reinforced mistakes only and kept its bank empty. The pair was `7820856922.jpg#2r1e`, source line 129,001. Its premise was “A man in a red hat and shirt is throwing the ball.” Its hypothesis was “The man is in motion.”

The numeric scores already differed on item 2. The first different predicted class appeared on **training item 5**, `4000148666.jpg#1r1n`, source line 184,967. For “A group of three boys are playing soccer while an adult man looks on.” / “The boys are on a team”, March predicted entailment and the newer program predicted neutral, the gold class. The first 100 training items had identical features across the replays. [Native update trace](checks/trace_classifier_updates.py) · [Lean check of the first five items](Livnium/ClassifierHistory.lean)

Three implementation changes affect the fitted model. The newer classifier ranks each candidate by its mean net score against the other two labels. The historical classifier ranked by its authority-weighted pull. This decision also controls mistake feedback during training. The newer update reinforces mistakes only. Its decay rule penalizes the nearest anchor of the incorrectly predicted class. The March rule distributed the penalty among that class’s anchors by activation. All eight combinations below hold data, order, initial state, feature encoder, rewards and decay schedule fixed. Each cell counts correct predictions out of 1,500. Here “newer” uses the newer source with the historical sample size and decay freeze. Running that file with its later defaults would use 5,000 training examples per label and retain decay in pass two. [Native replay](checks/replay_classifier_history.py) · [Lean counts for all 24 passes](Livnium/ClassifierHistory.lean)

| Scorer | Reinforce | Decay targets | Pass 1 | Pass 2 | Pass 3 |
|---|---|---|---:|---:|---:|
| Pull | Every example | Distributed | 617 | 701 | **702** |
| Mean net | Every example | Distributed | 648 | 663 | **678** |
| Mean net | Mistakes | Distributed | 665 | 630 | **607** |
| Mean net | Mistakes | Nearest | 610 | 630 | **608** |
| Pull | Every example | Nearest | 743 | 714 | 700 |
| Pull | Mistakes | Distributed | 625 | 658 | 594 |
| Pull | Mistakes | Nearest | 534 | 665 | 657 |
| Mean net | Every example | Nearest | 656 | 654 | 659 |

Along the first four rows, changing the scorer costs 24 correct answers, changing reinforcement costs another 71, and changing decay adds one back. The order matters. For example, changing reinforcement first while retaining pull and distributed decay takes 702 to 594, a loss of 108.

Swapping the scorer **after training** gives a different result. On the frozen March bank it changed **zero of 1,500** final labels. With the newer bank frozen, switching back to historical pull changed **443** final labels and reduced the score from 608 to 596. Training with the revised scorer and then evaluating accounts for the 678 result. Simply rescoring the frozen March bank leaves it at 702. [Frozen-model proof](Livnium/ClassifierHistory.lean)

## Provenance and limits

- The raw OpenClaw session is `openclaw-conversations-2026-09-02/raw/agents/main/sessions/6dc6bf80-1bc4-4d1c-8f1a-a417a9ac04db.jsonl.reset.2026-03-10T13-08-49.349Z` under the archive root. Its SHA-256 is `cc5388b2e1cecb835437c88e2aa59740aba29de14cb1774738aaedb43484893d`. Records 23, 25 and 27 contain the classifier, store and karmic field. Record 30 contains the exact scoring edit. The captured store is byte-identical to the newer one. The replay uses the archive’s shared base field, whose digest is in the replay script.
- All 37 located copies of the SNLI training JSONL had the same bytes. The same held for all 31 development copies. The train SHA-256 is `ee95dfbc57800f7b1f62b7602ad2b176c2b983210435a49238e660324a01e963`. The dev SHA-256 is `9c03faff70182ef086ebfeed2cffbabb5fcc6a84a8b3314decbbb5b01f07f4bf`. Both programs sampled 2,000 training and 500 development rows per class, using seeds 42 and 99 respectively. The training-order RNG also started at 42.
- The final prediction bytes, encoded as entailment 0, neutral 1, contradiction 2, have SHA-256 `340ad77a131fa74f627ed704d8ba351af59e1652d11256e0b087e382c3cc5852` for March and `29b775775875f57bb2e28df45d939c19f1c0a15af266ec29d1046a98760cc7c9` for the newer run. The nine saved archive checkpoints include a later 20-feature karmic checkpoint that scores **624/1,500** under either scoring rule. The March 702 replay starts from the empty store specified by the recovered program.
- The files establish exact reproduction of the reported experiment on this development split. A claim about performance on independent tasks or stability across training seeds needs additional runs. The reconstructed row-by-row result could be independently compared with a contemporaneous prediction file if one becomes available.

## Reproduce

From the Lean project directory, use Python with NumPy and the pinned Lean toolchain. The first two commands run the complete historical CLI in temporary directories. The eight single-run commands export both scoring readouts after each pass. The final commands compare those exports with the proof fixtures and source examples.

```sh
archive="/path/to/ALL LIVNIUM"
runs="/tmp/livnium-march-classifier"
python3 -B checks/replay_classifier_cli.py "$archive"
python3 -B checks/replay_classifier_cli.py "$archive" --post-edit
for variant in hhh chh cch ccc hhc hch hcc chc; do
  python3 -B checks/replay_classifier_history.py "$archive" "$runs" "$variant"
done
python3 -B checks/check_classifier_replays.py "$runs"
python3 -B checks/trace_classifier_updates.py "$archive"
lake build Livnium
lake env leanchecker -v Livnium.ClassifierHistory
lake env lean --run checks/CheckClassifierRows.lean remaining/classifier-rows.jsonl "$archive/LIVNIUM/DATABANK/by-original-location/test/data/snli_1.0_dev.jsonl"
```
