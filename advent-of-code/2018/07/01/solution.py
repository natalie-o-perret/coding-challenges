import re


def solve(source, workers=1, base=0):
    if workers < 1 or base < 0:
        raise ValueError("Invalid worker configuration")
    edges = {}
    for line in source.splitlines():
        match = re.fullmatch(
            r"Step ([A-Z]) must be finished before step ([A-Z]) can begin\.", line
        )
        if not match:
            raise ValueError("Invalid dependency")
        a, b = match.groups()
        edges.setdefault(a, set())
        edges.setdefault(b, set()).add(a)
    done, active, order, time = set(), {}, "", 0
    while len(done) < len(edges):
        ready = sorted(
            n
            for n, deps in edges.items()
            if n not in done and n not in active and deps <= done
        )
        for n in ready[: workers - len(active)]:
            active[n] = time + base + ord(n) - 64
        if not active:
            raise ValueError("Dependency cycle")
        time = min(active.values())
        finished = sorted(n for n, end in active.items() if end == time)
        for n in finished:
            del active[n]
            done.add(n)
            order += n
    return order, time


SAMPLE = "\n".join(
    f"Step {a} must be finished before step {b} can begin."
    for a, b in ["CA", "CF", "AB", "AD", "BE", "DE", "FE"]
)
assert solve(SAMPLE)[0] == "CABDFE"
assert solve(SAMPLE, 2, 0)[1] == 15
SIMULTANEOUS = "\n".join(
    f"Step {a} must be finished before step {b} can begin."
    for a, b in ["AD", "BC", "DE", "CE"]
)
assert solve(SIMULTANEOUS, 2, 0)[1] == 10
assert solve(SIMULTANEOUS, 5, 60)[1] == 190
assert solve("Step A must be finished before step B can begin.", 5, 60)[1] == 123
try:
    solve("Step A must be finished before step A can begin.")
    raise AssertionError("Cycle accepted")
except ValueError:
    pass
if __name__ == "__main__":
    with open("../input.txt") as file:
        print("Python:", solve(file.read())[0])
