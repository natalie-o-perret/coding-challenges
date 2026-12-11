from pathlib import Path
import re


def parse(source):
    ingredients = []
    for line in source.splitlines():
        if not line.strip():
            continue
        match = re.fullmatch(
            r"\S+: capacity (-?\d+), durability (-?\d+), flavor (-?\d+), "
            r"texture (-?\d+), calories (-?\d+)",
            line.strip(),
        )
        if match is None:
            raise ValueError("Invalid ingredient")
        ingredients.append(tuple(map(int, match.groups())))
    return ingredients


def best_score(ingredients, require_calories):
    if not ingredients or any(len(ingredient) != 5 for ingredient in ingredients):
        raise ValueError("Invalid ingredients")

    def search(index, remaining, totals):
        def add(amount):
            return tuple(
                total + amount * value
                for total, value in zip(totals, ingredients[index])
            )

        if index == len(ingredients) - 1:
            totals = add(remaining)
            if require_calories and totals[4] != 500:
                return 0
            score = 1
            for total in totals[:4]:
                score *= max(0, total)
            return score
        return max(
            search(index + 1, remaining - amount, add(amount))
            for amount in range(remaining + 1)
        )

    return search(0, 100, (0,) * 5)


SAMPLE = """Butterscotch: capacity -1, durability -2, flavor 6, texture 3, calories 8
Cinnamon: capacity 2, durability 3, flavor -2, texture -1, calories 3"""
sample = parse(SAMPLE)
assert best_score(sample, False) == 62842880
assert best_score(sample, True) == 57600000
for constrained in [False, True]:
    assert best_score([(-1, -1, -1, -1, 5), (1, 1, 1, 1, 5)], constrained) == 100000000
    assert best_score([(1, 1, 1, 1, 5)] * 3, constrained) == 100000000
    assert best_score([(-1, -1, 1, 1, 5)], constrained) == 0
assert best_score([(1, 1, 1, 1, 4)], True) == 0
assert best_score([(1, 1, 1, 1, 4)], False) == 100000000
try:
    best_score([], False)
except ValueError:
    pass
else:
    raise AssertionError("Empty ingredients accepted")

if __name__ == "__main__":
    print(f"Python: {best_score(parse(Path('../input.txt').read_text()), False)}")
