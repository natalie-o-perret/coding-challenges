import gleam/list
import gleam/set
import gleam/string

fn missing(
  seats: set.Set(Int),
  n: Int,
  hi: Int,
  found: List(Int),
) -> List(Int) {
  case n >= hi {
    True -> found
    False -> {
      let found = case
        !set.contains(seats, n)
        && set.contains(seats, n - 1)
        && set.contains(seats, n + 1)
      {
        True -> [n, ..found]
        False -> found
      }
      missing(seats, n + 1, hi, found)
    }
  }
}

pub fn solve(text: String, part: Int) -> Int {
  let ids =
    text
    |> string.trim_end
    |> string.split("\n")
    |> list.map(fn(raw) {
      let chars = string.to_graphemes(string.trim_end(raw))
      let assert True = list.length(chars) == 10
      chars
      |> list.index_map(fn(c, i) {
        let assert True = case i < 7 {
          True -> c == "F" || c == "B"
          False -> c == "L" || c == "R"
        }
        case c == "B" || c == "R" {
          True -> 1
          False -> 0
        }
      })
      |> list.fold(0, fn(n, b) { n * 2 + b })
    })
  let seats = set.from_list(ids)
  let assert True = set.size(seats) == list.length(ids) && ids != []
  let lo = list.fold(ids, 1024, int_min)
  let hi = list.fold(ids, 0, int_max)
  case part {
    1 -> hi
    _ -> {
      let assert [seat] = missing(seats, lo + 1, hi, [])
      seat
    }
  }
}

fn int_min(a: Int, b: Int) -> Int {
  case a < b {
    True -> a
    False -> b
  }
}

fn int_max(a: Int, b: Int) -> Int {
  case a > b {
    True -> a
    False -> b
  }
}
