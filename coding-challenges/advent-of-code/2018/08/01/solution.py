def solve(source):
    tokens = source.split()
    if any(not t.isascii() or not t.isdecimal() for t in tokens):
        raise ValueError("Expected nonnegative integers")
    data = list(map(int, tokens))
    index = total = 0
    stack = []

    def header():
        nonlocal index
        if index + 2 > len(data):
            raise ValueError("Truncated header")
        children, metadata = data[index : index + 2]
        index += 2
        return [children, metadata, []]

    stack.append(header())
    while stack:
        frame = stack[-1]
        if frame[0]:
            frame[0] -= 1
            stack.append(header())
            continue
        count, values = frame[1:]
        if count > len(data) - index:
            raise ValueError("Truncated metadata")
        metadata = data[index : index + count]
        index += count
        total += sum(metadata)
        value = (
            sum(values[n - 1] for n in metadata if 1 <= n <= len(values))
            if values
            else sum(metadata)
        )
        stack.pop()
        if stack:
            stack[-1][2].append(value)
    if index != len(data):
        raise ValueError("Trailing data")
    return total, value


SAMPLE = "2 3 0 3 10 11 12 1 1 0 1 99 2 1 1 2"
assert solve(SAMPLE) == (138, 66)
assert solve("1 3 0 1 7 0 1 2") == (10, 7)
for invalid in ["", "0", "0 1", "0 0 1", "-1 0", "0 -1", "0 1 x"]:
    try:
        solve(invalid)
        raise AssertionError("Malformed tree accepted")
    except ValueError:
        pass
if __name__ == "__main__":
    with open("../input.txt") as file:
        print("Python:", solve(file.read())[0])
