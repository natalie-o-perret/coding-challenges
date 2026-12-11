import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn digits(
  cs: List(String),
  value: Int,
  count: Int,
) -> #(Int, Int, List(String)) {
  case cs {
    [c, ..rest] ->
      case int.parse(c) {
        Ok(n) if n >= 0 && n <= 9 && count < 4 ->
          digits(rest, value * 10 + n, count + 1)
        _ -> #(value, count, cs)
      }
    _ -> #(value, count, cs)
  }
}

fn scan(cs: List(String), part2: Bool, enabled: Bool, total: Int) -> Int {
  case cs {
    [] -> total
    ["d", "o", "(", ")", ..rest] -> scan(rest, part2, True, total)
    ["d", "o", "n", "'", "t", "(", ")", ..rest] ->
      scan(rest, part2, False, total)
    ["m", "u", "l", "(", ..rest] -> {
      let #(a, ac, remaining) = digits(rest, 0, 0)
      case remaining {
        [",", ..more] if ac > 0 && ac <= 3 -> {
          let #(b, bc, remaining) = digits(more, 0, 0)
          case remaining {
            [")", ..tail] if bc > 0 && bc <= 3 ->
              scan(
                tail,
                part2,
                enabled,
                total
                  + case enabled || !part2 {
                  True -> a * b
                  False -> 0
                },
              )
            _ -> scan(list.drop(cs, 1), part2, enabled, total)
          }
        }
        _ -> scan(list.drop(cs, 1), part2, enabled, total)
      }
    }
    [_, ..rest] -> scan(rest, part2, enabled, total)
  }
}

pub fn solve(source: String, part2: Bool) -> Int {
  scan(string.to_graphemes(source), part2, True, 0)
}

pub fn main() {
  let assert 47 = solve("mul(2,3)don't()mul(5,4)do()mul(3,7)mul(1000,2)", False)
  let assert 27 = solve("mul(2,3)don't()mul(5,4)do()mul(3,7)mul(1000,2)", True)
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input(), False)))
}
