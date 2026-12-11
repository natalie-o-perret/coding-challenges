import re


def solve(text, part):
    total = 0
    for block in re.split(r"\n\s*\n", text.replace("\r\n", "\n").strip()):
        people = block.splitlines()
        if not people or any(
            not p or set(p) - set("abcdefghijklmnopqrstuvwxyz") for p in people
        ):
            raise ValueError("expected lowercase questionnaire answers")
        answers = set(people[0])
        for person in people[1:]:
            answers = answers | set(person) if part == 1 else answers & set(person)
        total += len(answers)
    return total
