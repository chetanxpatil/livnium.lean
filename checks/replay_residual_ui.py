"""Execute the archived dashboard, post and upload handlers with synchronous UI stubs.

This exercises the original callback bodies without a Flutter renderer. The separate
Node fixture tests original mail functions without contacting Gmail.
"""
import argparse
import json
import os
import re
import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory

from replay_residual_apps import DART, dart_config


def section(text, start, end):
    return text[text.index(start):text.index(end, text.index(start) + len(start))]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('archive', type=Path)
    archive = parser.parse_args().archive.resolve()
    dash = (archive/'cult/livngo-ui-main/lib/features/dashboard/presentation/pages/dashboard_page.dart').read_text()
    post = (archive/'flutter/livnium/lib/dashboard_page/components/post.dart').read_text()
    upload = (archive/'flutter/livnium/lib/upload_page/upload_page.dart').read_text()
    tap = section(dash, '  void _onItemTapped(', '  @override')
    vote = section(post, '  void _onUpvotePressed()', '  void _openCommentsSheet')
    labels = re.findall(r"_DockItem\(\s*\d+,\s*selectedIndex,\s*Icons\.\w+,\s*'([^']+)'", dash)
    assert labels == ['Home','Events','Social','Cells','More']
    assert re.search(r'HomePage\(.*\n\s*Events\(.*\n\s*SocialPage\(.*\n\s*const NGO\(\)', dash)
    handlers = re.findall(r'onPressed:\s*\(\)\s*\{([^}]+)\}', upload)
    assert len(handlers)==4 and all(not re.sub(r'//[^\n]*','',s).strip() for s in handlers)
    cli = (archive/'cult/cult_cli/bin/cult.dart').read_text()
    build_uri = section(cli, 'Uri _apiUri(', 'Future<Map<String, dynamic>> _json(')
    dart = """
import 'package:livngo/core/auth/session_state.dart';
import 'package:livngo/features/auth/domain/entities/user.dart';
class Box<T> { T value; Box(this.value); }
class HapticFeedback { static void mediumImpact() {} static void selectionClick() {} }
class Dock {
  final _selectedIndexNotifier = Box(0);
  final _navVisibleNotifier = Box(true);
  int menus = 0;
  Object get context => Object();
  void _showMoreMenu(Object _) { menus++; }
""" + tap + """
}
class Vote {
  int _voteState = 0;
  int _likes = 150;
  void setState(void Function() f) => f();
""" + vote + """
}
""" + build_uri + """
void main(){
 const u=User(id:'fixture',email:'member@example.invalid');
 const signed=SessionState(user:u);
 if (!signed.isLoggedIn || signed.user?.role!='member' || signed.copyWith(user:null).user != u ||
     const SessionState().isLoggedIn) throw StateError('session');
 for (int current=0;current<4;current++) {
  for (int tap=0;tap<5;tap++) {
   final dock=Dock().._selectedIndexNotifier.value=current;
   dock._onItemTapped(tap);
   if (dock._selectedIndexNotifier.value!=(tap==4 ? current:tap) ||
       dock.menus!=(tap==4 ? 1:0)) throw StateError('dock');
  }
 }
 final votes=Vote();
 final drift=[votes._likes];
 votes._onDownvoteLongPressed(); drift.add(votes._likes);
 votes._onDownvotePressed(); drift.add(votes._likes);
 votes._onDownvotePressed(); drift.add(votes._likes);
 if (drift.join(',')!='150,149,148,149' || votes._voteState!=0) throw StateError('vote');
 for (final base in ['http://fixture.invalid','http://fixture.invalid/']) {
  for (final p in ['health','/health']) {
   if (_apiUri(base,p).toString()!='http://fixture.invalid/api/health') throw StateError('URI');
  }
 }
 print('Dashboard: 20 dock cases. Votes: $drift, final state neutral. API URI: 4 slash combinations.');
}
"""
    with TemporaryDirectory() as tmp:
        f = Path(tmp) / 'fixture.dart'
        f.write_text(dart)
        config = dart_config(archive, Path(tmp))
        packages = json.loads(config.read_text())
        app_lock = (archive/'cult/livngo-ui-main/pubspec.lock').read_text()
        version = re.search(r'^  equatable:\n.*?version: "([^"]+)"', app_lock, re.S|re.M).group(1)
        cache = Path(os.environ.get('PUB_CACHE', Path.home()/'.pub-cache'))/'hosted/pub.dev'
        packages['packages'].append(dict(name='equatable',rootUri=(cache/f'equatable-{version}').as_uri()+'/', packageUri='lib/'))
        config.write_text(json.dumps(packages))
        subprocess.run([DART, f'--packages={config}', f], cwd=tmp, check=True)
    subprocess.run(['node', Path(__file__).with_name('residual_apps_mail.cjs'), archive],check=True)


if __name__ == '__main__':
    main()
