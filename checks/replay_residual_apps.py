"""Replay the archived URE CLI and Express server with a private disposable database.

Uses the archived CLI lockfile, the installed Dart package cache and Node dependencies
in the source tree. The scratch client receives a fresh local configuration directory.
"""
import argparse
from contextlib import contextmanager
import json
import os
from pathlib import Path
import re
import secrets
import shutil
import sqlite3
import subprocess
from tempfile import TemporaryDirectory
from urllib.request import Request, urlopen

HERE = Path(__file__).resolve().parent
DART = Path(shutil.which('dart')).resolve()
if DART.parent.joinpath('cache/dart-sdk/bin/dart').exists():
    DART = DART.parent / 'cache/dart-sdk/bin/dart'


def dart_config(archive, scratch):
    manifest = archive / 'cult/cult_cli/pubspec.lock'
    cache = Path(os.environ.get('PUB_CACHE', Path.home() / '.pub-cache')) / 'hosted/pub.dev'
    packages = []
    for name, block in re.findall(r'^  (\w+):\n(.*?)(?=^  \w+:|^sdks:|\Z)', manifest.read_text(), re.M | re.S):
        version = re.search(r'version: "([^"]+)"', block).group(1)
        package = cache / f'{name}-{version}'
        if not (package / 'lib').is_dir():
            raise RuntimeError(f'Missing archived Dart dependency {package}')
        packages.append(dict(name=name, rootUri=package.as_uri()+'/', packageUri='lib/'))
    packages.append(dict(name='livngo', rootUri=(archive/'cult/livngo-ui-main').as_uri()+'/', packageUri='lib/'))
    config = scratch / 'package_config.json'
    config.write_text(json.dumps(dict(configVersion=2, packages=packages)))
    return config


def require(condition, message):
    if not condition:
        raise AssertionError(message)


@contextmanager
def server(archive, db, mode, key):
    env = {'PATH': os.environ['PATH'], 'AUDIT_SESSION_KEY': key}
    proc = subprocess.Popen(['node', HERE/'residual_apps_server.cjs', archive, db, mode],
                            env=env, stdout=subprocess.PIPE, text=True)
    try:
        port = proc.stdout.readline().strip()
        require(port.isdigit(), f'Fixture Express server failed to start: {port!r}')
        yield f'http://127.0.0.1:{port}'
    finally:
        proc.terminate()
        try:
            proc.wait(timeout=5)
        except subprocess.TimeoutExpired:
            proc.kill()
            proc.wait()


def replay_api(archive, scratch, config):
    dbfile = scratch / 'fixture.sqlite'
    secret = secrets.token_hex(32)
    cli = archive / 'cult/cult_cli/bin/cult.dart'
    # With no inherited account configuration the original CLI uses .cult in cwd.
    env = {'PATH': os.environ['PATH'], 'LANG': 'en_US.UTF-8'}
    def client(base, *args):
        done = subprocess.run([DART, f'--packages={config}', cli, '--base-url', base, *args],
                              cwd=scratch, env=env, capture_output=True, text=True, check=True)
        return json.loads(done.stdout)

    passwd = secrets.token_hex(20)
    with server(archive, dbfile, 'prepare', secret) as base:
        health = client(base, 'health')
        require(health['status']=='ok', 'health')
        signup = client(base, 'register', '-e','member@example.invalid','-p',passwd,
                        '--first','Ana','--last','Example','--invite','fixture-invite')
        require(signup['ok'] and signup['user']['role']=='member', 'register')
        login = client(base, 'login', '-e','member@example.invalid','-p',passwd)
        require(login['ok'] and login['user']['id']==signup['user']['id'], 'login')
        token = login['user']['token']
        profile = client(base, 'me')['body']
        require((profile['displayName'],profile['role'],profile['primaryCellId']) ==
                ('Ana Example','member','core'), 'profile')
        for args in [('events','list'), ('chat','groups','list'), ('nova','threads')]:
            response = client(base, *args)
            require(response['status']==200, str(args))
        for msg in ['alpha','beta']:
            post = client(base, 'posts','create','--type','news','--text', msg)
            require(post['status']==201 and post['body']['text']==msg, 'post')
        # Fixture timestamps are equal at SQLite datetime()'s one-second resolution.
        # Freeze them to this specific second to make the pagination test reproducible.
        with sqlite3.connect(dbfile) as db:
            db.execute("UPDATE posts SET created_at='2030-01-01 00:00:00' WHERE author_id=?", (profile['id'],))
        def get(query):
            request = Request(base + '/api/posts?' + query, headers={'Authorization':'Bearer '+token})
            with urlopen(request) as response:
                return json.load(response)['posts']
        require(len(get('limit=2'))==2, 'both posts available')
        require(len(get('limit=1'))==1 and not get('limit=1&before=2030-01-01%2000%3A00%3A00'), 'timestamp-only cursor')
    with server(archive, dbfile, 'reopen', secret) as base:
        after = client(base, 'me')['body']
        posts = client(base, 'posts','list')['body']['posts']
        require(after == profile and sorted(p['text'] for p in posts)==['alpha','beta'], 'restart')
        require(all(p['author']['id']==profile['id'] for p in posts),'post authors')
        with sqlite3.connect(dbfile) as db:
            invite = db.execute('SELECT used_by FROM invites WHERE code=?',('fixture-invite',)).fetchone()
            require(invite==(profile['id'],), 'invited member')
    print('Express/CLI: health ok; invited registration/member, login, me, events, groups, NOVA threads, create/list posts passed.')
    print('Process restart: same account, session and both posts; two same-second rows, limit 1 gives one on page 1 and zero on page 2.')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('archive', type=Path)
    args = parser.parse_args()
    archive = args.archive.resolve()
    with TemporaryDirectory() as tmp:
        scratch = Path(tmp)
        config = dart_config(archive, scratch)
        replay_api(archive, scratch, config)


if __name__ == '__main__':
    main()
