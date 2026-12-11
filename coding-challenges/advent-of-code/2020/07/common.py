import re


def solve(text, part):
    rules = {}
    for line in text.splitlines():
        match = re.fullmatch(r"([a-z]+ [a-z]+) bags contain (.+)\.", line)
        if not match or match[1] in rules:
            raise ValueError("invalid or duplicate bag rule")
        contents = []
        if match[2] != "no other bags":
            for item in match[2].split(", "):
                child = re.fullmatch(r"([1-9][0-9]*) ([a-z]+ [a-z]+) bags?", item)
                if not child:
                    raise ValueError("invalid contained bag")
                contents.append((child[2], int(child[1])))
        rules[match[1]] = contents
    if "shiny gold" not in rules or any(
        c not in rules for cs in rules.values() for c, _ in cs
    ):
        raise ValueError("undefined bag colour")
    memo, visiting = {}, set()

    def visit(colour):
        if colour in visiting:
            raise ValueError("cyclic bag rules")
        if colour not in memo:
            visiting.add(colour)
            children = [(c, n, visit(c)) for c, n in rules[colour]]
            memo[colour] = (
                sum(n * (1 + v) for _, n, v in children)
                if part == 2
                else int(any(c == "shiny gold" or v for c, _, v in children))
            )
            visiting.remove(colour)
        return memo[colour]

    for colour in rules:
        visit(colour)
    return (
        memo["shiny gold"]
        if part == 2
        else sum(v for c, v in memo.items() if c != "shiny gold")
    )
