import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from jigsaw import check, solve


def water_roughness(source):
    return solve(source, 2)


check()
print(f"Python: {water_roughness(Path('../input.txt').read_text())}")
