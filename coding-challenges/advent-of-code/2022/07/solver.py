def solve(source, part):
    path, files, directories = [], {}, {()}
    for line in source.splitlines():
        words = line.split()
        if words[:2] == ["$", "cd"]:
            if words[2] == "/":
                path = []
            elif words[2] == "..":
                assert path
                path.pop()
            else:
                path.append(words[2])
            directories.add(tuple(path))
        elif words[:2] == ["$", "ls"]:
            pass
        elif words[0] == "dir":
            directories.add(tuple(path + [words[1]]))
        else:
            size = int(words[0])
            assert size >= 0
            files[tuple(path + [words[1]])] = size
    sizes = {d: 0 for d in directories}
    for path, size in files.items():
        for i in range(len(path)):
            sizes[path[:i]] += size
    if part == 1:
        return sum(n for n in sizes.values() if n <= 100000)
    required = max(0, sizes[()] - 40000000)
    return min(n for n in sizes.values() if n >= required)
