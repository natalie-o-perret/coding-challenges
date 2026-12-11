import datetime
import re

SAMPLE = """[1518-11-03 00:09] wakes up
[1518-11-01 00:00] Guard #10 begins shift
[1518-11-01 00:05] falls asleep
[1518-11-01 00:07] wakes up
[1518-11-02 00:00] Guard #99 begins shift
[1518-11-02 00:08] falls asleep
[1518-11-02 00:09] wakes up
[1518-11-03 00:00] Guard #99 begins shift
[1518-11-03 00:08] falls asleep"""


def solve(source, part):
    events = []
    for line in source.splitlines():
        if not line.strip():
            continue
        m = re.fullmatch(
            r"\[([0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2})\] (.+)", line.strip()
        )
        if not m:
            raise ValueError("Invalid event")
        events.append((datetime.datetime.strptime(m[1], "%Y-%m-%d %H:%M"), m[2]))
    events.sort()
    if not events or len({t for t, _ in events}) != len(events):
        raise ValueError("Expected distinct timestamps")
    counts, guard, asleep = {}, None, None
    for time, event in events:
        m = re.fullmatch(r"Guard #([0-9]+) begins shift", event)
        if m:
            if asleep is not None or not 0 < int(m[1]) <= 1_000_000_000:
                raise ValueError("Invalid shift transition")
            guard = int(m[1])
            counts.setdefault(guard, [0] * 60)
        elif event == "falls asleep":
            if guard is None or asleep is not None or time.hour != 0:
                raise ValueError("Invalid sleep transition")
            asleep = time
        elif event == "wakes up":
            if asleep is None or time.hour != 0 or time.date() != asleep.date():
                raise ValueError("Invalid wake transition")
            for minute in range(asleep.minute, time.minute):
                counts[guard][minute] += 1
            asleep = None
        else:
            raise ValueError("Invalid event")
    if asleep is not None:
        raise ValueError("Unfinished sleep")
    if part == 1:
        guard = min(counts, key=lambda g: (-sum(counts[g]), g))
        minute = max(range(60), key=lambda m: counts[guard][m])
        return guard * minute
    guard, minute = min(
        ((g, m) for g in counts for m in range(60)),
        key=lambda gm: (-counts[gm[0]][gm[1]], *gm),
    )
    return guard * minute
