#!/usr/bin/env python3
"""Build matching Debuggable Android templates or compile a project's Java plugin."""
import argparse
import os
from pathlib import Path
import shlex
import shutil
import subprocess
import sys
import tempfile
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[2]


def bundle_commands(jobs, two_d_only=False):
    common = ["scons", f"-j{jobs}", "cache_path=.scons_cache", "cache_limit=2"]
    commands = [common + ["platform=linuxbsd", "target=editor", "arch=x86_64",
                          "x11=no", "wayland=no", "vulkan=no", "accesskit=no", "optimize=none"]]
    for target in ("template_debug", "template_release"):
        commands.append(common + ["platform=android", f"target={target}", "arch=arm64",
                                  "swappy=no", "vulkan=no"] + (["disable_3d=yes"] if two_d_only else []))
    commands.append(["bash", str(ROOT / "platform/android/java/gradlew"),
                     "-p", str(ROOT / "platform/android/java"), "generateGodotTemplates"])
    return commands


def run(command, dry_run=False, env=None, cwd=None):
    print("+ " + shlex.join(command), flush=True)
    if not dry_run:
        subprocess.run(command, cwd=cwd or ROOT, env=env, check=True)


def build_java(project, task, aar, dry_run=False):
    if not project.is_dir():
        raise ValueError(f"Java/Gradle project does not exist: {project}")
    command = ["bash", str(ROOT / "platform/android/java/gradlew"), "-p", str(project), task]
    if dry_run:
        run(command, True, cwd=project)
        return
    if not aar.is_file():
        raise ValueError(f"Godot plugin API AAR does not exist: {aar}. Run bundle first or pass --api-aar.")
    with tempfile.TemporaryDirectory(prefix="debuggable-java-") as folder:
        jar = Path(folder) / "godot-plugin-api.jar"
        with ZipFile(aar) as archive:
            jar.write_bytes(archive.read("classes.jar"))
        env = os.environ.copy()
        env["GODOT_PLUGIN_CLASSPATH"] = str(jar)
        run(command, env=env, cwd=project)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="mode", required=True)
    bundle = sub.add_parser("bundle", help="Linux export editor + arm64 Android templates + Java AAR")
    bundle.add_argument("--jobs", type=int, default=min(os.cpu_count() or 2, 4))
    bundle.add_argument("--dry-run", action="store_true")
    bundle.add_argument("--stage", choices=["all", "editor", "debug", "release", "templates"], default="all")
    bundle.add_argument("--2d-only", dest="two_d_only", action="store_true", help="Omit 3D in Android templates")
    java = sub.add_parser("java", help="Compile a project's Java/Kotlin Android plugin using the matching engine API")
    java.add_argument("--project", required=True, type=Path)
    java.add_argument("--task", default="assembleRelease")
    java.add_argument("--api-aar", type=Path, default=ROOT / "bin/godot-lib.template_debug.aar")
    java.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    try:
        if args.mode == "bundle":
            if args.jobs < 1:
                raise ValueError("--jobs must be positive")
            if not args.dry_run:
                tools = {"editor": ("scons",), "debug": ("scons",), "release": ("scons",),
                         "templates": ("java",), "all": ("java", "scons")}[args.stage]
                for tool in tools:
                    if shutil.which(tool) is None:
                        raise ValueError(f"Required tool is missing: {tool}")
                if args.stage != "editor" and not (os.environ.get("ANDROID_HOME") or os.environ.get("ANDROID_SDK_ROOT")):
                    raise ValueError("Set ANDROID_HOME to an installed Android SDK")
            for stage, command in zip(("editor", "debug", "release", "templates"), bundle_commands(args.jobs, args.two_d_only)):
                if args.stage in ("all", stage):
                    cwd = ROOT / "platform/android/java" if stage == "templates" else ROOT
                    run(command, args.dry_run, cwd=cwd)
        else:
            build_java(args.project.resolve(), args.task, args.api_aar.resolve(), args.dry_run)
    except (ValueError, OSError, subprocess.CalledProcessError) as error:
        print(f"Build failed: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
