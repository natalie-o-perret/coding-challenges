import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from common import solve

assert (
    solve(
        "shiny gold bags contain 2 dark red bags.\ndark red bags contain 3 muted blue bags.\nmuted blue bags contain no other bags.\nbright white bags contain 1 shiny gold bag.",
        1,
    )
    == 1
)
print(f"Python: {solve(Path('../input.txt').read_text(), 1)}")
