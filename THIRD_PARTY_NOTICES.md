# Third-party benchmark data

The Livnium Noncommercial Research License covers the project's original proof scripts, implementations and documentation. The source datasets carry their own terms, including when their contents appear inside a Lean fixture.

## Stanford Natural Language Inference

The Stanford NLP Group released SNLI 1.0 under Creative Commons Attribution-ShareAlike 4.0 International. The corpus was developed by Samuel R. Bowman, Gabor Angeli, Christopher Potts and Christopher D. Manning. It includes premise captions from the Flickr30k corpus of Peter Young, Alice Lai, Micah Hodosh and Julia Hockenmaier. [SNLI project and dataset](https://nlp.stanford.edu/projects/snli/) · [SNLI paper](https://aclanthology.org/D15-1075/) · [Flickr30k paper](https://aclanthology.org/Q14-1006/) · [CC BY-SA 4.0 terms](https://creativecommons.org/licenses/by-sa/4.0/legalcode.en)

The following SNLI materials and their adaptations are distributed under CC BY-SA 4.0. Its permissions, including commercial reuse under its conditions, apply to those materials.

- `compression/snli-dev-k4.lwb` contains the extracted development hypotheses joined with newlines and losslessly compressed.
- `remaining/classifier-rows.jsonl` selects and reorders 1,500 development pairs, retaining their identifiers, text and reference labels alongside Livnium predictions. `remaining/classifier-differences.html` and `CLASSIFIER-702.md` display examples from the comparison.
- SNLI reference labels in the Lean fixtures are encoded as integer bit planes for the proof checker.

## Adversarial NLI

The `anliGold` fixture in `Livnium/RemainingMindScores.lean` encodes 1,000 ANLI round-one reference labels as bit planes. The source dataset credits Yixin Nie, Adina Williams, Emily Dinan, Mohit Bansal, Jason Weston and Douwe Kiela. Those labels retain the upstream Creative Commons Attribution-NonCommercial 4.0 International license. [ANLI project](https://github.com/facebookresearch/anli) · [ANLI paper](https://aclanthology.org/2020.acl-main.441/) · [Upstream license](https://github.com/facebookresearch/anli/blob/main/LICENSE)

## Gset graph instances

`Livnium/HistoricalSearchData.lean` encodes the edges and weight signs of the G11, G12 and G13 benchmark graphs. The file records the original input hashes. The Livnium license covers the original verification code. Rights in the source graph data remain with their respective holders. [Gset archive](https://web.stanford.edu/~yyye/yyye/Gset/)
