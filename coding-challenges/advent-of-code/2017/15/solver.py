def judge(a, b, pairs, multiple_a, multiple_b):
    matches = 0
    for _ in range(pairs):
        a = a * 16807 % 2147483647
        while a % multiple_a:
            a = a * 16807 % 2147483647
        b = b * 48271 % 2147483647
        while b % multiple_b:
            b = b * 48271 % 2147483647
        matches += (a & 65535) == (b & 65535)
    return matches


def solve(source, part):
    lines = source.strip().splitlines()
    assert len(lines) == 2
    seeds = []
    for line, name in zip(lines, "AB"):
        prefix = f"Generator {name} starts with "
        assert line.startswith(prefix)
        seeds.append(int(line[len(prefix) :]))
    assert all(0 < n < 2147483647 for n in seeds)
    return judge(*seeds, 40000000, 1, 1) if part == 1 else judge(*seeds, 5000000, 4, 8)
