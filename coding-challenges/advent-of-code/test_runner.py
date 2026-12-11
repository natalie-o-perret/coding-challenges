import json
import os
from pathlib import Path
import shlex
import shutil
import signal
import subprocess
import tempfile
import unittest
from unittest.mock import patch

from test_solutions import (
    answer_matches,
    copy_solutions,
    load_examples,
    missing_examples,
    run_command,
)


class RunnerTest(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory(prefix="aoc runner-")
        self.addCleanup(self.temporary.cleanup)
        self.directory = Path(self.temporary.name)
        self.part = self.directory / "year" / "01" / "01"
        self.part.mkdir(parents=True)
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

    def test_zig_without_year_module_uses_standalone_command(self):
        self.tool("zig")
        result = self.run_wrapper("zig")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(
            self.log.read_text().splitlines(),
            [f"zig:{self.part}:run solution.zig -O ReleaseSafe"],
        )

    def test_zig_can_import_the_shared_year_module(self):
        self.tool("zig")
        (self.part.parent.parent / "common.zig").write_text("pub const value = 42;\n")
        result = self.run_wrapper("zig")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(
            self.log.read_text().splitlines(),
            [
                f"zig:{self.part}:run -O ReleaseSafe --dep year -Mroot=solution.zig -O ReleaseSafe -Myear=../../common.zig"
            ],
        )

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
        self.assertIn("-C overflow-checks=yes", self.log.read_text())
        self.assertFalse(list(self.directory.glob("tmp.*")))

    def test_cargo_keeps_user_flags_and_enables_arithmetic_checks(self):
        self.tool("cargo")
        (self.tools / "cargo").write_text(
            f'#!{self.bash}\nprintf \'%s\\n\' "$RUSTFLAGS" > "$CALL_LOG"\n'
        )
        (self.part / "Cargo.toml").touch()
        self.environment["RUSTFLAGS"] = "-C debuginfo=1"
        result = self.run_wrapper("rust")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(
            self.log.read_text().strip(),
            "-C debuginfo=1 -C debug-assertions=yes -C overflow-checks=yes",
        )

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

    def test_examples_are_discovered_per_year(self):
        old = {"year": 2015, "day": 1, "input": "()", "answers": [0, 0]}
        new = {"year": 2025, "day": 1, "input": "R50", "answers": [1, 1]}
        (self.directory / "examples.json").write_text(json.dumps([old]))
        year = self.directory / "2025"
        year.mkdir()
        (year / "examples.json").write_text(json.dumps([new]))
        self.assertEqual(load_examples(self.directory), [old, new])
        self.assertEqual(load_examples(self.directory, 2025), [new])
        other = self.directory / "2024"
        other.mkdir()
        (other / "examples.json").write_text("unfinished")
        self.assertEqual(load_examples(self.directory, 2025), [new])

    def test_multiline_answers_preserve_pixels_and_spaces(self):
        self.assertTrue(
            answer_matches("Building\nGleam: ## \n .#\nDone\n", "Gleam:", "## \n .#")
        )
        self.assertFalse(answer_matches("Gleam: ##\n .#\n", "Gleam:", "## \n .#"))
        self.assertFalse(answer_matches("Gleam: ##\nwrong\n", "Gleam:", "##\n .#"))

    def test_single_answer_is_required(self):
        self.assertTrue(answer_matches("Header\nGo: 42\n", "Go:", 42))
        self.assertFalse(answer_matches("Go: 41\n", "Go:", 42))
        self.assertFalse(answer_matches("Go: 42\nGo: 42\n", "Go:", 42))
        self.assertFalse(answer_matches("no result\n", "Go:", 42))

    def test_missing_years_and_parts_cannot_pass_silently(self):
        self.assertEqual(len(missing_examples([])), 513)
        self.assertEqual(len(missing_examples([], 2015)), 49)
        self.assertEqual(len(missing_examples([], 2025)), 23)
        first = {"year": 2025, "day": 1, "answers": [0]}
        self.assertEqual(missing_examples([first], 2025, [1]), {(2025, 1, 2)})
        first["answers"].append(0)
        self.assertEqual(missing_examples([first], 2025, [1]), set())
        last = {"year": 2025, "day": 12, "answers": [0]}
        self.assertEqual(missing_examples([last], 2025, [12]), set())

    def test_sandbox_reuses_package_cache_not_inputs_or_compiled_solvers(self):
        source = self.directory / "source"
        project = source / "2025" / "01" / "01"
        packages = project / "build" / "packages"
        packages.mkdir(parents=True)
        (project / "gleam.toml").write_text('name="solution"\n')
        (project / "solution.py").write_text("print(42)\n")
        (packages / ".config_fingerprint").write_text("generated package metadata")
        compiled = project / "build" / "dev"
        compiled.mkdir()
        (compiled / "old.beam").write_text("do not reuse")
        private_input = project.parent / "input.txt"
        private_input.write_text("personal input")
        other = source / "2024"
        other.mkdir()
        (other / "unfinished.py").write_text("unfinished")
        sandbox = self.directory / "sandbox"
        copy_solutions(source, sandbox, {"2025"})
        copied = sandbox / "2025" / "01" / "01"
        self.assertTrue((copied / "solution.py").is_file())
        self.assertTrue((copied / "build/packages/.config_fingerprint").is_file())
        self.assertFalse((copied / "build/dev").exists())
        self.assertFalse((copied.parent / "input.txt").exists())
        self.assertFalse((sandbox / "2024").exists())
        self.assertEqual(private_input.read_text(), "personal input")


if __name__ == "__main__":
    unittest.main()
