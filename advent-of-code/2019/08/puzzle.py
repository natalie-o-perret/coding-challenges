def decode(text, width, height, part):
    text = text.strip()
    size = width * height
    if not text or not text.isascii() or not text.isdigit() or len(text) % size:
        raise ValueError("invalid image")
    layers = [text[i:i + size] for i in range(0, len(text), size)]
    if part == 1:
        layer = min(layers, key=lambda x: x.count("0"))
        return str(layer.count("1") * layer.count("2"))
    pixels = []
    for i in range(size):
        pixel = next((layer[i] for layer in layers if layer[i] != "2"), "2")
        if pixel not in "012":
            raise ValueError("invalid visible pixel")
        pixels.append("#" if pixel == "1" else " ")
    return "\n".join("".join(pixels[i:i + width]) for i in range(0, size, width))


def solve(text, part):
    return decode(text, 25, 6, part)


def check():
    assert decode("123456789012", 3, 2, 1) == "1"
    assert decode("0222112222120000", 2, 2, 2) == " #\n# "
    return True
