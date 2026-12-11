import os


def is_nice(string):
    return (
        sum(c in "aeiou" for c in string) >= 3
        and any(a == b for a, b in zip(string, string[1:]))
        and not any(pair in string for pair in ("ab", "cd", "pq", "xy"))
    )


assert is_nice("ugknbfddgicrmopn")
assert is_nice("aaa")
assert not is_nice("jchzalrnumimnmhp")
assert not is_nice("haegwjzuvuyypxyu")
assert not is_nice("dvszwmarrgswjxmb")
assert not is_nice("")
assert not is_nice("a")
assert not is_nice("aa")
assert not is_nice("aei")
assert is_nice("aeixx")
assert not is_nice("aaab")
assert not is_nice("aaacd")
assert not is_nice("aaapq")
assert not is_nice("aaaxy")

script_dir = os.path.dirname(os.path.abspath(__file__))
input_path = os.path.join(script_dir, "..", "input.txt")
with open(input_path) as f:
    strings = f.read().splitlines()

result = sum(1 for s in strings if is_nice(s))
print(f"Python: {result}")
