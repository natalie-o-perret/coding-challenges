def react(polymer, skip):
    stack = []
    for unit in polymer:
        if unit.lower() == skip:
            continue
        if stack and ord(stack[-1]) ^ ord(unit) == 32:
            stack.pop()
        else:
            stack.append(unit)
    return len(stack)


def solve(source):
    polymer = source.strip()
    if not polymer.isascii() or (polymer and not polymer.isalpha()):
        raise ValueError("Expected ASCII letters")
    return min(react(polymer, chr(c)) for c in range(97, 123))


assert solve("dabAcCaCBAcCcaDA") == 4
assert solve("abBA") == 0
assert solve("aabAAB") == 0
print(f"Python: {solve(open('../input.txt').read())}")
