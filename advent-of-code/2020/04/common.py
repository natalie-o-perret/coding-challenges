import re


def solve(text, part):
    required = {"byr", "iyr", "eyr", "hgt", "hcl", "ecl", "pid"}

    def year(value, lo, hi):
        return bool(re.fullmatch(r"[0-9]{4}", value)) and lo <= int(value) <= hi

    def valid(p):
        height = re.fullmatch(r"([0-9]+)(cm|in)", p["hgt"])
        return (
            year(p["byr"], 1920, 2002)
            and year(p["iyr"], 2010, 2020)
            and year(p["eyr"], 2020, 2030)
            and height is not None
            and (
                150 <= int(height[1]) <= 193
                if height[2] == "cm"
                else 59 <= int(height[1]) <= 76
            )
            and re.fullmatch(r"#[0-9a-f]{6}", p["hcl"]) is not None
            and p["ecl"] in {"amb", "blu", "brn", "gry", "grn", "hzl", "oth"}
            and re.fullmatch(r"[0-9]{9}", p["pid"]) is not None
        )

    total = 0
    for block in re.split(r"\n\s*\n", text.replace("\r\n", "\n").strip()):
        fields = {}
        for token in block.split():
            pieces = token.split(":")
            if (
                len(pieces) != 2
                or pieces[0] not in required | {"cid"}
                or not pieces[1]
                or pieces[0] in fields
            ):
                raise ValueError("invalid or duplicate passport field")
            fields[pieces[0]] = pieces[1]
        total += required <= fields.keys() and (part == 1 or valid(fields))
    return total
