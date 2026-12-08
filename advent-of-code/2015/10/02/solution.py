from pathlib import Path


def valid_input(text):
    return bool(text) and all("0" <= digit <= "9" for digit in text)


def look_and_say(text):
    chunks = []
    start = 0
    while start < len(text):
        end = start + 1
        while end < len(text) and text[end] == text[start]:
            end += 1
        chunks.extend((str(end - start), text[start]))
        start = end
    return "".join(chunks)


for source, expected in (
    ("1", "11"),
    ("11", "21"),
    ("21", "1211"),
    ("1211", "111221"),
    ("111221", "312211"),
    ("", ""),
    ("111111111111", "121"),
):
    assert look_and_say(source) == expected
assert valid_input("0123456789")
assert not valid_input("")
assert not valid_input("12x")
assert not valid_input("\u0661")

sequence = Path("../input.txt").read_text().strip()
if not valid_input(sequence):
    raise ValueError("Input must be non-empty ASCII decimal digits")
for _ in range(50):
    sequence = look_and_say(sequence)
print(f"Python: {len(sequence)}")
