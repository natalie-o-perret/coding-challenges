def cups(source, total, moves):
    text = source.strip()
    if not text or any(c not in "123456789" for c in text):
        raise ValueError("Expected cup labels 1-9")
    labels = [int(c) for c in text]
    if sorted(labels) != list(range(1, len(labels) + 1)) or len(labels) < 4:
        raise ValueError("Labels must permute 1 through cup count, at least four")
    if total < len(labels) or moves < 0:
        raise ValueError("Invalid cup parameters")
    links = [0] * (total + 1)
    previous = labels[0]
    for label in labels[1:]:
        links[previous] = label
        previous = label
    for label in range(len(labels) + 1, total + 1):
        links[previous] = label
        previous = label
    links[previous] = labels[0]
    current = labels[0]
    for _ in range(moves):
        a = links[current]
        b = links[a]
        c = links[b]
        destination = current - 1 or total
        while destination in (a, b, c):
            destination = destination - 1 or total
        links[current] = links[c]
        links[c] = links[destination]
        links[destination] = a
        current = links[current]
    return links


def solve(source, part):
    if part == 2:
        links = cups(source, 1_000_000, 10_000_000)
        return links[1] * links[links[1]]
    links = cups(source, len(source.strip()), 100)
    result = ""
    label = links[1]
    while label != 1:
        result += str(label)
        label = links[label]
    return result


def check():
    links = cups("389125467", 9, 10)
    assert links[1] == 9 and links[9] == 2
    assert solve("389125467", 1) == "67384529"
    assert cups("1234", 4, 1)[1] == 2
