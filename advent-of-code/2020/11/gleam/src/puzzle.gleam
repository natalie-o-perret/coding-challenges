import gleam/dict.{type Dict}
import gleam/list
import gleam/string

type Point =
  #(Int, Int)

fn ray(
  seats: Dict(Point, Nil),
  y: Int,
  x: Int,
  dy: Int,
  dx: Int,
  h: Int,
  w: Int,
  part: Int,
) -> List(Point) {
  case y >= 0 && y < h && x >= 0 && x < w {
    False -> []
    True ->
      case dict.has_key(seats, #(y, x)) {
        True -> [#(y, x)]
        False ->
          case part {
            1 -> []
            _ -> ray(seats, y + dy, x + dx, dy, dx, h, w, part)
          }
      }
  }
}

fn settle(
  seats: List(Point),
  neighbours: Dict(Point, List(Point)),
  occupied: Dict(Point, Nil),
  threshold: Int,
) -> Int {
  let next =
    list.fold(seats, dict.new(), fn(next, p) {
      let assert Ok(ns) = dict.get(neighbours, p)
      let n = list.count(ns, fn(q) { dict.has_key(occupied, q) })
      let keep = case dict.has_key(occupied, p) {
        True -> n < threshold
        False -> n == 0
      }
      case keep {
        True -> dict.insert(next, p, Nil)
        False -> next
      }
    })
  case next == occupied {
    True -> dict.size(next)
    False -> settle(seats, neighbours, next, threshold)
  }
}

pub fn solve(source: String, part: Int) -> Int {
  let rows =
    source
    |> string.trim
    |> string.split("\n")
    |> list.map(fn(s) { string.to_graphemes(string.trim(s)) })
  let assert [first, ..] = rows
  let h = list.length(rows)
  let w = list.length(first)
  let assert True =
    w > 0
    && list.all(rows, fn(r) {
      list.length(r) == w
      && list.all(r, fn(c) { list.contains([".", "L", "#"], c) })
    })
  let cells =
    rows
    |> list.index_map(fn(row, y) {
      list.index_map(row, fn(c, x) { #(#(y, x), c) })
    })
    |> list.flatten
  let seats =
    cells
    |> list.filter(fn(c) { c.1 != "." })
    |> list.map(fn(c) { #(c.0, Nil) })
    |> dict.from_list
  let occupied =
    cells
    |> list.filter(fn(c) { c.1 == "#" })
    |> list.map(fn(c) { #(c.0, Nil) })
    |> dict.from_list
  let directions =
    list.flat_map([-1, 0, 1], fn(dy) {
      list.filter_map([-1, 0, 1], fn(dx) {
        case dy == 0 && dx == 0 {
          True -> Error(Nil)
          False -> Ok(#(dy, dx))
        }
      })
    })
  let neighbours =
    seats
    |> dict.keys
    |> list.map(fn(p) {
      let #(y, x) = p
      let ns =
        list.flat_map(directions, fn(d) {
          ray(seats, y + d.0, x + d.1, d.0, d.1, h, w, part)
        })
      #(p, ns)
    })
    |> dict.from_list
  settle(dict.keys(seats), neighbours, occupied, case part {
    1 -> 4
    _ -> 5
  })
}

pub fn check() {
  let s =
    "L.LL.LL.LL\nLLLLLLL.LL\nL.L.L..L..\nLLLL.LL.LL\nL.LL.LL.LL\nL.LLLLL.LL\n..L.L.....\nLLLLLLLLLL\nL.LLLLLL.L\nL.LLLLL.LL"
  let assert 37 = solve(s, 1)
  let assert 26 = solve(s, 2)
  let assert 0 = solve("...", 2)
}
