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


def race_points(racers, seconds):
    if (
        seconds < 0
        or not racers
        or any(
            speed < 0 or flying <= 0 or resting < 0 for speed, flying, resting in racers
        )
    ):
        raise ValueError("Invalid race")
    points = [0] * len(racers)
    for second in range(1, seconds + 1):
        distances = [distance(racer, second) for racer in racers]
        lead = max(distances)
        for i, travelled in enumerate(distances):
            points[i] += travelled == lead
    return points


SAMPLE = """Comet can fly 14 km/s for 10 seconds, but then must rest for 127 seconds.
Dancer can fly 16 km/s for 11 seconds, but then must rest for 162 seconds."""
sample = parse(SAMPLE)
assert race_points(sample, 1000) == [312, 689]
assert race_points(sample, 2503) == [945, 1564]
assert race_points(sample, 0) == [0, 0]
assert race_points([(2, 1, 1), (2, 1, 1)], 5) == [5, 5]
for racers, seconds in [([], 1), (sample, -1), ([(1, 0, 1)], 1)]:
    try:
        race_points(racers, seconds)
    except ValueError:
        pass
    else:
        raise AssertionError("Invalid race accepted")

if __name__ == "__main__":
    print(f"Python: {max(race_points(parse(Path('../input.txt').read_text()), 2503))}")
