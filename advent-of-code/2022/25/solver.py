def solve(source, part):
    total = 0
    for line in source.splitlines():
        n = 0
        for c in line:
            n = n * 5 + {"2": 2, "1": 1, "0": 0, "-": -1, "=": -2}[c]
        total += n
    digits = []
    while total:
        total, remainder = divmod(total + 2, 5)
        digits.append("=-012"[remainder])
    return "".join(reversed(digits)) or "0"
