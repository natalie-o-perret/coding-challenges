def bridges(source):
    components = []
    for line in source.splitlines():
        a, b = map(int, line.split("/"))
        if a < 0 or b < 0:
            raise ValueError("Negative port")
        components.append((a, b))

    def visit(port, used):
        strongest, longest = 0, (0, 0)
        for i, (a, b) in enumerate(components):
            if used & (1 << i) or port not in (a, b):
                continue
            strength, (length, long_strength) = visit(
                b if a == port else a, used | (1 << i)
            )
            strongest = max(strongest, a + b + strength)
            longest = max(longest, (length + 1, a + b + long_strength))
        return strongest, longest

    strongest, (_, longest) = visit(0, 0)
    return strongest, longest
