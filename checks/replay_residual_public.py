"""Rebuild the archived offer pages, run both observer modules, and bind the Lean fixture.

Usage: python3 checks/replay_residual_public.py "/path/to/ALL LIVNIUM"
Requires Node 22 with type stripping, Beautiful Soup 4, and the archived node_modules.
All generated files go to a temporary directory.
"""
import argparse
import json
import math
from pathlib import Path
import re
import shutil
import subprocess
from tempfile import TemporaryDirectory

from bs4 import BeautifulSoup

LABELS = ["entailment", "contradiction", "neutral"]
LEAN = Path(__file__).resolve().parents[1] / "Livnium/ResidualPublic.lean"


def text_list(values):
    return "[" + ", ".join(json.dumps(s, ensure_ascii=False) for s in values) + "]"


def render_catalog(archive, temp):
    site = archive / "livnium-static"
    shutil.copytree(site / "scripts", temp / "scripts")
    shutil.copytree(site / "templates", temp / "templates")
    (temp / "src").mkdir()
    (temp / "public").mkdir()
    for name in ["model-walkthrough-data.ts", "icons.ts"]:
        shutil.copyfile(site / "src" / name, temp / "src" / name)
    shutil.copyfile(site / "package.json", temp / "package.json")
    subprocess.run(["node", "--experimental-strip-types", "scripts/generate.mjs"], cwd=temp, check=True)
    def page(name):
        return BeautifulSoup((temp / (name + ".html")).read_text(), "html.parser")
    index, services, company = (page(name) for name in ["index", "services", "company"])
    out = []
    links = [a["href"].split("#")[1] for a in index.select(".services-grid a.service")]
    out.append("private def homeLinks : List String := " + text_list(links))
    details = services.select(".service-details article")
    def slug_ref(href):
        stem = "https://livnium.com/services#"
        assert href.startswith(stem)
        return href[len(stem):]
    graph = json.loads(services.select_one('script[type="application/ld+json"]').string)["@graph"]
    catalog, = [node for node in graph if node["@type"] == "OfferCatalog"]
    offers = [item["itemOffered"] for item in catalog["itemListElement"]]
    assert all(item["@type"] == "Offer" for item in catalog["itemListElement"])
    assert all(item["@type"] == "Service" and item["provider"]["@id"] == "https://livnium.com/#organization"
               and item["url"] == item["@id"] for item in offers)
    out.append("private def catalogIds : List String := " + text_list([slug_ref(o["url"]) for o in offers]))
    out.append("private def pageSections : List (String × String × List String) := [")
    rows = []
    for d in details:
        row = [d["id"], d.select_one(".service-example span").get_text(strip=True),
               [e.get_text(" ", strip=True) for e in d.select(".capability-list li")]]
        rows.append("  (" + json.dumps(row[0]) + ", " + json.dumps(row[1]) + ", " + text_list(row[2]) + ")")
    out.append(",\n".join(rows) + "]")
    directions = [(a.h3.get_text(strip=True), a["href"]) for a in company.select(".company-directions a")]
    assert all((temp / (dest.lstrip("/") + ".html")).is_file() for _, dest in directions)
    out.append("private def directions : List (String × String) := [" +
               ", ".join(f"({json.dumps(k)}, {json.dumps(v)})" for k,v in directions) + "]")
    return out


def trace_data(archive):
    path = archive / "DOWNLOADS SAVE/livnium-main/demo/viz_data.json"
    data = json.loads(path.read_text())
    assert data["meta"]["steps"] == 6 and len(data["points"]) == 300
    rows = []
    for i, p in enumerate(data["points"]):
        assert p["id"] == i and p["label_idx"] == LABELS.index(p["label"])
        assert p["correct"] == (p["prediction"] == p["label"])
        assert all(len(p[k]) == 7 for k in ["cos_e", "cos_c", "cos_n", "trajectory_2d", "energy"])
        def aligned(step):
            pairs = [p[k][step].as_integer_ratio() for k in ["cos_e", "cos_c", "cos_n"]]
            den = math.lcm(*(d for _, d in pairs))
            return "(" + ", ".join(str(n * (den // d)) for n,d in pairs) + ")"
        rows.append(f"  ⟨{aligned(0)}, {aligned(6)}, {LABELS.index(p['prediction'])}, {p['label_idx']}⟩")
    return ["private def samples : List Trace := [", ",\n".join(rows) + "]"]


def run_observers(archive, temp):
    suite = (archive / "livnium-static/tests/core-observer.test.mjs").read_text()
    results = []
    caps = []
    for folder, src in [("livnium-homepage-preview", "app"), ("livnium-static", "src")]:
        pkg = archive / folder
        sub = temp / folder
        sub.mkdir()
        (sub / "node_modules").symlink_to(pkg / "node_modules", target_is_directory=True)
        observer = pkg / src / "core-observer.ts"
        (sub / "suite.mjs").write_text(suite.replace("../src/core-observer.ts", observer.as_uri()))
        run = subprocess.run(["node", "--experimental-strip-types", "--test", "suite.mjs"],
                             cwd=sub, check=True, capture_output=True, text=True)
        passed, = re.findall(r'^# pass (\d+)$', run.stdout, re.M)
        assert "# fail 0" in run.stdout and int(passed) == 4
        engine = (pkg / src / "core-engine.ts").read_text()
        matches = re.findall(r'const dt = Math\.min\(\(time - last\) / 1000, (0\.\d+)\);', engine)
        assert len(matches) == 1 and "if (!paused) phase += dt;" in engine
        caps.append(round(1000 * float(matches[0])))
        line = next(s.strip() for s in engine.splitlines() if "const dt = Math.min((time - last)" in s)
        probe = "const time=100,last=0,paused=false; let phase=0; " + line + " if (!paused) phase += dt; console.log(phase*1000)"
        phase = subprocess.check_output(["node", "-e", probe], text=True).strip()
        results.append((folder, passed, phase))
    for folder, passed, phase in results:
        print(f"{folder}: {passed} observer tests passed; isolated 100 ms unpaused tick adds {phase} ms")
    return [f"private def previewCap : Nat := {caps[0]}", f"private def staticCap : Nat := {caps[1]}"]


def observations(archive):
    with TemporaryDirectory() as folder:
        tmp = Path(folder)
        blocks = render_catalog(archive, tmp) + run_observers(archive, tmp) + trace_data(archive)
    return "\n".join(blocks)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path)
    args = parser.parse_args()
    measured = observations(args.archive.resolve())
    saved = LEAN.read_text().split("-- BEGIN MEASUREMENTS\n")[1].split("\n-- END MEASUREMENTS")[0]
    if measured != saved:
        raise SystemExit("The newly extracted source observations differ from the Lean fixture.")
    print("Matched generated company and service structures, frame caps, and 300 saved trace rows.")
