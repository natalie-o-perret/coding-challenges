def solve(source):
    seen = {}
    identifiers = source.split()
    for identifier in identifiers:
        if (
            not identifier.isascii()
            or not identifier.isalpha()
            or not identifier.islower()
        ):
            raise ValueError("IDs must contain lowercase ASCII letters")
    for identifier in identifiers:
        for position, character in enumerate(identifier):
            common = identifier[:position] + identifier[position + 1 :]
            key = position, common
            if key in seen and seen[key] != character:
                return common
            seen[key] = character
    raise ValueError("no pair differs at exactly one position")


if __name__ == "__main__":
    assert solve("abcde fghij klmno pqrst fguij axcye wvxyz") == "fgij"
    assert solve("abc abc axc") == "ac"
    assert solve("ab ba abc fghij fguij") == "fgij"
    print(f"Python: {solve(open('../input.txt').read())}")
