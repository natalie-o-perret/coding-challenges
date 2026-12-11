import re


def solve(source, part):
    foods = []
    candidates = {}
    for line in source.splitlines():
        match = re.fullmatch(
            r"([a-z]+(?: [a-z]+)*) \(contains ([a-z]+(?:, [a-z]+)*)\)", line
        )
        if not match:
            raise ValueError("Invalid food")
        ingredients = match[1].split()
        allergens = match[2].split(", ")
        if len(set(ingredients)) != len(ingredients) or len(set(allergens)) != len(
            allergens
        ):
            raise ValueError("Duplicate food entry")
        foods.append(ingredients)
        for allergen in allergens:
            candidates[allergen] = candidates.get(allergen, set(ingredients)) & set(
                ingredients
            )
    if not foods:
        raise ValueError("No foods")
    solutions = []

    def search(mapping, used):
        if len(mapping) == len(candidates):
            solutions.append(mapping.copy())
            return
        allergen = min(
            (a for a in candidates if a not in mapping),
            key=lambda a: len(candidates[a] - used),
        )
        for ingredient in sorted(candidates[allergen] - used):
            mapping[allergen] = ingredient
            search(mapping, used | {ingredient})
            del mapping[allergen]
            if len(solutions) > 1:
                return

    search({}, set())
    if len(solutions) != 1:
        raise ValueError("Allergen bijection is missing or ambiguous")
    mapping = solutions[0]
    if part == 1:
        dangerous = set(mapping.values())
        return sum(i not in dangerous for food in foods for i in food)
    return ",".join(mapping[a] for a in sorted(mapping))


def check():
    text = "mxmxvkd kfcds sqjhc nhms (contains dairy, fish)\ntrh fvjkl sbzzf mxmxvkd (contains dairy)\nsqjhc fvjkl (contains soy)\nsqjhc mxmxvkd sbzzf (contains fish)"
    assert solve(text, 1) == 5
    assert solve(text, 2) == "mxmxvkd,sqjhc,fvjkl"
    for text in ("a b (contains x)", "a (contains x, y)"):
        try:
            solve(text, 2)
        except ValueError:
            pass
        else:
            raise AssertionError("Expected invalid bijection")
