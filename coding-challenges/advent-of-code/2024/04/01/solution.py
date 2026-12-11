def solve(source, part2):
    grid = source.splitlines()
    assert grid and grid[0] and all(len(r) == len(grid[0]) for r in grid), 'ragged grid'
    h,w = len(grid),len(grid[0])
    def at(x,y): return grid[y][x] if 0 <= x < w and 0 <= y < h else '.'
    total = 0
    for y in range(h):
        for x in range(w):
            if part2:
                total += at(x,y) == 'A' and {at(x-1,y-1),at(x+1,y+1)} == {'M','S'} and {at(x+1,y-1),at(x-1,y+1)} == {'M','S'}
            else:
                total += sum(all(at(x+i*dx,y+i*dy) == c for i,c in enumerate('XMAS')) for dx in (-1,0,1) for dy in (-1,0,1) if dx or dy)
    return total

if __name__ == "__main__":
    assert solve('XMAS...\nMM.....\nA.A....\nS..S...\n....M.S\n.....A.\n....M.S\n', False) == 3
    assert solve('XMAS...\nMM.....\nA.A....\nS..S...\n....M.S\n.....A.\n....M.S\n', True) == 1
    from pathlib import Path
    print("Python:", solve(Path("../input.txt").read_text(), False))
