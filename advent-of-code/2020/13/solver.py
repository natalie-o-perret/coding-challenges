from math import gcd


def solve(source, part):
    lines = source.strip().splitlines()
    if len(lines) != 2 or not lines[0].isascii() or not lines[0].isdecimal():
        raise ValueError("Invalid bus schedule")
    buses = []
    for offset, token in enumerate(lines[1].split(",")):
        if token == "x":
            continue
        if not token.isascii() or not token.isdecimal() or int(token) <= 0:
            raise ValueError("Invalid bus period")
        buses.append((offset, int(token)))
    if not buses:
        raise ValueError("No buses")
    if part == 1:
        wait, bus = min(((-int(lines[0])) % bus, bus) for _, bus in buses)
        return wait * bus
    t, period = 0, 1
    for offset, bus in buses:
        g = gcd(period, bus)
        delta = -offset - t
        if delta % g:
            raise ValueError("Inconsistent schedule")
        modulus = bus // g
        step = (
            0
            if modulus == 1
            else (delta // g * pow(period // g, -1, modulus)) % modulus
        )
        t += period * step
        period *= modulus
        t %= period
    return t


assert solve("939\n7,13,x,x,59,x,31,19", 1) == 295
assert solve("939\n7,13,x,x,59,x,31,19", 2) == 1068781
assert solve("0\n6,x,8", 2) == 6
assert solve("10\n5,7", 1) == 0
