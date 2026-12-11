from math import prod


def decode(source):
    text = source.strip()
    if not text or set(text.upper()) - set("0123456789ABCDEF"):
        raise ValueError("invalid hexadecimal packet")
    bits = "".join(f"{int(character, 16):04b}" for character in text)
    cursor = 0

    def read(length):
        nonlocal cursor
        if cursor + length > len(bits):
            raise ValueError("truncated packet")
        value = int(bits[cursor : cursor + length], 2)
        cursor += length
        return value

    def packet():
        nonlocal cursor
        versions, kind = read(3), read(3)
        if kind == 4:
            value = 0
            while True:
                more, group = read(1), read(4)
                value = value * 16 + group
                if not more:
                    return versions, value
        children = []
        if read(1) == 0:
            length = read(15)
            end = cursor + length
            if end > len(bits):
                raise ValueError("operator exceeds transmission")
            while cursor < end:
                version, value = packet()
                versions += version
                children.append(value)
            if cursor != end:
                raise ValueError("subpacket crosses operator boundary")
        else:
            for _ in range(read(11)):
                version, value = packet()
                versions += version
                children.append(value)
        if not children or kind in (5, 6, 7) and len(children) != 2:
            raise ValueError("invalid operator arity")
        if kind == 0:
            value = sum(children)
        elif kind == 1:
            value = prod(children)
        elif kind == 2:
            value = min(children)
        elif kind == 3:
            value = max(children)
        elif kind == 5:
            value = int(children[0] > children[1])
        elif kind == 6:
            value = int(children[0] < children[1])
        else:
            value = int(children[0] == children[1])
        return versions, value

    answer = packet()
    if "1" in bits[cursor:]:
        raise ValueError("nonzero trailing packet data")
    return answer


def solve(source, part):
    return decode(source)[part - 1]
