def solve(source, part):
    depth = score = garbage = 0
    inside = cancel = False
    for c in source.strip():
        if cancel:
            cancel = False
        elif inside:
            if c == "!":
                cancel = True
            elif c == ">":
                inside = False
            else:
                garbage += 1
        elif c == "<":
            inside = True
        elif c == "{":
            depth += 1
            score += depth
        elif c == "}":
            depth -= 1
            assert depth >= 0
        else:
            assert c == ","
    assert depth == 0 and not inside and not cancel
    return score if part == 1 else garbage
