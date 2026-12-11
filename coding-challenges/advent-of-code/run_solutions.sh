#!/bin/bash

# Source this script, then call run_all_solutions "Title" [languages...].

run_solution() (
    set -euo pipefail
    case "$1" in
        fsharp) dotnet fsi --define:DEBUG solution.fsx ;;
        csharp) dotnet run --file solution.cs --no-launch-profile --property:PublishAot=false ;;
        python) python3 solution.py ;;
        clojure) clojure -M solution.clj ;;
        rust)
            if [[ -f Cargo.toml ]]; then
                RUSTFLAGS="${RUSTFLAGS:-} -C debug-assertions=yes -C overflow-checks=yes" cargo run --release --quiet
            else
                # rustc also writes intermediate objects beside the output.
                build_dir=$(mktemp -d)
                trap 'rm -rf -- "$build_dir"' EXIT
                binary="$build_dir/solution"
                rustc -C opt-level=3 -C debug-assertions=yes -C overflow-checks=yes solution.rs -o "$binary"
                "$binary"
            fi
            ;;
        zig)
            if [[ -f ../../common.zig ]]; then
                zig run -O ReleaseSafe --dep year -Mroot=solution.zig -O ReleaseSafe -Myear=../../common.zig
            else
                zig run solution.zig -O ReleaseSafe
            fi
            ;;
        go) GOTOOLCHAIN=local go run solution.go ;;
        gleam) gleam run -m solution ;;
        *) echo "Unknown language: $1" >&2; exit 2 ;;
    esac
)

run_all_solutions() (
    set -euo pipefail
    title="$1"
    shift
    cd -- "$(dirname -- "${BASH_SOURCE[1]}")"
    echo "=== $title ==="
    if [[ $# -eq 0 ]]; then
        set -- fsharp csharp python clojure rust zig go gleam
    fi
    for language in "$@"; do
        run_solution "$language"
    done
)
