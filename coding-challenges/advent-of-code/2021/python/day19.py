import re
from collections import Counter
from itertools import permutations, product

ROTATIONS = []
for permutation in permutations(range(3)):
    parity = (-1) ** sum(
        permutation[i] > permutation[j] for i in range(3) for j in range(i + 1, 3)
    )
    for signs in product((-1, 1), repeat=3):
        if parity * signs[0] * signs[1] * signs[2] == 1:
            ROTATIONS.append((permutation, signs))


def rotate(point, rotation):
    permutation, signs = rotation
    return tuple(signs[i] * point[permutation[i]] for i in range(3))


def align(source):
    scanners, identifiers = [], set()
    for group in re.split(r"\n\s*\n", source.strip()):
        lines = group.splitlines()
        header = re.fullmatch(r"--- scanner (\d+) ---", lines[0].strip())
        if not header or header[1] in identifiers:
            raise ValueError("invalid scanner header")
        identifiers.add(header[1])
        points = []
        for line in lines[1:]:
            if not re.fullmatch(r"-?\d+,-?\d+,-?\d+", line.strip()):
                raise ValueError("invalid beacon")
            points.append(tuple(map(int, line.split(","))))
        if not points or len(points) != len(set(points)):
            raise ValueError("empty scanner or duplicate beacon")
        scanners.append(points)
    beacons, positions = set(scanners[0]), [(0, 0, 0)]
    pending = scanners[1:]
    while pending:
        progress = False
        following = []
        for scanner in pending:
            found = None
            for rotation in ROTATIONS:
                points = [rotate(point, rotation) for point in scanner]
                translations = Counter(
                    tuple(left[i] - right[i] for i in range(3))
                    for left in beacons
                    for right in points
                )
                for offset, count in translations.items():
                    if count >= 12:
                        moved = {
                            tuple(point[i] + offset[i] for i in range(3))
                            for point in points
                        }
                        if len(moved & beacons) >= 12:
                            found = offset, moved
                            break
                if found:
                    break
            if found:
                offset, moved = found
                beacons.update(moved)
                positions.append(offset)
                progress = True
            else:
                following.append(scanner)
        if not progress:
            raise ValueError(
                "scanners cannot be aligned with twelve overlapping beacons"
            )
        pending = following
    return len(beacons), max(
        sum(abs(a - b) for a, b in zip(left, right))
        for left in positions
        for right in positions
    )


def solve(source, part):
    return align(source)[part - 1]
