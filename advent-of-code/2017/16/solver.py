def dance(source, size, rounds):
    positions = list(range(size))
    labels = list(range(size))
    for move in source.strip().split(","):
        op, args = move[0], move[1:]
        if op == "s":
            amount = int(args)
            assert amount >= 0
            shift = amount % size
            positions = positions[-shift:] + positions[:-shift] if shift else positions
        elif op == "x":
            a, b = map(int, args.split("/"))
            assert 0 <= a < size and 0 <= b < size
            positions[a], positions[b] = positions[b], positions[a]
        elif op == "p":
            a, b = args.split("/")
            assert len(a) == len(b) == 1
            a, b = ord(a) - 97, ord(b) - 97
            assert 0 <= a < size and 0 <= b < size
            labels = [b if x == a else a if x == b else x for x in labels]
        else:
            raise ValueError("invalid dance move")

    def power(permutation, index):
        cycle, node = [index], permutation[index]
        while node != index:
            cycle.append(node)
            node = permutation[node]
        return cycle[rounds % len(cycle)]

    return "".join(chr(97 + power(labels, power(positions, i))) for i in range(size))


def solve(source, part):
    return dance(source, 16, 1 if part == 1 else 1000000000)
