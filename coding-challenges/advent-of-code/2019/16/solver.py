def parse(text):
    text = text.strip()
    if not text or any(c not in "0123456789" for c in text):
        raise ValueError("Invalid signal")
    return list(map(int, text))


def transform(digits, repeats, phases, offset, width=8):
    size = len(digits) * repeats
    if repeats < 1 or phases < 0 or offset < 0 or offset + width > size:
        raise ValueError("Invalid signal bounds")
    values = [digits[i % len(digits)] for i in range(offset, size)]
    for _ in range(phases):
        if offset >= size // 2:
            total = 0
            for i in range(len(values) - 1, -1, -1):
                total = (total + values[i]) % 10
                values[i] = total
        else:
            prefix = [0]
            for value in values:
                prefix.append(prefix[-1] + value)
            result = []
            for i in range(offset, size):
                step, total = i + 1, 0
                for start in range(i, size, 4 * step):
                    total += (
                        prefix[min(size, start + step) - offset]
                        - prefix[start - offset]
                    )
                    negative = start + 2 * step
                    if negative < size:
                        total -= (
                            prefix[min(size, negative + step) - offset]
                            - prefix[negative - offset]
                        )
                result.append(abs(total) % 10)
            values = result
    return "".join(map(str, values[:width]))


def solve(text, part):
    digits = parse(text)
    if part == 1:
        return transform(digits, 1, 100, 0)
    if len(digits) < 7:
        raise ValueError("Missing message offset")
    offset = int("".join(map(str, digits[:7])))
    return transform(digits, 10000, 100, offset)


def self_test():
    assert transform(parse("12345678"), 1, 4, 0) == "01029498"
    assert transform(parse("12345678"), 1, 1, 4, 4) == "6158"
    assert transform(parse("12345678"), 1, 4, 1, 7) == "1029498"
