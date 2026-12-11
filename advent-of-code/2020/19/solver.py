def solve(source, part):
    sections = source.replace("\r\n", "\n").strip().split("\n\n")
    if len(sections) != 2:
        raise ValueError("Expected rules and messages")
    rules = {}
    for line in sections[0].splitlines():
        key, body = line.split(": ")
        if not key.isascii() or not key.isdigit() or int(key) in rules:
            raise ValueError("Invalid rule number")
        if len(body) == 3 and body[0] == body[2] == '"' and body[1] in "ab":
            rules[int(key)] = body[1]
        else:
            alternatives = [branch.split() for branch in body.split(" | ")]
            if any(
                not branch or any(not n.isascii() or not n.isdigit() for n in branch)
                for branch in alternatives
            ):
                raise ValueError("Invalid rule")
            rules[int(key)] = [[int(n) for n in branch] for branch in alternatives]
    if 0 not in rules or any(
        n not in rules
        for rule in rules.values()
        if not isinstance(rule, str)
        for branch in rule
        for n in branch
    ):
        raise ValueError("Undefined rule")
    if part == 2:
        if 8 in rules:
            if 42 not in rules:
                raise ValueError("Missing rule 42")
            rules[8] = [[42], [42, 8]]
        if 11 in rules:
            if 42 not in rules or 31 not in rules:
                raise ValueError("Missing recursive rule dependency")
            rules[11] = [[42, 31], [42, 11, 31]]

    def matches(message):
        if not message or any(c not in "ab" for c in message):
            raise ValueError("Invalid message")
        n = len(message)
        chart = {(rule, start): set() for rule in rules for start in range(n + 1)}
        changed = True
        while changed:
            changed = False
            for key, rule in rules.items():
                for start in range(n):
                    ends = set()
                    if isinstance(rule, str):
                        if message[start] == rule:
                            ends.add(start + 1)
                    else:
                        for branch in rule:
                            positions = {start}
                            for child in branch:
                                positions = {
                                    end for p in positions for end in chart[child, p]
                                }
                            ends.update(positions)
                    old = len(chart[key, start])
                    chart[key, start].update(ends)
                    changed |= len(chart[key, start]) != old
        return n in chart[0, 0]

    return sum(matches(message) for message in sections[1].splitlines())


def check():
    assert solve('0: 1\n1: 1 2 | 2\n2: "a"\n\na\naa\naaa\nb', 1) == 3
    text = '0: 8 11\n8: 42\n11: 42 31\n42: "a"\n31: "b"\n\naab\naaab\naaaabb\nab'
    assert solve(text, 1) == 1
    assert solve(text, 2) == 3
