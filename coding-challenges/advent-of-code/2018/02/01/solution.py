from collections import Counter


def solve(source):
    twos = threes = 0
    for identifier in source.split():
        if (
            not identifier.isascii()
            or not identifier.isalpha()
            or not identifier.islower()
        ):
            raise ValueError("IDs must contain lowercase ASCII letters")
        counts = Counter(identifier).values()
        twos += 2 in counts
        threes += 3 in counts
    return twos * threes


if __name__ == "__main__":
    assert solve("abcdef bababc abbcde abcccd aabcdd abcdee ababab") == 12
    assert solve("aaaa") == 0
    print(f"Python: {solve(open('../input.txt').read())}")
