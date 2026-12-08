"""Run native solutions against shared examples without touching personal inputs."""

import argparse
import json
import os
from pathlib import Path
import shutil
import signal
import subprocess
import tempfile


ROOT = Path(__file__).resolve().parent
LANGUAGES = {
    "fsharp": "F#",
    "csharp": "C#",
    "python": "Python",
    "clojure": "Clojure",
    "rust": "Rust",
    "zig": "Zig",
    "go": "Go",
    "gleam": "Gleam",
}


def run_command(command, cwd, environment):
    with subprocess.Popen(
        command,
        cwd=cwd,
        env=environment,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
        start_new_session=True,
    ) as process:
        try:
            stdout, stderr = process.communicate(timeout=300)
        except subprocess.TimeoutExpired:
            try:
                os.killpg(process.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            stdout, stderr = process.communicate()
            return subprocess.CompletedProcess(
                command, 124, stdout, stderr + "\nTimed out after 300 seconds\n"
            )
        return subprocess.CompletedProcess(command, process.returncode, stdout, stderr)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--language", nargs="+", choices=LANGUAGES, default=list(LANGUAGES)
    )
    parser.add_argument("--year", type=int)
    parser.add_argument("--day", type=int, nargs="+")
    parser.add_argument(
        "--slow", action="store_true", help="include full MD5 mining examples"
    )
    args = parser.parse_args()
    examples = [
        example
        for example in json.loads((ROOT / "examples.json").read_text())
        if (args.year is None or example["year"] == args.year)
        and (args.day is None or example["day"] in args.day)
        and (args.slow or not example.get("slow"))
    ]
    if not examples:
        parser.error("no examples match the selection")

    runs = 0
    environment = {**os.environ, "DOTNET_CLI_TELEMETRY_OPTOUT": "1"}
    with tempfile.TemporaryDirectory(prefix="aoc-test-") as temporary:
        environment["ZIG_GLOBAL_CACHE_DIR"] = str(Path(temporary) / "zig-cache")
        sandbox = Path(temporary) / "advent-of-code"
        shutil.copytree(
            ROOT,
            sandbox,
            ignore=shutil.ignore_patterns(
                "input.txt",
                "build",
                "target",
                "bin",
                "obj",
                ".zig-cache",
                "__pycache__",
                ".cpcache",
            ),
        )
        for example in examples:
            day = sandbox / str(example["year"]) / f"{example['day']:02d}"
            (day / "input.txt").write_text(example["input"])
            for part, answer in enumerate(example["answers"], start=1):
                for language in args.language:
                    result = run_command(
                        ["bash", str(day / f"{part:02d}" / "run_all.sh"), language],
                        sandbox,
                        environment,
                    )
                    output = result.stdout + result.stderr
                    label = LANGUAGES[language] + ":"
                    answers = [
                        line.strip()
                        for line in output.splitlines()
                        if line.startswith(label)
                    ]
                    expected = f"{label} {answer}"
                    if result.returncode or answers != [expected]:
                        raise SystemExit(
                            f"FAIL {example['year']}/{example['day']:02d}/{part:02d} {language}"
                            f" (exit {result.returncode}, expected {expected!r})\n{output}"
                        )
                    runs += 1
            print(
                f"PASS {example['year']}/{example['day']:02d}: {len(args.language)} languages",
                flush=True,
            )
    print(f"PASS {runs} solver runs")


if __name__ == "__main__":
    main()
