def solve(source, part):
    opening, closing = "([{<", ")]}>"
    corrupt = 0
    scores = []
    for line in source.splitlines():
        if set(line.strip()) - set(opening + closing):
            raise ValueError("invalid bracket")
        stack = []
        for character in line.strip():
            if character in opening:
                stack.append(character)
            elif character in closing:
                index = closing.index(character)
                if not stack or stack.pop() != opening[index]:
                    corrupt += (3, 57, 1197, 25137)[index]
                    break
            else:
                raise ValueError("invalid bracket")
        else:
            if stack:
                score = 0
                for character in reversed(stack):
                    score = score * 5 + opening.index(character) + 1
                scores.append(score)
    if part == 1:
        return corrupt
    if not scores:
        raise ValueError("no incomplete lines")
    return sorted(scores)[len(scores) // 2]
