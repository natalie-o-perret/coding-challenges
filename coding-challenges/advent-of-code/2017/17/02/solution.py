def after_zero(step, count):
    if step < 0 or count < 0:
        raise ValueError("Negative step or count")
    position = answer = 0
    for value in range(1, count + 1):
        position = (position + step) % value + 1
        if position == 1:
            answer = value
    return answer


assert after_zero(3, 9) == 9
assert after_zero(0, 9) == 1
print(f"Python: {after_zero(int(open('../input.txt').read()), 50_000_000)}")
