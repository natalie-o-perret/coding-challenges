def solve(source, part):
    total = 0
    for line in source.splitlines():
        if not line.strip():
            continue
        left, right = line.split("|")
        patterns, output = left.split(), right.split()
        if (
            len(patterns) != 10
            or len(output) != 4
            or any(
                set(word) - set("abcdefg") or len(set(word)) != len(word)
                for word in patterns + output
            )
        ):
            raise ValueError("invalid display")
        if part == 1:
            total += sum(len(word) in (2, 3, 4, 7) for word in output)
            continue
        patterns = list(map(frozenset, patterns))
        if len(set(patterns)) != 10:
            raise ValueError("duplicate display patterns")
        digits = {}
        for digit, size in ((1, 2), (7, 3), (4, 4), (8, 7)):
            matches = [word for word in patterns if len(word) == size]
            if len(matches) != 1:
                raise ValueError("invalid unique-length digit")
            digits[digit] = matches[0]
        for word in patterns:
            if len(word) == 6:
                digit = 9 if digits[4] <= word else 0 if digits[1] <= word else 6
                digits[digit] = word
        if not all(digit in digits for digit in (0, 6, 9)):
            raise ValueError("invalid six-segment digits")
        for word in patterns:
            if len(word) == 5:
                digit = 3 if digits[1] <= word else 5 if word <= digits[6] else 2
                digits[digit] = word
        if len(digits) != 10:
            raise ValueError("invalid display wiring")
        lookup = {word: digit for digit, word in digits.items()}
        value = 0
        for word in output:
            value = value * 10 + lookup[frozenset(word)]
        total += value
    return total
