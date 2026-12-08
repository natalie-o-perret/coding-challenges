from pathlib import Path
import re


def parse(source):
    racers = []
    for line in source.splitlines():
        if not line.strip():
            continue
        match = re.fullmatch(
            r"\S+ can fly (\d+) km/s for (\d+) seconds, "
            r"but then must rest for (\d+) seconds\.",
            line.strip(),
        )
        if match is None:
            raise ValueError("Invalid reindeer")
        racers.append(tuple(map(int, match.groups())))
    return racers


def distance(racer, seconds):
    speed, flying, resting = racer
    cycles, remainder = divmod(seconds, flying + resting)
    return speed * (cycles * flying + min(remainder, flying))


def winning_distance(racers, seconds):
    if (
        seconds < 0
        or not racers
        or any(
            speed < 0 or flying <= 0 or resting < 0 for speed, flying, resting in racers
        )
    ):
        raise ValueError("Invalid race")
    return max(distance(racer, seconds) for racer in racers)


SAMPLE = """Comet can fly 14 km/s for 10 seconds, but then must rest for 127 seconds.
Dancer can fly 16 km/s for 11 seconds, but then must rest for 162 seconds."""
sample = parse(SAMPLE)
assert winning_distance(sample, 1000) == 1120
assert winning_distance(sample, 2503) == 2660
assert winning_distance(sample, 0) == 0
assert distance(sample[0], 10) == distance(sample[0], 137) == 140
assert winning_distance([(2, 1, 0)], 3) == 6
for racers, seconds in [([], 1), (sample, -1), ([(1, 0, 1)], 1)]:
    try:
        winning_distance(racers, seconds)
    except ValueError:
        pass
    else:
        raise AssertionError("Invalid race accepted")

if __name__ == "__main__":
    print(f"Python: {winning_distance(parse(Path('../input.txt').read_text()), 2503)}")
