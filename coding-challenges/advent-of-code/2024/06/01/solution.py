def solve(source, part2):
    grid = source.splitlines()
    assert grid and grid[0] and all(len(r) == len(grid[0]) for r in grid), 'ragged grid'
    assert all(c in '.#^' for row in grid for c in row), 'invalid cell'
    h,w = len(grid),len(grid[0])
    starts = [(x,y) for y in range(h) for x in range(w) if grid[y][x] == '^']
    assert len(starts) == 1, 'expected one guard'
    start = starts[0]
    def walk(block=None):
        x,y = start
        direction, seen, visited = 0,set(),set()
        while 0 <= x < w and 0 <= y < h:
            state = (x,y,direction)
            if state in seen: return True,visited
            seen.add(state)
            visited.add((x,y))
            dx,dy = [(0,-1),(1,0),(0,1),(-1,0)][direction]
            nx,ny = x+dx,y+dy
            if (nx,ny) == block or (0 <= nx < w and 0 <= ny < h and grid[ny][nx] == '#'):
                direction = (direction+1)%4
            else: x,y = nx,ny
        return False,visited
    loop,visited = walk()
    if not part2: return len(visited)
    candidates = {(x,y) for y in range(h) for x in range(w) if grid[y][x] == '.'}
    return sum(walk(c)[0] if c in visited else loop for c in candidates)

if __name__ == "__main__":
    assert solve('......\n.#..#.\n.....#\n.^.#..\n#.....\n...#..\n', False) == 8
    assert solve('......\n.#..#.\n.....#\n.^.#..\n#.....\n...#..\n', True) == 2
    from pathlib import Path
    print("Python:", solve(Path("../input.txt").read_text(), False))
