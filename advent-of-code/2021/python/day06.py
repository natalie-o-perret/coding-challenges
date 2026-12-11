def population(source, days):
    counts = [0] * 9
    for value in source.strip().split(","):
        timer = int(value)
        if not 0 <= timer <= 8:
            raise ValueError("timer outside 0..8")
        counts[timer] += 1
    for _ in range(days):
        born = counts.pop(0)
        counts.append(born)
        counts[6] += born
    return sum(counts)


def solve(source, part):
    return population(source, 80 if part == 1 else 256)
