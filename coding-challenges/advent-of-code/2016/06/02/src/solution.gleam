import aoc
import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/order
import gleam/result
import gleam/string

fn at(items: List(a), index: Int) -> a {
  case items, index {
    [v, ..], 0 -> v
    [_, ..rest], n if n > 0 -> at(rest, n - 1)
    _, _ -> panic as "index out of bounds"
  }
}

fn range(start: Int, end: Int) -> List(Int) {
  case start > end {
    True -> []
    False -> [start, ..range(start + 1, end)]
  }
}

fn solve(source: String, part: Int) -> String {
  let rows =
    source
    |> string.trim
    |> string.split("\n")
    |> list.map(fn(l) { string.trim(l) |> string.to_graphemes })
  let width = list.length(at(rows, 0))
  let assert True =
    width > 0
    && list.all(rows, fn(r) {
      list.length(r) == width
      && list.all(r, fn(c) { string.contains("abcdefghijklmnopqrstuvwxyz", c) })
    })
  range(0, width - 1)
  |> list.map(fn(j) {
    let counts =
      list.fold(rows, dict.new(), fn(d, r) {
        let c = at(r, j)
        dict.insert(d, c, dict.get(d, c) |> result.unwrap(0) |> fn(n) { n + 1 })
      })
    let sorted =
      counts
      |> dict.to_list
      |> list.sort(fn(a, b) {
        let cmp = case part {
          1 -> int.compare(b.1, a.1)
          _ -> int.compare(a.1, b.1)
        }
        case cmp {
          order.Eq -> string.compare(a.0, b.0)
          other -> other
        }
      })
    at(sorted, 0).0
  })
  |> string.join("")
}

pub fn main() {
  let assert True =
    solve(
      "eedadn\ndrvtee\neandsr\nraavrd\natevrs\ntsrnev\nsdttsa\nrasrtv\nnssdts\nntnada\nsvetve\ntesnvt\nvntsnd\nvrdear\ndvrsen\nenarar",
      2,
    )
    == at(["easter", "advent"], 2 - 1)
  io.println("Gleam: " <> solve(aoc.read_input(), 2))
}
