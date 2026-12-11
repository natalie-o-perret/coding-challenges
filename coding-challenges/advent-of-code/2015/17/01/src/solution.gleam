import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn combinations(capacities: List(Int), remaining: Int) -> #(Int, Int, Int) {
  case capacities {
    [] ->
      case remaining {
        0 -> #(1, 0, 1)
        _ -> #(0, 0, 0)
      }
    [capacity, ..rest] -> {
      let skip = combinations(rest, remaining)
      let take = case capacity <= remaining {
        True -> combinations(rest, remaining - capacity)
        False -> #(0, 0, 0)
      }
      let used = take.1 + 1
      case skip.0, take.0 {
        0, _ -> #(take.0, used, take.2)
        _, 0 -> skip
        _, _ -> {
          let minimum_ways = case skip.1 < used, skip.1 > used {
            True, _ -> skip.2
            _, True -> take.2
            _, _ -> skip.2 + take.2
          }
          #(skip.0 + take.0, int.min(skip.1, used), minimum_ways)
        }
      }
    }
  }
}

fn solve(source: String, target: Int) -> #(Int, Int) {
  let assert True = target >= 0
  let capacities =
    source
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.filter(fn(line) { line != "" })
    |> list.map(fn(line) {
      let assert Ok(value) = int.parse(line) as "Invalid capacity"
      let assert True = value >= 0 as "Negative capacity"
      value
    })
  let counts = combinations(capacities, target)
  #(counts.0, counts.2)
}

pub fn main() {
  let assert #(4, 3) = solve("20\n15\n10\n5\n5", 25)
  let assert #(4, 1) = solve("100\n50\n50\n75\n75\n150", 150)
  let assert #(2, 2) = solve("5\n5", 5)
  let assert #(0, 0) = solve("5", 6)
  let assert #(1, 1) = solve("", 0)
  let assert #(2, 1) = solve("0", 0)
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input(), 150).0))
}
