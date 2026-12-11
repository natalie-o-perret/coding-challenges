"""Native 2023 solvers shared by the two entrypoints for each day."""

from collections import Counter, defaultdict, deque
from fractions import Fraction
from functools import cache
from heapq import heappop, heappush
from itertools import combinations
from math import gcd, lcm, prod
import re


def numbers(text):
    return list(map(int, re.findall(r"-?\d+", text)))


def grid(text):
    rows = text.strip().splitlines()
    assert rows and rows[0] and len({len(row) for row in rows}) == 1, "ragged grid"
    return rows


def day01(text, part):
    words = ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine"]
    total = 0
    for line in text.splitlines():
        digits = []
        for i, char in enumerate(line):
            if char in "0123456789":
                digits.append(int(char))
            elif part == 2:
                digits.extend(n for n, word in enumerate(words) if n > 0 and line.startswith(word, i))
        assert digits, "line has no calibration digit"
        total += 10 * digits[0] + digits[-1]
    return total


def day02(text, part):
    total = 0
    for line in text.splitlines():
        label, draws = line.split(":")
        limits = {"red": 12, "green": 13, "blue": 14}
        maximum = dict.fromkeys(limits, 0)
        for draw in draws.split(";"):
            counts = dict.fromkeys(limits, 0)
            for item in draw.split(","):
                count, colour = item.split()
                assert colour in limits and int(count) >= 0
                counts[colour] += int(count)
            for colour in limits:
                maximum[colour] = max(maximum[colour], counts[colour])
        total += (int(label.split()[1]) if all(maximum[c] <= limits[c] for c in limits) else 0) if part == 1 else prod(maximum.values())
    return total


def day03(text, part):
    rows = grid(text)
    adjacent = defaultdict(list)
    total = 0
    for y, row in enumerate(rows):
        for match in re.finditer(r"\d+", row):
            value = int(match[0])
            symbols = {(x, yy) for yy in range(max(0, y - 1), min(len(rows), y + 2))
                       for x in range(max(0, match.start() - 1), min(len(row), match.end() + 1))
                       if rows[yy][x] not in ".0123456789"}
            if symbols:
                total += value
            for position in symbols:
                adjacent[position].append(value)
    return total if part == 1 else sum(prod(v) for (x, y), v in adjacent.items() if rows[y][x] == "*" and len(v) == 2)


def day04(text, part):
    lines = text.splitlines()
    copies = [1] * len(lines)
    total = 0
    for i, line in enumerate(lines):
        left, right = line.split(":")[1].split("|")
        count = len(set(numbers(left)) & set(numbers(right)))
        total += 2 ** (count - 1) if count else 0
        for j in range(i + 1, min(len(lines), i + count + 1)):
            copies[j] += copies[i]
    return total if part == 1 else sum(copies)


def day05(text, part):
    blocks = text.strip().split("\n\n")
    seeds = numbers(blocks[0])
    if part == 1:
        intervals = [(s, s + 1) for s in seeds]
    else:
        assert len(seeds) % 2 == 0
        intervals = [(s, s + length) for s, length in zip(seeds[::2], seeds[1::2]) if length > 0]
    for block in blocks[1:]:
        rules = [numbers(line) for line in block.splitlines()[1:]]
        result = []
        for lo, hi in intervals:
            pending = [(lo, hi)]
            for dest, source, length in rules:
                rest = []
                for a, b in pending:
                    x, y = max(a, source), min(b, source + length)
                    if x < y:
                        result.append((x + dest - source, y + dest - source))
                        if a < x:
                            rest.append((a, x))
                        if y < b:
                            rest.append((y, b))
                    else:
                        rest.append((a, b))
                pending = rest
            result.extend(pending)
        intervals = result
    return min(a for a, _ in intervals)


def race(time, distance):
    lo, hi = 0, time // 2 + 1
    while lo < hi:
        mid = (lo + hi) // 2
        if mid * (time - mid) > distance:
            hi = mid
        else:
            lo = mid + 1
    return max(0, time - 2 * lo + 1)


def day06(text, part):
    lines = text.splitlines()
    values = [numbers(line) if part == 1 else [int("".join(re.findall(r"\d+", line)))] for line in lines]
    assert len(values) == 2 and len(values[0]) == len(values[1])
    return prod(race(t, d) for t, d in zip(*values))


