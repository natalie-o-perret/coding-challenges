from pathlib import Path
import re


def solve(source, required=False):
    graph = {}
    for line in source.splitlines():
        if not line.strip():
            continue
        name, sep, outputs = line.partition(":")
        neighbours = outputs.split()
        if not sep or not re.fullmatch(r"[a-z]+", name) or name in graph:
            raise ValueError("invalid or duplicate device")
        if any(not re.fullmatch(r"[a-z]+", node) for node in neighbours):
            raise ValueError("invalid output")
        graph[name] = neighbours
    memo, visiting = {}, set()

    def paths(node, seen):
        seen |= (1 if node == "dac" else 2 if node == "fft" else 0)
        state = node, seen
        if node == "out":
            return int(not required or seen == 3)
        if state in memo:
            return memo[state]
        if state in visiting:
            raise ValueError("cyclic device graph")
        visiting.add(state)
        total = sum(paths(child, seen) for child in graph.get(node, []))
        visiting.remove(state)
        memo[state] = total
        return total

    return paths("svr" if required else "you", 0)


if __name__ == "__main__":
    assert solve("you: a b\na: out\nb: out\n") == 2
    assert solve("svr: dac\ndac: fft\nfft: out\n", True) == 1
    assert solve("svr: fft\nfft: dac\ndac: out\n", True) == 1
    assert solve("svr: fft\nfft: out\n", True) == 0
    print(f"Python: {solve(Path('../input.txt').read_text())}")
