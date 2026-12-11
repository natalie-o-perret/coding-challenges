import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from common import solve

assert (
    solve("byr:1900 iyr:2015 eyr:2025 hgt:170cm hcl:#abcdef ecl:gry pid:012345678", 1)
    == 1
)
print(f"Python: {solve(Path('../input.txt').read_text(), 1)}")
