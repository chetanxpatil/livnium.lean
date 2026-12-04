# Reproducing the historical checks

Set `ARCHIVE` to the supplied ALL LIVNIUM directory and run these commands from the Lean project directory. The Lean project itself uses the pinned Lean 4.36.0 toolchain and its standard library. Its fixtures contain the inputs needed by the kernel.

```sh
ARCHIVE="/path/to/ALL LIVNIUM"
lake build
lake env python3 checks/replay_kernel.py
lake env lean checks/Axioms.lean
```

The all-module verifier crashed inside the Lean toolchain on this machine. The [replay runner](../checks/replay_kernel.py) calls the official checker in a fresh process per module, then checks the root import module with the same replay routine. The normal `lake build` command also checks the source declarations.

## Compare with the source archive

The [search-fixture extractor](../checks/historical/rebuild_search_fixture.py) reads the original solver assignments, CNFs, CSPs, signed GSET graphs and Ramsey checkpoint. Its output should match the distributed Lean data file byte for byte. It also prints the first invalid clause in each failing SAT record and every monochromatic four-clique in the checkpoint.

```sh
python3 checks/historical/rebuild_search_fixture.py "$ARCHIVE" /tmp/LivniumHistoricalSearchData.lean
diff Livnium/HistoricalSearchData.lean /tmp/LivniumHistoricalSearchData.lean
python3 checks/historical/replay_memory_history.py "$ARCHIVE"
```

The [memory and history replay](../checks/historical/replay_memory_history.py) uses the Python standard library. It reads and hashes the actual snapshot files and checks the archived graph, release entries and error counts. The [results](memory.md) describe what those artifacts establish.

## Original implementations and independent controls

The following Python comparisons use NumPy and scikit-learn. The game modules also import python-chess. The original C validator needs setuptools, NumPy headers and a C compiler. Its replay builds in a temporary directory. For the model replays in this pass, the BLAS and OpenMP thread counts were set to one.

```sh
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 VECLIB_MAXIMUM_THREADS=1
python3 checks/historical/replay_foundations.py "$ARCHIVE" archive
python3 checks/historical/replay_foundations.py "$ARCHIVE" graph
python3 checks/historical/replay_games.py "$ARCHIVE" sudoku
python3 checks/historical/replay_games.py "$ARCHIVE" games
python3 checks/historical/replay_sliding.py "$ARCHIVE"
python3 checks/historical/replay_rule_controls.py "$ARCHIVE"
python3 checks/historical/replay_ramsey_validator.py "$ARCHIVE"
```

The [search and game results](games.md) give the data splits and seeds. The [foundation results](foundations.md), [language results](language.md), and [memory results](memory.md) identify the exact archived inputs and scope for their respective checks. Floating-point values in the text are rounded. Lean uses exact arithmetic for the propositions written in the proof files.

## Archived language weights and predictions

The [variance-certificate replay](../checks/replay_bank_variance.py) reads both float32 embedding banks, recovers their entries exactly as scaled integers and recomputes their centered scatter in fixed integer directions. The [prediction verifier](../checks/historical/verify_language_columns.py) checks the SHA-256 tag on each packed row sequence. The optional row comparison below reruns all eight columns of the matched 1,500-row basin control. The variance replay requires NumPy and CPU PyTorch.

```sh
python3 checks/replay_bank_variance.py "$ARCHIVE" --verify Livnium/HistoricalBankVariance.lean
python3 checks/historical/verify_language_columns.py Livnium/HistoricalLanguageNextScores.lean
python3 checks/historical/replay_language_basins.py "$ARCHIVE" /tmp/livnium-basin-rows
python3 checks/historical/verify_language_columns.py Livnium/HistoricalLanguageNextScores.lean --compare-rows /tmp/livnium-basin-rows
```
