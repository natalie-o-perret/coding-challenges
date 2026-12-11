from pathlib import Path


def has_two_pairs(password):
    pairs = set()
    i = 0
    while i + 1 < len(password):
        if password[i] == password[i + 1]:
            pairs.add(password[i])
            i += 2
        else:
            i += 1
    return len(pairs) >= 2


def valid(password):
    return (
        not any(c in "iol" for c in password)
        and any(
            ord(a) + 1 == ord(b) and ord(b) + 1 == ord(c)
            for a, b, c in zip(password, password[1:], password[2:])
        )
        and has_two_pairs(password)
    )


def increment(password):
    letters = list(password)
    i = len(letters) - 1
    while i >= 0 and letters[i] == "z":
        letters[i] = "a"
        i -= 1
    if i < 0:
        raise ValueError("No next eight-letter password")
    letters[i] = chr(ord(letters[i]) + 1)
    for i, letter in enumerate(letters):
        if letter in "iol":
            letters[i] = chr(ord(letter) + 1)
            letters[i + 1 :] = "a" * (len(letters) - i - 1)
            break
    return "".join(letters)


def next_password(password):
    if len(password) != 8 or not all("a" <= c <= "z" for c in password):
        raise ValueError("Expected eight lowercase ASCII letters")
    password = increment(password)
    while not valid(password):
        password = increment(password)
    return password


assert not has_two_pairs("aaaa")
assert not valid("abcaaaaa")
assert not valid("hijklmmn")
assert next_password("abcdefgh") == "abcdffaa"
assert next_password("abcdffaa") == "abcdffbb"
assert next_password("ghijklmn") == "ghjaabcc"

password = Path("../input.txt").read_text().strip()
print(f"Python: {next_password(next_password(password))}")
