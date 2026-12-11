def solve(source, part):
    horizontal = depth = aim = 0
    for line in source.splitlines():
        if not line.strip():
            continue
        command, amount = line.split()
        amount = int(amount)
        if amount < 0:
            raise ValueError("negative movement")
        if command == "forward":
            horizontal += amount
            if part == 2:
                depth += aim * amount
        elif command in ("down", "up"):
            delta = amount if command == "down" else -amount
            if part == 1:
                depth += delta
            else:
                aim += delta
        else:
            raise ValueError("unknown movement")
    return horizontal * depth
