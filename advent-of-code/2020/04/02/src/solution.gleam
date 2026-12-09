import aoc
import day04
import gleam/int
import gleam/io

pub fn main() {
  let assert 0 =
    day04.solve(
      "byr:1900 iyr:2015 eyr:2025 hgt:170cm hcl:#abcdef ecl:gry pid:012345678",
      2,
    )
  let assert 1 =
    day04.solve(
      "byr:2000 iyr:2015 eyr:2025 hgt:170cm hcl:#abcdef ecl:gry pid:012345678",
      2,
    )
  io.println("Gleam: " <> int.to_string(day04.solve(aoc.read_input(), 2)))
}
