import re

def solve(source, part2):
    enabled, total = True, 0
    for token in re.finditer(r"mul\(([0-9]{1,3}),([0-9]{1,3})\)|do\(\)|don't\(\)", source):
        text = token.group()
        if text == 'do()': enabled = True
        elif text == "don't()": enabled = False
        elif enabled or not part2: total += int(token[1]) * int(token[2])
    return total

if __name__ == "__main__":
    assert solve("mul(2,3)don't()mul(5,4)do()mul(3,7)mul(1000,2)", False) == 47
    assert solve("mul(2,3)don't()mul(5,4)do()mul(3,7)mul(1000,2)", True) == 27
    from pathlib import Path
    print("Python:", solve(Path("../input.txt").read_text(), False))
