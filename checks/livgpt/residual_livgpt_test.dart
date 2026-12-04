import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_manager/flutter_manager.dart';
import 'package:livgpt/agents/agent_model.dart';
import 'package:livgpt/agents/ui_generation_pipeline.dart';
import 'package:livgpt/app_theme.dart';
import 'package:livgpt/flutrix/flutter_handle/flutrix_document_source.dart';
import 'package:livgpt/flutrix/flutter_handle/flutrix_project.dart';
import 'package:livgpt/flutrix/flutter_handle/flutrix_file.dart';
import 'package:livgpt/project/chats/chats.dart';
import 'package:livgpt/project/chats/bubbles/thinking_bubble.dart';
import 'package:livgpt/spec/project_artifacts.dart';
import 'package:livgpt/spec/registry_loader.dart';
import 'package:livgpt/projects/components/add_project.dart';

part 'residual_count.dart';

class Responses implements AgentModel {
  final List<String> responses;
  final List<String> prompts = [];
  Responses(this.responses);
  @override
  String get label => 'fixture';
  @override
  Future<String> complete(String prompt) async {
    prompts.add(prompt);
    return responses[prompts.length - 1];
  }
}

class RecordingManager extends Fake implements FlutterManager {
  @override
  final String projectPath;
  @override
  final FlutterEvent state;
  int reloadRequests = 0;
  RecordingManager(this.projectPath, this.state);
  @override
  Future<void> hotReload() async {
    reloadRequests++;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory project;
  setUp(
    () => project = Directory.systemTemp.createTempSync('livgpt-residual-'),
  );
  tearDown(() => project.deleteSync(recursive: true));
  test('runtime readiness, starter and whole-document writes', () async {
    final gen = FlutrixProject(projectPath: project.path, displayName: 'Todo');
    gen.writeRuntime();
    final before = await FlutrixFile.readDocument(projectPath: project.path);
    expect(before, starterDocument('Todo'));
    expect(FlutrixProject.isRuntimeReady(project.path), false);
    File(
      '${project.path}/pubspec.yaml',
    ).writeAsStringSync('name: sample\n# json_dynamic_widget\n');
    File(
      '${project.path}/lib/main.dart',
    ).writeAsStringSync('// json_dynamic_widget\n');
    File('${project.path}/lib/flutrix.dart').writeAsStringSync('');
    expect(FlutrixProject.isRuntimeReady(project.path), true);
    final a = ProjectArtifacts(project.path),
        b = ProjectArtifacts(project.path);
    a.writeSpec({'title': 'old', 'count': 0});
    final left = a.readSpec()!..['title'] = 'new';
    final right = b.readSpec()!..['count'] = 1;
    a.writeSpec(left);
    b.writeSpec(right);
    expect(a.readSpec(), {'title': 'old', 'count': 1});
    for (final n in ['Todo', 'Blog', 'Dashboard']) {
      final doc = starterDocument(n);
      final normalized = jsonEncode(
        doc,
      ).replaceFirst('LivGPT: $n', 'LivGPT: NAME');
      expect(normalized, jsonEncode(starterDocument('NAME')));
    }
    print('READINESS=true staleWrites=${a.readSpec()}');
  });

  test('requirements parser actually repairs once', () async {
    final registry = await RegistryLoader.load();
    final vocab = registry.design.intentVocabulary;
    final bare = {
      'specVersion': '1.0',
      'app': {
        'name': 'X',
        'purpose': 'Y',
        'audience': ['A'],
        'platforms': ['web'],
      },
      'designIntent': {
        'theme': 'dark',
        'mood': [vocab['mood']!.first],
        'density': vocab['density']!.first,
        'contrast': vocab['contrast']!.first,
      },
      'screens': [
        {
          'id': 'home',
          'name': 'Home',
          'purpose': 'P',
          'sections': [
            {'id': 'a', 'role': 'R'},
          ],
        },
      ],
      'content': {'items': []},
      'navigation': {
        'type': 'stack',
        'initial': 'home',
        'items': ['home'],
      },
      'assumptions': [],
      'openQuestions': [],
    };
    expect(registry.validateSpec(bare), isEmpty);
    for (final (responses, calls, ok) in [
      ([jsonEncode(bare)], 1, true),
      (['no JSON', jsonEncode(bare)], 2, true),
      (['no JSON', '{}'], 2, false),
    ]) {
      final model = Responses(responses);
      final result = await UiGenerationPipeline(
        model: model,
        registry: registry,
        accentHex: '#336699',
      ).understand('Build a timer');
      expect(model.prompts.length, calls);
      expect(result.isSuccess, ok);
      expect(model.prompts.first, contains('Build a timer'));
    }
    print(
      'PIPELINE calls=1/2/2, successful=true/true/false; minimal spec without app.primaryGoal or constraints accepted',
    );
  });
  test(
    'extension loader overlays recipes and diagnoses invalid targets',
    () async {
      // Before the first ThinkingBubble is mounted, _send's fast completion
    // can reach this hide path before the opacity controller has been set.
    expect(
      ThinkingBubbleAnimationManager.hide,
      throwsA(predicate((Object error) =>
          error.toString().contains('LateInitializationError') &&
          error.toString().contains('_opacityController'))),
    );
    final base = await RegistryLoader.load();
      final file = ProjectArtifacts(project.path).extensionsFile;
      file.parent.createSync(recursive: true);
      final recipe = {'appliesTo': 'text', 'purpose': 'audit', 'args': {}};
      file.writeAsStringSync(
        jsonEncode({
          'recipes': {'text.body': recipe, 'fixture.card': recipe},
        }),
      );
      var extended = await RegistryLoader.load(projectPath: project.path);
      expect(extended.design.recipes['text.body']!.purpose, 'audit');
      expect(extended.design.recipes.length, base.design.recipes.length + 1);
      expect(extended.design.recipes.containsKey('fixture.card'), true);
      expect(base.design.recipes.containsKey('fixture.card'), false);
      final broken = {
        'appliesTo': 'absent_widget',
        'purpose': 'audit',
        'args': {},
      };
      file.writeAsStringSync(
        jsonEncode({
          'recipes': {'fixture.bad': broken},
        }),
      );
      extended = await RegistryLoader.load(projectPath: project.path);
      expect(extended.design.recipes.containsKey('fixture.bad'), true);
      expect(
        extended.validateIndexes().join(' '),
        contains('targets unknown component "absent_widget"'),
      );
      print(
        'EXTENSIONS base=${base.design.recipes.length}, one new recipe+one override=${base.design.recipes.length + 1}; invalid target was loaded and validateIndexes detected it',
      );
      expect(AppPlatform.values.map((p) => p.name).toList(), [
        'android',
        'ios',
        'web',
        'windows',
        'macos',
        'linux',
      ]);
      print('PLATFORMS=${AppPlatform.values.map((p) => p.name).join(",")}');
    },
  );
  test('chat summary counts navigation along with widgets', () {
    final root = {
      'type': 'scaffold',
      'args': {
        'body': {
          'type': 'text',
          'args': {'text': 'Hi'},
        },
      },
    };
    final document = legacyDocument(root);
    expect(_countWidgets(root), 2);
    expect(_countWidgets(document), 3);
    print(
      'METRIC actual source counts 3 on whole document, 2 in its only widget tree',
    );
  });
  for (final state in [FlutterEvent.running, FlutterEvent.stopped]) {
    testWidgets('actual chat persists pasted UI with ${state.name} manager', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      ThinkingBubbleAnimationManager.init(TestVSync());
      final mgr = RecordingManager(project.path, state);
      final doc = legacyDocument({
        'type': 'scaffold',
        'args': {
          'body': {
            'type': 'text',
            'args': {'text': 'Hi'},
          },
        },
      });
      final registry = await RegistryLoader.load();
      final issues = registry.validateDocument(doc, accentHex: '#336699');
      expect(issues, isEmpty);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: Chats(flutterManager: mgr, accentHex: '#336699'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), jsonEncode(doc));
      await tester.pump();
      await tester.tap(find.byTooltip('Send spec'));
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(ProjectArtifacts(project.path).readDocument(), doc);
      expect(mgr.reloadRequests, state == FlutterEvent.running ? 1 : 0);
      print(
        'PASTE ${state.name} document matched, reload requests ${mgr.reloadRequests}',
      );
      await tester.pumpWidget(const SizedBox());
    });
  }
}
