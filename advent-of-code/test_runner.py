import os
from pathlib import Path
import shlex
import shutil
import signal
import subprocess
import tempfile
import unittest
from unittest.mock import patch

from test_solutions import run_command


class RunnerTest(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory(prefix="aoc runner-")
        self.addCleanup(self.temporary.cleanup)
        self.directory = Path(self.temporary.name)
        self.part = self.directory / "part"
        self.part.mkdir()
        self.tools = self.directory / "tools"
        self.tools.mkdir()
        self.log = self.directory / "calls"
        self.bash = shutil.which("bash")
        runner = Path(__file__).resolve().parent / "run_solutions.sh"
        self.wrapper = self.part / "run_all.sh"
        self.wrapper.write_text(
            f'ulimit -c 0\nsource {shlex.quote(str(runner))}\nrun_all_solutions Test "$@"\n'
        )
        self.environment = {
            **os.environ,
            "PATH": str(self.tools) + os.pathsep + os.environ["PATH"],
            "CALL_LOG": str(self.log),
        }

    def tool(self, name, status=0):
        path = self.tools / name
        path.write_text(
            f'#!{self.bash}\nprintf \'%s\\n\' "{name}:$PWD:$*" >> "$CALL_LOG"\nexit {status}\n'
        )
        path.chmod(0o755)

    def run_wrapper(self, *languages):
        return subprocess.run(
            [self.bash, str(self.wrapper), *languages],
            cwd=self.directory,
            env=self.environment,
            capture_output=True,
            text=True,
        )

    def test_selected_languages_run_from_part_directory(self):
        self.tool("go")
        self.tool("gleam")
        result = self.run_wrapper("go", "gleam")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(
            self.log.read_text().splitlines(),
            [f"go:{self.part}:run solution.go", f"gleam:{self.part}:run -m solution"],
        )

    def test_failure_is_not_hidden_and_stops_the_batch(self):
        self.tool("python3", status=7)
        self.tool("go")
        result = self.run_wrapper("python", "go")
        self.assertEqual(result.returncode, 7)
        self.assertEqual(len(self.log.read_text().splitlines()), 1)

    def test_default_runs_all_eight_languages(self):
        for name in ("dotnet", "python3", "clojure", "cargo", "zig", "go", "gleam"):
            self.tool(name)
        (self.part / "Cargo.toml").touch()
        result = self.run_wrapper()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(
            [line.split(":", 1)[0] for line in self.log.read_text().splitlines()],
            ["dotnet", "dotnet", "python3", "clojure", "cargo", "zig", "go", "gleam"],
        )

    def test_failed_rust_build_cleans_up_its_temporary_binary(self):
        self.tool("rustc", status=9)
        self.environment["TMPDIR"] = str(self.directory)
        result = self.run_wrapper("rust")
        self.assertEqual(result.returncode, 9)
        self.assertFalse(list(self.directory.glob("tmp.*")))

    def test_parallel_rust_builds_get_separate_directories(self):
        self.tool("rustc")
        (self.tools / "rustc").write_text(
            f"#!{self.bash}\noutput=${{!#}}\n"
            'printf "%s\\n" "output:$output" >> "$CALL_LOG"\n'
            f"printf '%s\\n' {shlex.quote('#!' + self.bash)} 'exit 0' > \"$output\"\n"
            'chmod +x "$output"\n'
        )
        self.environment["TMPDIR"] = str(self.directory)
        processes = [
            subprocess.Popen(
                [self.bash, str(self.wrapper), "rust"],
                cwd=self.directory,
                env=self.environment,
                stdout=subprocess.PIPE,
                stderr=subprocess.PIPE,
                text=True,
            )
            for _ in range(2)
        ]
        for process in processes:
            _, stderr = process.communicate(timeout=10)
            self.assertEqual(process.returncode, 0, stderr)
        directories = [
            Path(line.removeprefix("output:")).parent
            for line in self.log.read_text().splitlines()
        ]
        self.assertEqual(len(set(directories)), 2)
        self.assertTrue(
            all(
                path.parent == self.directory and not path.exists()
                for path in directories
            )
        )

    def test_unknown_language_fails(self):
        result = self.run_wrapper("unknown")
        self.assertEqual(result.returncode, 2)
        self.assertIn("Unknown language: unknown", result.stderr)

    @unittest.skipUnless(shutil.which("dotnet"), "requires the .NET SDK")
    def test_fsharp_assertions_fail_the_process(self):
        (self.part / "solution.fsx").write_text(
            'assert false\nprintfn "ASSERTION_WAS_SKIPPED"\n'
        )
        result = self.run_wrapper("fsharp")
        self.assertNotEqual(result.returncode, 0)
        self.assertNotIn("ASSERTION_WAS_SKIPPED", result.stdout)

    @unittest.skipUnless(shutil.which("dotnet"), "requires the .NET SDK")
    def test_csharp_assertions_fail_the_process(self):
        (self.part / "solution.cs").write_text(
            "using System.Diagnostics;\nDebug.Assert(false);\n"
            'System.Console.WriteLine("ASSERTION_WAS_SKIPPED");\n'
        )
        result = self.run_wrapper("csharp")
        self.assertNotEqual(result.returncode, 0)
        self.assertNotIn("ASSERTION_WAS_SKIPPED", result.stdout)

    def test_timeout_stops_the_whole_compiler_process_group(self):
        with (
            patch("test_solutions.subprocess.Popen") as popen,
            patch("test_solutions.os.killpg") as kill,
        ):
            process = popen.return_value.__enter__.return_value
            process.pid = 123
            process.communicate.side_effect = [
                subprocess.TimeoutExpired(["compiler"], 300),
                ("out", "err"),
            ]
            result = run_command(["compiler"], self.part, self.environment)
            self.assertTrue(popen.call_args.kwargs["start_new_session"])
            kill.assert_called_once_with(123, signal.SIGKILL)
            self.assertEqual(result.returncode, 124)
            self.assertEqual(result.stdout, "out")
            self.assertIn("Timed out after 300 seconds", result.stderr)


if __name__ == "__main__":
    unittest.main()
