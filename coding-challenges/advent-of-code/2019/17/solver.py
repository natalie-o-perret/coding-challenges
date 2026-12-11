import sys

sys.path.insert(0, "../..")
import intcode

DIRECTIONS = [(0, -1), (1, 0), (0, 1), (-1, 0)]


def camera(program):
    values = intcode.execute(program, [])
    if any(v < 0 or v > 127 for v in values):
        raise ValueError("Invalid camera output")
    return parse_map("".join(map(chr, values)))


def parse_map(text):
    rows = text.rstrip("\n").splitlines()
    if not rows or not rows[0] or any(len(row) != len(rows[0]) for row in rows):
        raise ValueError("Invalid map shape")
    scaffold, robot = set(), []
    for y, row in enumerate(rows):
        for x, tile in enumerate(row):
            if tile not in ".#^>v<":
                raise ValueError("Invalid map tile")
            if tile != ".":
                scaffold.add((x, y))
            if tile in "^>v<":
                robot.append(((x, y), "^>v<".index(tile)))
    if len(robot) != 1:
        raise ValueError("Expected one robot")
    return scaffold, *robot[0]


def alignment(scaffold):
    return sum(
        x * y
        for x, y in scaffold
        if all((x + dx, y + dy) in scaffold for dx, dy in DIRECTIONS)
    )


def apply(scaffold, p, d, visited, tokens):
    visited = set(visited)
    for token in tokens:
        if token in ("L", "R"):
            d = (d + (1 if token == "R" else 3)) % 4
            continue
        if not token.isdecimal() or int(token) <= 0:
            return None
        dx, dy = DIRECTIONS[d]
        for _ in range(int(token)):
            p = p[0] + dx, p[1] + dy
            if p not in scaffold:
                return None
            visited.add(p)
    return p, d, visited


def candidates(scaffold, p, d, visited, tokens=()):
    result = []
    for turn, change in [("L", 3), ("R", 1)]:
        direction = (d + change) % 4
        dx, dy = DIRECTIONS[direction]
        q, covered, count = p, set(visited), 0
        while (q[0] + dx, q[1] + dy) in scaffold:
            q, count = (q[0] + dx, q[1] + dy), count + 1
            covered.add(q)
            following = tokens + (turn, str(count))
            if len(",".join(following)) > 20:
                break
            turnable = any(
                (
                    q[0] + DIRECTIONS[(direction + t) % 4][0],
                    q[1] + DIRECTIONS[(direction + t) % 4][1],
                )
                in scaffold
                for t in (1, 3)
            )
            if turnable or covered == scaffold:
                result.append((following, q, direction, set(covered)))
                result.extend(candidates(scaffold, q, direction, covered, following))
    return result


def generic_candidates(scaffold, p, d, visited, tokens=()):
    result, actions = [], []
    last = tokens[-1] if tokens else ""
    # These adjacent-action normalisations preserve pose and coverage in every call.
    if last != "R" and tokens[-2:] != ("L", "L"):
        actions.append(("L", p, (d + 3) % 4, visited))
    if last not in ("L", "R"):
        actions.append(("R", p, (d + 1) % 4, visited))
    if not tokens or last in ("L", "R"):
        q, covered, count = p, set(visited), 0
        dx, dy = DIRECTIONS[d]
        while (q[0] + dx, q[1] + dy) in scaffold:
            q, count = (q[0] + dx, q[1] + dy), count + 1
            covered.add(q)
            actions.append((str(count), q, d, set(covered)))
    for token, q, heading, covered in actions:
        following = tokens + (token,)
        if len(",".join(following)) > 20:
            continue
        candidate = following, q, heading, covered
        if covered == scaffold:
            return [candidate]
        result.append(candidate)
        children = generic_candidates(scaffold, q, heading, covered, following)
        complete = next((c for c in children if c[3] == scaffold), None)
        if complete is not None:
            return [complete]
        result.extend(children)
    return result


def plan(scaffold, start, direction):
    def search(p, d, visited, routines, main, generic):
        if visited == scaffold and routines:
            return main, routines + (routines[0],) * (3 - len(routines))
        if len(main) >= 10:
            return None
        for index, routine in enumerate(routines):
            following = apply(scaffold, p, d, visited, routine)
            if following is not None and following != (p, d, visited):
                answer = search(*following, routines, main + (index,), generic)
                if answer is not None:
                    return answer
        if len(routines) < 3:
            options = (generic_candidates if generic else candidates)(
                scaffold, p, d, visited
            )
            options.sort(
                key=lambda c: (-len(c[3]), -len(",".join(c[0])), ",".join(c[0]))
            )
            for tokens, q, heading, covered in options:
                if tokens in routines or (q, heading, covered) == (p, d, visited):
                    continue
                answer = search(
                    q,
                    heading,
                    covered,
                    routines + (tokens,),
                    main + (len(routines),),
                    generic,
                )
                if answer is not None:
                    return answer
        return None

    answer = search(start, direction, {start}, (), (), False)
    if answer is None:
        answer = search(start, direction, {start}, (), (), True)
    if answer is None:
        raise ValueError("No covering route fits movement limits")
    validate(scaffold, start, direction, *answer)
    return answer


def validate(scaffold, start, direction, main, routines):
    if (
        not main
        or len(main) > 10
        or len(routines) != 3
        or any(i not in range(3) for i in main)
        or any(not r or len(",".join(r)) > 20 for r in routines)
    ):
        raise ValueError("Invalid movement routines")
    tokens = tuple(token for i in main for token in routines[i])
    following = apply(scaffold, start, direction, {start}, tokens)
    if following is None or following[2] != scaffold:
        raise ValueError("Route does not cover scaffold")


def solve(text, part):
    program = intcode.parse(text)
    scaffold, start, direction = camera(program)
    if part == 1:
        return alignment(scaffold)
    main, routines = plan(scaffold, start, direction)
    commands = (
        ",".join("ABC"[i] for i in main)
        + "\n"
        + "\n".join(",".join(r) for r in routines)
        + "\nn\n"
    )
    program[0] = 2
    output = intcode.execute(program, map(ord, commands))
    if not output or output[-1] <= 255:
        raise ValueError("No dust output")
    return output[-1]


def self_test():
    sample = parse_map(
        "..#..........\n..#..........\n#######...###\n#.#...#...#.#\n#############\n..#...#...#..\n..#####...^..\n"
    )
    assert alignment(sample[0]) == 76
    for text in ["..#\n..#\n^##\n", "##^##\n#.#.#\n#####\n", "#\n#\n^\n", ".#.\n#^#\n"]:
        scaffold, start, direction = parse_map(text)
        validate(scaffold, start, direction, *plan(scaffold, start, direction))
    scaffold, start, direction = parse_map("#\n#\n^\n")
    validate(scaffold, start, direction, (0,), (("2", "L"),) * 3)
    assert apply(scaffold, start, direction, {start}, ("2", "L", "L", "2"))[0] == start
