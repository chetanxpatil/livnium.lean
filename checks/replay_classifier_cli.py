"""Run the captured March 10 CLI unmodified and compare its output with the pasted terminal transcript.

Usage: python3 replay_classifier_cli.py "/path/to/ALL LIVNIUM" --stdout original-stdout.txt
"""
import argparse
import difflib
from hashlib import sha256
import json
import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

SESSION = Path('openclaw-conversations-2026-09-02/raw/agents/main/sessions/'
               '6dc6bf80-1bc4-4d1c-8f1a-a417a9ac04db.jsonl.reset.2026-03-10T13-08-49.349Z')
SOURCES = {
    'experiment_snli.py': (23, '2459d0e0eaf7658cd6f7eebf278731ba09055a0e67f51124ccd1dd47131d6c59'),
    'nova_basin_store.py': (25, '07c535c5e81b9895e59c905120e0f292b2459a8b66c78524afa601efdb2e7d11'),
    'demo_karma.py': (27, 'd16d5a0f3220e7f5be0740b06d9929b5aee53d8bf6c195a3141999da2700411a'),
}

def normalized(text):
    return [' '.join(line.split()) for line in text.splitlines()]

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('archive', type=Path)
    parser.add_argument('--stdout', type=Path, help='save the native output including original whitespace')
    parser.add_argument('--post-edit', action='store_true', help='apply the recorded predictor change and compare the original 60-line stdout tail')
    args = parser.parse_args()
    root = args.archive.resolve()
    session_bytes = (root / SESSION).read_bytes()
    if sha256(session_bytes).hexdigest() != 'cc5388b2e1cecb835437c88e2aa59740aba29de14cb1774738aaedb43484893d':
        raise ValueError('Unexpected March 10 session digest')
    events = [json.loads(line) for line in session_bytes.splitlines()]
    pasted = events[14]['message']['content'][0]['text']
    delimiter = '=' * 72
    historical = pasted[pasted.index(delimiter):pasted.rindex(delimiter) + len(delimiter)]
    with TemporaryDirectory(prefix='livnium-march-cli-') as temp:
        folder = Path(temp)
        for name, (line, digest) in SOURCES.items():
            message = events[line - 1]['message']
            data = message['content'][0]['text'].encode()
            if message['toolName'] != 'read' or sha256(data).hexdigest() != digest:
                raise ValueError(f'Source mismatch on line {line} for {name}')
            (folder / name).write_bytes(data)
        if args.post_edit:
            edit = next(c['arguments'] for c in events[29]['message']['content'] if c['type'] == 'toolCall' and c['name'] == 'edit')
            source = folder / 'experiment_snli.py'
            text = source.read_text()
            if text.count(edit['oldText']) != 1:
                raise ValueError('The historical edit does not apply verbatim exactly once')
            source.write_text(text.replace(edit['oldText'], edit['newText']))
        (folder / 'data').symlink_to(root / 'LIVNIUM/DATABANK/by-original-location/test/data', target_is_directory=True)
        (folder / 'livnium').symlink_to(root / 'test/livnium', target_is_directory=True)
        env = {k:v for k,v in os.environ.items() if not k.startswith('SNLI_') and k != 'PYTHONPATH'}
        env.update(OPENBLAS_NUM_THREADS='1', VECLIB_MAXIMUM_THREADS='1', OMP_NUM_THREADS='1',
                   PYTHONDONTWRITEBYTECODE='1', PYTHONUNBUFFERED='1')
        output = subprocess.run([sys.executable, 'experiment_snli.py'], cwd=folder, env=env,
                                capture_output=True, check=True, text=True).stdout
    if args.stdout:
        args.stdout.write_text(output)
    if args.post_edit:
        want = events[38]['message']['details']['aggregated']
        have = ''.join(output.splitlines(keepends=True)[-60:])
        if have != want:
            raise ValueError('The captured post-edit stdout tail differs from this replay')
        print(f'All 60 lines in the tool-captured post-edit stdout tail match byte for byte. SHA-256: {sha256(have.encode()).hexdigest()}')
        return
    have, want = normalized(output), normalized(historical)
    if have != want:
        print('\n'.join(difflib.unified_diff(want, have, fromfile='archived', tofile='new', lineterm='')))
        sys.exit(1)
    print(f'All {len(have)} terminal output lines match after collapsing whitespace within each line.')
    print('Compared all 18 passes, all six confusion matrices, all six anchor summaries and all six best-pass summaries.')
    print('Fresh stdout SHA-256:',sha256(output.encode()).hexdigest())

if __name__ == '__main__':
    main()
