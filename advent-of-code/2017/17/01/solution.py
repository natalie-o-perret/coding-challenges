def spinlock(step, count):
    if step < 0 or count < 0:
        raise ValueError("Negative step or count")
    buffer, position = [0], 0
    for value in range(1, count + 1):
        position = (position + step) % len(buffer) + 1
        buffer.insert(position, value)
    return buffer[(position + 1) % len(buffer)]


assert spinlock(3, 2017) == 638
assert spinlock(0, 3) == 0
print(f"Python: {spinlock(int(open('../input.txt').read()), 2017)}")
