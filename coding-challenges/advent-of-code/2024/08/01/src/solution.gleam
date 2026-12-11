import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/set
import gleam/string

fn grid(s: String) -> List(List(String)) {
  let rows =
    string.split(string.trim_end(string.replace(s, "\r", "")), "\n")
    |> list.map(string.to_graphemes)
  let assert [first, ..] = rows
  let assert True =
    !list.is_empty(first)
    && list.all(rows, fn(r) { list.length(r) == list.length(first) })
  rows
}

fn inside(g: List(List(String)), x: Int, y: Int) -> Bool {
  let assert [row, ..] = g
  x >= 0 && y >= 0 && y < list.length(g) && x < list.length(row)
}

fn cells(g: List(List(String))) -> List(#(Int, Int, String)) {
  list.index_map(g, fn(row, y) { list.index_map(row, fn(c, x) { #(x, y, c) }) })
  |> list.flatten
}

fn ray(
  g: List(List(String)),
  x: Int,
  y: Int,
  dx: Int,
  dy: Int,
  part2: Bool,
  found: set.Set(#(Int, Int)),
) -> set.Set(#(Int, Int)) {
  case inside(g, x, y) {
    False -> found
    True -> {
      let found = set.insert(found, #(x, y))
      case part2 {
        False -> found
        True -> ray(g, x - dx, y - dy, dx, dy, part2, found)
      }
    }
  }
}

fn gcd(a: Int, b: Int) -> Int {
  case b {
    0 -> a
    _ -> gcd(b, a % b)
  }
}

pub fn solve(source: String, part2: Bool) -> Int {
  let g = grid(source)
  let points = list.filter(cells(g), fn(p) { p.2 != "." })
  list.fold(points, set.new(), fn(found, a) {
    list.fold(points, found, fn(found, b) {
      case a == b || a.2 != b.2 {
        True -> found
        False -> {
          let divisor = case part2 {
            True ->
              gcd(int.absolute_value(b.0 - a.0), int.absolute_value(b.1 - a.1))
            False -> 1
          }
          let dx = { b.0 - a.0 } / divisor
          let dy = { b.1 - a.1 } / divisor
          let #(x, y) = case part2 {
            True -> #(a.0, a.1)
            False -> #(a.0 - dx, a.1 - dy)
          }
          ray(g, x, y, dx, dy, part2, found)
        }
      }
    })
  })
  |> set.size
}

pub fn main() {
  let assert 2 = solve("A....\n.....\n..A..\n.....\n....A\n", False)
  let assert 5 = solve("A....\n.....\n..A..\n.....\n....A\n", True)
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input(), False)))
}
