from math import gcd


def solve(source, part2):
    grid = source.splitlines()
    assert grid and grid[0] and all(len(r) == len(grid[0]) for r in grid), 'ragged grid'
    h,w = len(grid),len(grid[0])
    groups = {}
    for y,row in enumerate(grid):
        for x,c in enumerate(row):
            if c != '.': groups.setdefault(c,[]).append((x,y))
    found = set()
    for points in groups.values():
        for a in points:
            for b in points:
                if a == b: continue
                dx,dy = b[0]-a[0],b[1]-a[1]
                if part2:
                    divisor = gcd(dx,dy)
                    dx,dy = dx//divisor,dy//divisor
                x,y = a if part2 else (a[0]-dx,a[1]-dy)
                while 0 <= x < w and 0 <= y < h:
                    found.add((x,y))
                    if not part2: break
                    x,y = x-dx,y-dy
    return len(found)

if __name__ == "__main__":
    assert solve('A....\n.....\n..A..\n.....\n....A\n', False) == 2
    assert solve('A....\n.....\n..A..\n.....\n....A\n', True) == 5
    from pathlib import Path
    print("Python:", solve(Path("../input.txt").read_text(), False))
