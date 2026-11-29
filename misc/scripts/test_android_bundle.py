import importlib.util
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
from zipfile import ZipFile

SCRIPT = Path(__file__).with_name('build_android_bundle.py')
spec = importlib.util.spec_from_file_location('android_bundle', SCRIPT)
build = importlib.util.module_from_spec(spec)
spec.loader.exec_module(build)


class BundleTests(unittest.TestCase):
    def test_editor_retains_3d_and_templates_use_arm64(self):
        commands = build.bundle_commands(2)
        self.assertNotIn('disable_3d=yes', commands[0])
        for command in commands[1:3]:
            self.assertIn('platform=android', command)
            self.assertIn('arch=arm64', command)
        self.assertEqual(commands[-1][-1], 'generateGodotTemplates')

    def test_java_receives_matching_api_for_whole_build(self):
        with tempfile.TemporaryDirectory() as folder:
            project = Path(folder)
            aar = project / 'api.aar'
            with ZipFile(aar, 'w') as archive:
                archive.writestr('classes.jar', b'test-api')
            def compile_project(command, **kwargs):
                self.assertEqual(command[-1], ':updater:assembleRelease')
                self.assertEqual(kwargs['cwd'], project)
                api = Path(kwargs['env']['GODOT_PLUGIN_CLASSPATH'])
                self.assertEqual(api.read_bytes(), b'test-api')
            with patch.object(build.subprocess, 'run', side_effect=compile_project):
                build.build_java(project, ':updater:assembleRelease', aar)

    def test_template_assembly_requires_java_but_not_scons(self):
        with patch.object(build.sys, 'argv', ['build', 'bundle', '--stage', 'templates']), \
             patch.object(build.shutil, 'which', side_effect=lambda tool: '/bin/java' if tool == 'java' else None), \
             patch.dict(build.os.environ, {'ANDROID_HOME': '/sdk'}), \
             patch.object(build, 'run') as run:
            self.assertEqual(build.main(), 0)
            self.assertEqual(run.call_count, 1)
            self.assertEqual(run.call_args.args[0][-1], 'generateGodotTemplates')
            self.assertEqual(run.call_args.kwargs['cwd'], build.ROOT / 'platform/android/java')

    def test_missing_api_is_reported_before_gradle(self):
        with tempfile.TemporaryDirectory() as folder:
            with self.assertRaisesRegex(ValueError, 'Run bundle first'):
                build.build_java(Path(folder), 'assembleRelease', Path(folder) / 'missing.aar')


if __name__ == '__main__':
    unittest.main()
