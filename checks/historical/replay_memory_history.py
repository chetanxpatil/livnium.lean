"""Replay the historical graph, error, snapshot, and alpha counts from ALL LIVNIUM.

python3 replay_memory_history.py "/path/to/ALL LIVNIUM"
Only the Python standard library is required. Original files are read only.
"""
import argparse
from collections import Counter
import csv
import hashlib
import json
from pathlib import Path
import zipfile


def digest(data):
    return hashlib.sha256(data).hexdigest()


def replay(root):
    graph = root / "test/lab/infected/python/clean-nova-livnium/livnium/tools/visualize/mindmap.json"
    data = json.loads(graph.read_bytes())
    ids = {n["id"] for n in data["nodes"]}
    pairs = [tuple(sorted([e["source"], e["target"]])) for e in data["edges"]]
    assert all(a != b and a in ids and b in ids for a, b in pairs)
    nodes_in_basins = [v for b in data["basins"] for v in b["node_ids"]]
    assert len(set(nodes_in_basins)) == len(nodes_in_basins)
    print("Graph (nodes, edge records, distinct edges, basin members)",
          len(ids), len(pairs), len(set(pairs)), len(nodes_in_basins))

    manifest = root / "LIVNIUM_MEMORY/inventory/source_files.tsv"
    prefix = "/Users/chetanpatil/Desktop/livnium-sacred copy/"
    with manifest.open() as stream:
        tree = [record for record in csv.DictReader(stream, delimiter="\t")
                if record["path"].startswith(prefix)]
    eyes = [record for record in tree if record["path"].startswith(prefix + "eyes/")]
    for record in eyes:
        actual = root / "test/livnium-sacred copy" / record["path"][len(prefix):]
        assert digest(actual.read_bytes()) == record["sha256"], actual
    print("Eyes and full inventory (rows, distinct digests)",
          (len(eyes), len({r["sha256"] for r in eyes})),
          (len(tree), len({r["sha256"] for r in tree})))

    errors = root / "test/lab/infected/archive/nova_v3/errors_calibrated.jsonl"
    rows = [json.loads(line) for line in errors.read_text().splitlines()]
    assert all(r["pred_index"] != r["gold_index"] for r in rows)
    assert all(max(range(3), key=r["probabilities"].__getitem__) == r["pred_index"] for r in rows)
    print("SNLI (unique sentence pairs, gold/prediction counts)",
          len({(r["premise"], r["hypothesis"]) for r in rows}),
          sorted(Counter((r["gold_index"],r["pred_index"]) for r in rows).items()))

    archive_dir = root / "LIVNIUM/ZIPS/by-original-location/test"
    manifests = []
    for filename in ("livnium.core-0.0.1-multi-basin.zip", "livnium.core-0.0.3.zip"):
        with zipfile.ZipFile(archive_dir / filename) as archive:
            hashes = {"/".join(Path(f.filename).parts[1:]): digest(archive.read(f))
                      for f in archive.infolist() if not f.is_dir()}
            manifests.append(hashes)
    a,b = manifests
    both = a.keys() & b.keys()
    print("Core ZIPs (equal, changed, first-only, second-only)",
          sum(a[k] == b[k] for k in both), sum(a[k] != b[k] for k in both),
          len(a.keys()-b.keys()), len(b.keys()-a.keys()))

    stress = json.loads((root/"livnium-SAVES/results/arxiv_stress_results.json").read_text())
    m = stress["mode_b"]
    print("Governor retained (technical,total, function,total)",
          m["tech_total"]-m["tech_pruned"], m["tech_total"],
          m["func_total"]-m["func_pruned"], m["func_total"])


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path)
    replay(parser.parse_args().archive)
