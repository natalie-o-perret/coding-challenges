def solve(source):
    polymer = source.strip()
    if not polymer.isascii() or (polymer and not polymer.isalpha()):
        raise ValueError("Expected ASCII letters")
    stack = []
    for unit in polymer:
        if stack and ord(stack[-1]) ^ ord(unit) == 32:
            stack.pop()
        else:
            stack.append(unit)
    return len(stack)


assert solve("dabAcCaCBAcCcaDA") == 10
assert solve("abBA") == 0
assert solve("aabAAB") == 6
print(f"Python: {solve(open('../input.txt').read())}")