def day07(text, part):
    order = "J23456789TQKA" if part == 2 else "23456789TJQKA"
    hands = []
    for line in text.splitlines():
        hand, bid = line.split()
        assert len(hand) == 5 and all(c in order for c in hand)
        counts = Counter(hand)
        jokers = counts.pop("J", 0) if part == 2 else 0
        groups = sorted(counts.values(), reverse=True) or [0]
        groups[0] += jokers
        hands.append(((groups, [order.index(c) for c in hand]), int(bid)))
    hands.sort(key=lambda h: h[0])
    return sum(i * bid for i, (_, bid) in enumerate(hands, 1))


def crt(a, m, b, n):
    g = gcd(m, n)
    if (b - a) % g:
        return None
    q = n // g
    k = (b - a) // g * pow(m // g, -1, q) % q if q > 1 else 0
    return (a + m * k) % lcm(m, n), lcm(m, n)


def day08(text, part):
    lines = text.strip().splitlines()
    steps = lines[0]
    assert steps and set(steps) <= {"L", "R"}
    graph = {}
    for line in lines[1:]:
        if line.strip():
            a, b, c = re.findall(r"[A-Za-z0-9]+", line)
            graph[a] = (b, c)
    starts = ["AAA"] if part == 1 else [v for v in graph if v.endswith("A")]
    cycles = []
    for start in starts:
        seen, hits = {}, set()
        node, t = start, 0
        while (node, t % len(steps)) not in seen:
            seen[node, t % len(steps)] = t
            if node == "ZZZ" if part == 1 else node.endswith("Z"):
                hits.add(t)
            node = graph[node][steps[t % len(steps)] == "R"]
            t += 1
        mu = seen[node, t % len(steps)]
        cycles.append((mu, t - mu, hits))
    assert cycles, "no starts"
    threshold = max(mu for mu, _, _ in cycles)
    for t in range(threshold):
        if all(t in hits if t < mu else any(h >= mu and (t - h) % period == 0 for h in hits) for mu, period, hits in cycles):
            return t
    candidates = {(0, 1)}
    for mu, period, hits in cycles:
        candidates = {c for a, m in candidates for h in hits if h >= mu for c in [crt(a, m, h % period, period)] if c is not None}
    assert candidates, "destination unreachable"
    return min(a + max(0, (threshold - a + m - 1) // m) * m for a, m in candidates)


def day09(text, part):
    total = 0
    for line in text.splitlines():
        row = numbers(line)
        assert row
        if part == 2:
            row.reverse()
        while row:
            total += row[-1]
            row = [b - a for a, b in zip(row, row[1:])]
    return total


DIRECTIONS = [(1, 0), (0, 1), (-1, 0), (0, -1)]


def day10(text, part):
    rows = grid(text)
    pipes = {"|": (1, 3), "-": (0, 2), "L": (0, 3), "J": (2, 3), "7": (1, 2), "F": (0, 1)}
    starts = [(x, y) for y, row in enumerate(rows) for x, c in enumerate(row) if c == "S"]
    assert len(starts) == 1
    start = starts[0]
    connections = []
    for d, (dx, dy) in enumerate(DIRECTIONS):
        x, y = start[0] + dx, start[1] + dy
        if 0 <= y < len(rows) and 0 <= x < len(rows[0]) and (d + 2) % 4 in pipes.get(rows[y][x], ()):
            connections.append(d)
    assert len(connections) == 2, "invalid start pipe"
    path, current, previous = [start], start, None
    while True:
        exits = connections if current == start else pipes[rows[current[1]][current[0]]]
        neighbours = [(current[0] + DIRECTIONS[d][0], current[1] + DIRECTIONS[d][1]) for d in exits]
        nxt = next(p for p in neighbours if p != previous)
        if nxt == start:
            break
        assert nxt not in path, "pipe does not close at start"
        previous, current = current, nxt
        path.append(current)
    if part == 1:
        return len(path) // 2
    area2 = abs(sum(x * yy - xx * y for (x, y), (xx, yy) in zip(path, path[1:] + path[:1])))
    return (area2 - len(path) + 2) // 2


def day11(text, part):
    rows = grid(text)
    empty_y = [y for y, row in enumerate(rows) if "#" not in row]
    empty_x = [x for x in range(len(rows[0])) if all(row[x] != "#" for row in rows)]
    scale = 2 if part == 1 else 1_000_000
    galaxies = [(x + (scale - 1) * sum(e < x for e in empty_x), y + (scale - 1) * sum(e < y for e in empty_y))
                for y, row in enumerate(rows) for x, c in enumerate(row) if c == "#"]
    return sum(abs(x - xx) + abs(y - yy) for (x, y), (xx, yy) in combinations(galaxies, 2))


def spring_count(pattern, groups):
    @cache
    def visit(i, j, run):
        if i == len(pattern):
            return int((j == len(groups) and run == 0) or (j == len(groups) - 1 and run == groups[j]))
        total = 0
        if pattern[i] in ".?":
            if run == 0:
                total += visit(i + 1, j, 0)
            elif j < len(groups) and run == groups[j]:
                total += visit(i + 1, j + 1, 0)
        if pattern[i] in "#?" and j < len(groups) and run < groups[j]:
            total += visit(i + 1, j, run + 1)
        return total
    return visit(0, 0, 0)


def day12(text, part):
    total = 0
    for line in text.splitlines():
        pattern, raw = line.split()
        assert set(pattern) <= set(".#?")
        groups = tuple(numbers(raw))
        assert all(g > 0 for g in groups)
        n = 1 if part == 1 else 5
        total += spring_count("?".join([pattern] * n), groups * n)
    return total


def day13(text, part):
    total = 0
    for block in text.strip().split("\n\n"):
        rows = grid(block)
        wanted = part - 1
        found = []
        for data, factor in [(rows, 100), (list(zip(*rows)), 1)]:
            for split in range(1, len(data)):
                wrong = sum(a != b for left, right in zip(reversed(data[:split]), data[split:]) for a, b in zip(left, right))
                if wrong == wanted:
                    found.append(factor * split)
        assert len(found) == 1, "ambiguous reflection"
        total += found[0]
    return total


def tilt(rows, direction):
    h, w = len(rows), len(rows[0])
    dx, dy = DIRECTIONS[direction]
    for y in (range(h - 1, -1, -1) if dy > 0 else range(h)):
        for x in (range(w - 1, -1, -1) if dx > 0 else range(w)):
            if rows[y][x] == "O":
                xx, yy = x, y
                while 0 <= xx + dx < w and 0 <= yy + dy < h and rows[yy + dy][xx + dx] == ".":
                    xx, yy = xx + dx, yy + dy
                rows[y][x], rows[yy][xx] = ".", "O"


def day14(text, part):
    rows = list(map(list, grid(text)))
    if part == 1:
        tilt(rows, 3)
    else:
        seen, t = {}, 0
        while t < 1_000_000_000:
            state = tuple(map(tuple, rows))
            if state in seen:
                skip = (1_000_000_000 - t) // (t - seen[state])
                if skip:
                    t += skip * (t - seen[state])
                    continue
            seen[state] = t
            for d in (3, 2, 1, 0):
                tilt(rows, d)
            t += 1
    return sum((len(rows) - y) * row.count("O") for y, row in enumerate(rows))


def holiday_hash(text):
    value = 0
    for c in text:
        value = (value + ord(c)) * 17 % 256
    return value


def day15(text, part):
    instructions = text.strip().split(",")
    if part == 1:
        return sum(map(holiday_hash, instructions))
    boxes = [dict() for _ in range(256)]
    for instruction in instructions:
        match = re.fullmatch(r"([a-z]+)(-|=\d+)", instruction)
        assert match, "invalid lens instruction"
        label, operation = match.groups()
        box = boxes[holiday_hash(label)]
        if operation == "-":
            box.pop(label, None)
        else:
            box[label] = int(operation[1:])
    return sum(i * j * focal for i, box in enumerate(boxes, 1) for j, focal in enumerate(box.values(), 1))


def beam(rows, start):
    pending, seen = [start], set()
    while pending:
        x, y, d = pending.pop()
        if not (0 <= y < len(rows) and 0 <= x < len(rows[0])) or (x, y, d) in seen:
            continue
        seen.add((x, y, d))
        c = rows[y][x]
        assert c in ".|-/\\"
        exits = [(3 - d) % 4] if c == "/" else [d ^ 1] if c == "\\" else [1, 3] if c == "|" and d % 2 == 0 else [0, 2] if c == "-" and d % 2 else [d]
        for direction in exits:
            dx, dy = DIRECTIONS[direction]
            pending.append((x + dx, y + dy, direction))
    return len({(x, y) for x, y, _ in seen})


def day16(text, part):
    rows = grid(text)
    starts = [(0, 0, 0)] if part == 1 else ([(x, 0, 1) for x in range(len(rows[0]))] + [(x, len(rows) - 1, 3) for x in range(len(rows[0]))]
                                                        + [(0, y, 0) for y in range(len(rows))] + [(len(rows[0]) - 1, y, 2) for y in range(len(rows))])
    return max(beam(rows, start) for start in starts)


def day17(text, part):
    rows = grid(text)
    assert all(c in "0123456789" for row in rows for c in row)
    minimum, maximum = (1, 3) if part == 1 else (4, 10)
    queue, best = [(0, 0, 0, -1, 0)], {}
    while queue:
        cost, x, y, d, run = heappop(queue)
        if cost != best.get((x, y, d, run), 0 if d == -1 else None):
            continue
        if (x, y) == (len(rows[0]) - 1, len(rows) - 1) and (d == -1 or run >= minimum):
            return cost
        for nd, (dx, dy) in enumerate(DIRECTIONS):
            if d >= 0 and (nd == (d + 2) % 4 or (nd != d and run < minimum)):
                continue
            nr = run + 1 if nd == d else 1
            xx, yy = x + dx, y + dy
            if nr > maximum or not (0 <= yy < len(rows) and 0 <= xx < len(rows[0])):
                continue
            nc = cost + int(rows[yy][xx])
            key = xx, yy, nd, nr
            if nc < best.get(key, 10 ** 30):
                best[key] = nc
                heappush(queue, (nc, *key))
    raise ValueError("no legal crucible path")


def day18(text, part):
    x = y = area = boundary = 0
    for line in text.splitlines():
        direction, raw, colour = line.split()
        if part == 2:
            assert re.fullmatch(r"\(#[0-9a-f]{6}\)", colour)
            distance, d = int(colour[2:7], 16), int(colour[7])
            assert d in range(4)
        else:
            distance, d = int(raw), "RDLU".index(direction)
        assert distance >= 0
        dx, dy = DIRECTIONS[d]
        xx, yy = x + dx * distance, y + dy * distance
        area += x * yy - y * xx
        boundary += distance
        x, y = xx, yy
    assert (x, y) == (0, 0), "trench is not closed"
    return (abs(area) + boundary) // 2 + 1


def workflows(text):
    first, second = text.strip().split("\n\n")
    rules = {}
    for line in first.splitlines():
        name, body = line[:-1].split("{")
        entries = []
        for raw in body.split(","):
            if ":" in raw:
                condition, dest = raw.split(":")
                assert re.fullmatch(r"[xmas][<>]\d+", condition)
                entries.append(("xmas".index(condition[0]), condition[1], int(condition[2:]), dest))
            else:
                entries.append((-1, "", 0, raw))
        assert entries[-1][0] == -1
        rules[name] = entries
    parts = []
    for line in second.splitlines():
        values = {k: int(v) for k, v in re.findall(r"([xmas])=(\d+)", line)}
        assert set(values) == set("xmas")
        parts.append(tuple(values[k] for k in "xmas"))
    return rules, parts


def day19(text, part):
    rules, parts = workflows(text)
    if part == 1:
        total = 0
        for values in parts:
            node, seen = "in", set()
            while node not in ("A", "R") and node not in seen:
                seen.add(node)
                for i, op, n, dest in rules[node]:
                    if i < 0 or (values[i] < n if op == "<" else values[i] > n):
                        node = dest
                        break
            if node == "A":
                total += sum(values)
        return total
    active = set()

    @cache
    def count(node, bounds):
        if node == "R":
            return 0
        if node == "A":
            return prod(hi - lo for lo, hi in bounds)
        key = node, bounds
        if key in active:
            return 0  # Repeated unchanged ranges never terminate and are not accepted.
        active.add(key)
        total, remaining = 0, list(bounds)
        for i, op, n, dest in rules[node]:
            if i < 0:
                total += count(dest, tuple(remaining))
                break
            lo, hi = remaining[i]
            yes = (lo, min(hi, n)) if op == "<" else (max(lo, n + 1), hi)
            no = (max(lo, n), hi) if op == "<" else (lo, min(hi, n + 1))
            if yes[0] < yes[1]:
                branch = remaining.copy()
                branch[i] = yes
                total += count(dest, tuple(branch))
            if no[0] >= no[1]:
                break
            remaining[i] = no
        active.remove(key)
        return total
    return count("in", ((1, 4001),) * 4)


def modules(text):
    result = {}
    for line in text.splitlines():
        source, destinations = line.split(" -> ")
        kind = source[0] if source[0] in "%&" else "b"
        name = source[1:] if kind != "b" else source
        assert name not in result
        result[name] = kind, destinations.split(", ")
    assert "broadcaster" in result
    return result


def pulse_state(network):
    flips = {name: False for name, (kind, _) in network.items() if kind == "%"}
    memory = {name: {source: False for source, (_, destinations) in network.items() if name in destinations}
              for name, (kind, _) in network.items() if kind == "&"}
    return flips, memory


def state_key(flips, memory):
    return tuple(sorted(flips.items())), tuple((name, tuple(sorted(values.items()))) for name, values in sorted(memory.items()))


def press(network, flips, memory, allowed=None, gate=None):
    pending = deque([("button", "broadcaster", False, ())])
    counts, events, low_rx = [0, 0], [], False
    while pending:
        source, name, high, path = pending.popleft()
        counts[high] += 1
        low_rx |= name == "rx" and not high
        if name == gate:
            events.append(((len(path), path), high))
            continue
        if name not in network or (allowed is not None and name not in allowed and name != "broadcaster"):
            continue
        kind, destinations = network[name]
        if kind == "%":
            if high:
                continue
            flips[name] = not flips[name]
            high = flips[name]
        elif kind == "&":
            memory[name][source] = high
            high = not all(memory[name].values())
        for index, dest in enumerate(destinations):
            if allowed is None or dest in allowed or dest == gate:
                pending.append((name, dest, high, (*path, index)))
    return counts, events, low_rx


def pulse_branches(network):
    parents = [name for name, (_, dest) in network.items() if "rx" in dest]
    if len(parents) != 1 or network[parents[0]][0] != "&":
        return None
    gate = parents[0]
    sources = [name for name, (_, dest) in network.items() if gate in dest]
    ancestors, used = [], set()
    for source in sources:
        branch, pending = set(), [source]
        while pending:
            node = pending.pop()
            if node in branch or node == "broadcaster":
                continue
            if node == gate:
                return None
            branch.add(node)
            pending.extend(name for name, (_, destinations) in network.items() if node in destinations)
        if branch & used:
            return None
        used |= branch
        ancestors.append(branch)
    if not sources or "broadcaster" in sources or any("broadcaster" in dest for _, dest in network.values()):
        return None
    cycles = []
    for source, branch in zip(sources, ancestors):
        flips, memory = pulse_state(network)
        seen, rows, last = {}, [], False
        while (state_key(flips, memory), last) not in seen:
            seen[state_key(flips, memory), last] = len(rows)
            _, events, _ = press(network, flips, memory, branch, gate)
            rows.append((last, events))
            if events:
                last = events[-1][1]
        mu = seen[state_key(flips, memory), last]
        cycles.append((mu, len(rows) - mu, rows))
    return cycles


def day20(text, part):
    network = modules(text)
    flips, memory = pulse_state(network)
    if part == 1:
        counts = [0, 0]
        for _ in range(1000):
            result, _, _ = press(network, flips, memory)
            counts = [a + b for a, b in zip(counts, result)]
        return prod(counts)
    cycles = pulse_branches(network)
    if cycles is not None:
        threshold = max(mu for mu, _, _ in cycles) + 1
        for t in range(1, threshold):
            if press(network, flips, memory)[2]:
                return t
        keys = {key for mu, _, rows in cycles for _, events in rows[mu:] for key, high in events if high}
        answer = None
        for key in keys:
            allowed = []
            for mu, period, rows in cycles:
                residues, triggers = set(), set()
                for i in range(mu, mu + period):
                    last, events = rows[i]
                    for order, high in events:
                        if order <= key:
                            last = high
                        if order == key and high:
                            triggers.add((i + 1) % period)
                    if last:
                        residues.add((i + 1) % period)
                allowed.append((period, residues, triggers))
            for pivot in range(len(cycles)):
                candidates = {(0, 1)}
                for i, (period, residues, triggers) in enumerate(allowed):
                    candidates = {c for a, m in candidates for b in (residues & triggers if i == pivot else residues)
                                  for c in [crt(a, m, b, period)] if c is not None}
                for a, m in candidates:
                    t = a + max(0, (threshold - a + m - 1) // m) * m
                    answer = t if answer is None else min(answer, t)
        if answer is None:
            raise ValueError("rx never receives low")
        return answer
    seen, t = set(), 0
    while state_key(flips, memory) not in seen:
        seen.add(state_key(flips, memory))
        t += 1
        if press(network, flips, memory)[2]:
            return t
    raise ValueError("rx never receives low")


def garden_distances(rows, radius):
    n = len(rows)
    start = next((x, y) for y, row in enumerate(rows) for x, c in enumerate(row) if c == "S")
    distances, queue = {start: 0}, deque([start])
    while queue:
        x, y = queue.popleft()
        for dx, dy in DIRECTIONS:
            xx, yy = x + dx, y + dy
            if -radius * n <= xx < (radius + 1) * n and -radius * n <= yy < (radius + 1) * n and rows[yy % n][xx % n] != "#" and (xx, yy) not in distances:
                distances[xx, yy] = distances[x, y] + 1
                queue.append((xx, yy))
    return distances, start


def garden_walk(rows, start, steps, infinite):
    def neighbours(p):
        x, y = p
        return [(x + dx, y + dy) for dx, dy in DIRECTIONS
                if (infinite or (0 <= x + dx < len(rows[0]) and 0 <= y + dy < len(rows)))
                and rows[(y + dy) % len(rows)][(x + dx) % len(rows[0])] != "#"]
    if steps > 0 and not neighbours(start):
        return 0
    distances, queue = {start: 0}, deque([start])
    total = 0
    while queue:
        p = queue.popleft()
        d = distances[p]
        total += d % 2 == steps % 2
        if d < steps:
            for q in neighbours(p):
                if q not in distances:
                    distances[q] = d + 1
                    queue.append(q)
    return total


def garden(text, steps, infinite):
    rows = grid(text)
    starts = [(x, y) for y, row in enumerate(rows) for x, c in enumerate(row) if c == "S"]
    assert len(starts) == 1 and all(c in ".#S" for row in rows for c in row)
    if infinite and steps > 0 and all(rows[(starts[0][1] + dy) % len(rows)][(starts[0][0] + dx) % len(rows[0])] == "#" for dx, dy in DIRECTIONS):
        return 0
    if not infinite or steps <= 200 or len(rows) != len(rows[0]):
        return garden_walk(rows, starts[0], steps, infinite)
    n = len(rows)
    assert n == len(rows[0]), "large garden needs a square periodic tile"
    for k in range(1, 5):
        distances, start = garden_distances(rows, k + 2)

        def label(x, y):
            tx, xx = divmod(x, n)
            ty, yy = divmod(y, n)
            cx, cy = max(-k, min(k, tx)), max(-k, min(k, ty))
            base = distances.get((cx * n + xx, cy * n + yy))
            return None if base is None else base + n * (abs(tx - cx) + abs(ty - cy))

        valid = True
        # A global Lipschitz label with a descending neighbour proves exact distances.
        for ty in range(-k - 1, k + 2):
            for tx in range(-k - 1, k + 2):
                for yy, row in enumerate(rows):
                    for xx, c in enumerate(row):
                        if c == "#":
                            continue
                        x, y = tx * n + xx, ty * n + yy
                        d = label(x, y)
                        neighbours = [label(x + dx, y + dy) for dx, dy in DIRECTIONS if rows[(y + dy) % n][(x + dx) % n] != "#"]
                        if d is None:
                            valid &= all(v is None for v in neighbours)
                        else:
                            valid &= all(v is not None and abs(v - d) <= 1 for v in neighbours)
                            valid &= ((x, y) == start and d == 0) or (d > 0 and d - 1 in neighbours)
        if not valid:
            continue
        total = 0
        for ty in range(-k, k + 1):
            for tx in range(-k, k + 1):
                dimensions = int(abs(tx) == k) + int(abs(ty) == k)
                for y in range(n):
                    for x in range(n):
                        d = distances.get((tx * n + x, ty * n + y))
                        if d is None or d > steps:
                            continue
                        if dimensions == 0:
                            total += (steps - d) % 2 == 0
                            continue
                        limit = (steps - d) // n
                        if n % 2 == 0:
                            if (steps - d) % 2:
                                continue
                            count, first, stride = limit + 1, 0, 1
                        else:
                            first, stride = (steps - d) % 2, 2
                            count = max(0, (limit - first) // 2 + 1)
                        total += count if dimensions == 1 else count * (first + 1) + stride * count * (count - 1) // 2
        return total
    return garden_walk(rows, starts[0], steps, infinite)


def day21(text, part):
    return garden(text, 64 if part == 1 else 26_501_365, part == 2)


def day22(text, part):
    bricks = []
    for line in text.splitlines():
        values = numbers(line)
        assert len(values) == 6
        x, y, z, xx, yy, zz = values
        assert x <= xx and y <= yy and 1 <= z <= zz
        bricks.append((z, x, y, xx, yy, zz))
    bricks.sort()
    top, parents, children = {}, [], defaultdict(set)
    for i, (z, x, y, xx, yy, zz) in enumerate(bricks):
        cells = [(a, b) for a in range(x, xx + 1) for b in range(y, yy + 1)]
        height = max((top.get(cell, (0, -1))[0] for cell in cells), default=0)
        supports = {top[cell][1] for cell in cells if cell in top and top[cell][0] == height}
        parents.append(supports)
        for p in supports:
            children[p].add(i)
        for cell in cells:
            top[cell] = height + zz - z + 1, i
    if part == 1:
        return sum(all(len(parents[c]) > 1 for c in children[i]) for i in range(len(bricks)))
    total = 0
    for i in range(len(bricks)):
        fallen, pending = {i}, deque(children[i])
        while pending:
            b = pending.popleft()
            if b not in fallen and parents[b] <= fallen:
                fallen.add(b)
                pending.extend(children[b])
        total += len(fallen) - 1
    return total


def day23(text, part):
    rows = grid(text)
    h, w = len(rows), len(rows[0])
    start = (rows[0].index("."), 0)
    end = (rows[-1].index("."), h - 1)
    cells = {(x, y) for y, row in enumerate(rows) for x, c in enumerate(row) if c != "#"}

    def neighbours(p, slopes):
        x, y = p
        ds = [">v<^".index(rows[y][x])] if slopes and rows[y][x] in ">v<^" else range(4)
        return [(x + DIRECTIONS[d][0], y + DIRECTIONS[d][1]) for d in ds if (x + DIRECTIONS[d][0], y + DIRECTIONS[d][1]) in cells]

    nodes = {p for p in cells if len(neighbours(p, False)) != 2} | {start, end}
    graph = defaultdict(list)
    for node in nodes:
        for nxt in neighbours(node, part == 1):
            previous, current, distance, seen = node, nxt, 1, {node}
            while current not in nodes:
                if current in seen:
                    break
                seen.add(current)
                exits = [p for p in neighbours(current, part == 1) if p != previous]
                if len(exits) != 1:
                    break
                previous, current = current, exits[0]
                distance += 1
            if current in nodes and current != node:
                graph[node].append((current, distance))

    def longest(node, visited):
        if node == end:
            return 0
        return max((distance + tail for nxt, distance in graph[node] if nxt not in visited
                    for tail in [longest(nxt, visited | {nxt})] if tail >= 0), default=-1)
    answer = longest(start, {start})
    assert answer >= 0, "no hiking route"
    return answer


def cross(a, b):
    return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


def hailstones(text):
    stones = [numbers(line) for line in text.splitlines()]
    assert stones and all(len(stone) == 6 for stone in stones)
    return [(v[:3], v[3:]) for v in stones]


def intersections(text, lo, hi):
    total = 0
    for (p, v), (q, w) in combinations(hailstones(text), 2):
        det = v[0] * w[1] - v[1] * w[0]
        if det == 0:
            continue
        dx, dy = q[0] - p[0], q[1] - p[1]
        t = Fraction(dx * w[1] - dy * w[0], det)
        u = Fraction(dx * v[1] - dy * v[0], det)
        if t >= 0 and u >= 0 and all(lo <= p[i] + t * v[i] <= hi for i in range(2)):
            total += 1
    return total


def rock(text):
    stones = hailstones(text)
    basis = {}
    p, v = stones[0]
    for q, w in stones[1:]:
        dv, dp = [a - b for a, b in zip(v, w)], [a - b for a, b in zip(p, q)]
        rhs = [a - b for a, b in zip(cross(p, v), cross(q, w))]
        columns = [cross([int(i == j) for i in range(3)], dv) for j in range(3)] + [cross(dp, [int(i == j) for i in range(3)]) for j in range(3)]
        for component in range(3):
            row = list(map(Fraction, [col[component] for col in columns] + [rhs[component]]))
            for pivot, known in sorted(basis.items()):
                factor = row[pivot]
                row = [a - factor * b for a, b in zip(row, known)]
            pivot = next((i for i in range(6) if row[i]), None)
            if pivot is None:
                assert row[6] == 0, "inconsistent hailstones"
                continue
            factor = row[pivot]
            basis[pivot] = [a / factor for a in row]
    assert len(basis) == 6, "rock is not uniquely determined"
    answer = [Fraction(0)] * 6
    for pivot in reversed(range(6)):
        answer[pivot] = basis[pivot][6] - sum(basis[pivot][j] * answer[j] for j in range(pivot + 1, 6))
    for p, v in stones:
        times = [(answer[i] - p[i]) / (v[i] - answer[i + 3]) for i in range(3) if v[i] != answer[i + 3]]
        t = times[0] if times else Fraction(0)
        assert t >= 0 and all(answer[i] + t * answer[i + 3] == p[i] + t * v[i] for i in range(3)), "rock misses hailstone"
    total = sum(answer[:3])
    assert total.denominator == 1, "non-integral rock position sum"
    return int(total)


def day24(text, part):
    return intersections(text, 200_000_000_000_000, 400_000_000_000_000) if part == 1 else rock(text)


def day25(text, part):
    assert part == 1
    edges = set()
    for line in text.splitlines():
        left, right = line.split(":")
        edges.update(tuple(sorted((left, v))) for v in right.split() if v != left)
    nodes = sorted({v for edge in edges for v in edge})
    assert len(nodes) > 1
    graph = {v: Counter() for v in nodes}
    for a, b in edges:
        graph[a][b] += 1
        graph[b][a] += 1
    groups = {v: {v} for v in nodes}
    best, answer = float("inf"), 0
    while len(graph) > 1:
        weights, used, previous = Counter(), set(), None
        for i in range(len(graph)):
            selected = max((v for v in graph if v not in used), key=lambda v: weights[v])
            used.add(selected)
            if i == len(graph) - 1:
                if weights[selected] < best:
                    best = weights[selected]
                    answer = len(groups[selected]) * (len(nodes) - len(groups[selected]))
                for v, weight in list(graph[selected].items()):
                    if v != previous:
                        graph[previous][v] += weight
                        graph[v][previous] += weight
                    del graph[v][selected]
                groups[previous] |= groups.pop(selected)
                del graph[selected]
                break
            previous = selected
            for v, weight in graph[selected].items():
                if v not in used:
                    weights[v] += weight
    return answer


def solve(day, part, text):
    assert 1 <= day <= 25 and part in (1, 2) and (day, part) != (25, 2)
    return globals()[f"day{day:02}"](text.replace("\r\n", "\n").strip("\n"), part)


def check(day, part):
    import json
    from pathlib import Path
    fixtures = json.loads((Path(__file__).parent.parent / "examples.json").read_text())
    fixture = next(f for f in fixtures if f["day"] == day)
    assert str(solve(day, part, fixture["input"])) == str(fixture["answers"][part - 1])
    if day == 21:
        assert garden("S.#\n#..\n.#.", 201, True) == 202
        assert garden("###\n#S#\n###", 202, True) == 0


def main(day, part):
    from pathlib import Path
    check(day, part)
    print(f"Python: {solve(day, part, Path('../input.txt').read_text())}")
