import gleam/int
import gleam/string

fn next(seed, factor, multiple) {
  let value = seed * factor % 2_147_483_647
  case value % multiple {
    0 -> value
    _ -> next(value, factor, multiple)
  }
}

pub fn judge(a: Int, b: Int, pairs: Int, ma: Int, mb: Int) -> Int {
  count(a, b, pairs, ma, mb, 0)
}

fn count(a, b, remaining, ma, mb, matches) {
  case remaining {
    0 -> matches
    _ -> {
      let a = next(a, 16_807, ma)
      let b = next(b, 48_271, mb)
      let matches = case a % 65_536 == b % 65_536 {
        True -> matches + 1
        False -> matches
      }
      count(a, b, remaining - 1, ma, mb, matches)
    }
  }
}

fn seed(line, prefix) {
  let assert True = string.starts_with(line, prefix)
  let assert Ok(n) =
    int.parse(string.trim(string.drop_start(line, string.length(prefix))))
  let assert True = n > 0 && n < 2_147_483_647
  n
}

pub fn solve(source: String, part: Int) -> Int {
  let assert [a, b] = string.split(string.trim(source), "\n")
  let a = seed(a, "Generator A starts with ")
  let b = seed(b, "Generator B starts with ")
  case part {
    1 -> judge(a, b, 40_000_000, 1, 1)
    _ -> judge(a, b, 5_000_000, 4, 8)
  }
}
