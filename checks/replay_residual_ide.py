"""Run LivGPT fixtures in a temporary copy with a local Flutter SDK and pub cache.

    python3 checks/replay_residual_ide.py '/path/to/ALL LIVNIUM'
    python3 checks/replay_residual_ide.py '/path/to/ALL LIVNIUM' --archived-suite
    python3 checks/replay_residual_ide.py '/path/to/ALL LIVNIUM' --build web macos ios android

The Android, iOS simulator and macOS builds use debug mode. The web build
exercises default release mode and --no-tree-shake-icons. Windows and Linux
are available as optional targets on hosts supporting those Flutter builds.
"""
import argparse
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory


def run(args, cwd, check=True):
    print(f"Running {' '.join(map(str, args))} in {cwd.name}", flush=True)
    return subprocess.run(args, cwd=cwd, check=check).returncode


def prepare(archive, copy):
    source = archive / "livgpt"
    copy.mkdir()
    for path in ["lib", "package", "test", "assets", "tool", "web"]:
        shutil.copytree(source / path, copy / path,
                        ignore=shutil.ignore_patterns(".dart_tool", "build"))
    for path in ["pubspec.yaml", "pubspec.lock"]:
        shutil.copy2(source / path, copy / path)
    run(["flutter", "pub", "get", "--offline"], copy)


def fixture(copy):
    dart_file = Path(__file__).resolve().parent / "livgpt" / "residual_livgpt_test.dart"
    shutil.copy2(dart_file, copy / "test")
    # This private method has no state dependencies. Extract the original body
    # so the fixture actually executes the same counter used in the chat view.
    chats = (copy / "lib/project/chats/chats.dart").read_text()
    start = chats.index("  int _countWidgets(dynamic node) {")
    end = chats.index("\n  }\n", start) + len("\n  }")
    (copy / "test/residual_count.dart").write_text(
        "part of 'residual_livgpt_test.dart';\n" + chats[start:end] + "\n")
    run(["flutter", "test", "--no-pub", "--reporter", "expanded",
         "test/residual_livgpt_test.dart"], copy)


def builds(copy, root, targets):
    generated = root / "generated_app"
    run(["flutter", "create", "--no-pub", "--project-name", "residual_app",
         "--platforms=android,ios,web,windows,macos,linux", generated.name], root)
    pubspec = generated / "pubspec.yaml"
    contents = pubspec.read_text()
    marker = "dependencies:\n  flutter:"
    if marker not in contents:
        raise ValueError("Flutter starter pubspec dependency layout changed")
    pubspec.write_text(contents.replace(marker,
        "dependencies:\n  json_dynamic_widget: 12.0.0+9\n  flutter:", 1))
    run(["flutter", "pub", "get", "--offline"], generated)
    writer = copy / "tool/replay_writer.dart"
    writer.write_text(
        "import 'package:livgpt/flutrix/flutter_handle/flutrix_project.dart';\n"
        "void main(List<String> args) {\n"
        "  FlutrixProject(projectPath: args.single, displayName: 'Sample').writeRuntime();\n"
        "}\n")
    run(["dart", "--packages=.dart_tool/package_config.json", str(writer),
         str(generated)], copy)
    for target in targets:
        if target == "web":
            run(["flutter", "build", "web", "--no-pub"], copy)
            status = run(["flutter", "build", "web", "--no-pub"], generated, check=False)
            print(f"Generated default web release exit code: {status}", flush=True)
            run(["flutter", "build", "web", "--no-pub", "--no-tree-shake-icons"], generated)
        else:
            platform = "apk" if target == "android" else target
            extra = ["--simulator"] if target == "ios" else []
            run(["flutter", "build", platform, "--debug", "--no-pub", *extra], generated)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path)
    parser.add_argument("--archived-suite", action="store_true")
    parser.add_argument("--build", nargs="+", choices=["web", "android", "ios", "macos", "windows", "linux"])
    args = parser.parse_args()
    with TemporaryDirectory(prefix="livgpt-verification-") as directory:
        root = Path(directory).resolve()
        copy = root / "livgpt"
        prepare(args.archive.resolve(), copy)
        if args.archived_suite:
            status = run(["flutter", "test", "--no-pub", "--reporter", "expanded"], copy, check=False)
            print(f"Archived suite exit code: {status}", flush=True)
        fixture(copy)
        if args.build:
            builds(copy, root, args.build)


if __name__ == "__main__":
    main()
