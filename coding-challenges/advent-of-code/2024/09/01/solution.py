from pathlib import Path


def solve(source, whole=False):
    text = source.strip()
    if not text or any(c not in "0123456789" for c in text):
        raise ValueError("Invalid disk map")
    if whole:
        files, gaps, pos = [], [], 0
        for i, c in enumerate(text):
            size = int(c)
            if i % 2 == 0:
                files.append((i // 2, pos, size))
            elif size:
                if gaps and sum(gaps[-1]) == pos:
                    gaps[-1][1] += size
                else:
                    gaps.append([pos, size])
            pos += size
        first = [0] * 10
        total = 0
        for file, start, size in reversed(files):
            if not size:
                continue
            p = first[size]
            while p < len(gaps) and gaps[p][1] < size:
                p += 1
            first[size] = p
            if p < len(gaps) and gaps[p][0] < start:
                start = gaps[p][0]
                gaps[p][0] += size
                gaps[p][1] -= size
            # Freed space is to the right of every remaining file and cannot be reused.
            total += file * (size * start + size * (size - 1) // 2)
        return total
    disk = [i // 2 if i % 2 == 0 else -1 for i, c in enumerate(text) for _ in range(int(c))]
    left, right = 0, len(disk) - 1
    while left < right:
        if disk[left] != -1:
            left += 1
        elif disk[right] == -1:
            right -= 1
        else:
            disk[left], disk[right] = disk[right], -1
    return sum(i * file for i, file in enumerate(disk) if file >= 0)


assert solve("2333133121414131402") == 1928
assert solve("2333133121414131402", True) == 2858
assert solve("12023", True) == 12
assert solve("0") == 0
if __name__ == "__main__":
    print(f"Python: {solve(Path('../input.txt').read_text())}")
