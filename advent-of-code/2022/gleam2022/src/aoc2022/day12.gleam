import aoc2022/util as u
import gleam/dict
import gleam/int
import gleam/list
import gleam/string

fn search(
  frontier: List(#(Int, Int)),
  seen: dict.Dict(#(Int, Int), Nil),
  heights: dict.Dict(#(Int, Int), Int),
  start: #(Int, Int),
  part: Int,
  distance: Int,
) -> Int {
  let assert True = !list.is_empty(frontier)
  case
    list.any(frontier, fn(p) {
      case part {
        1 -> p == start
        _ -> dict.get(heights, p) == Ok(0)
      }
    })
  {
    True -> distance
    False -> {
      let next =
        list.flat_map(frontier, fn(p) {
          let assert Ok(height) = dict.get(heights, p)
          [#(p.0 + 1, p.1), #(p.0 - 1, p.1), #(p.0, p.1 + 1), #(p.0, p.1 - 1)]
          |> list.filter(fn(q) {
            case dict.get(heights, q) {
              Ok(h) -> h >= height - 1 && !dict.has_key(seen, q)
              Error(_) -> False
            }
          })
        })
        |> u.unique
      search(
        next,
        list.fold(next, seen, fn(seen, p) { dict.insert(seen, p, Nil) }),
        heights,
        start,
        part,
        distance + 1,
      )
    }
  }
}

pub fn solve(s: String, part: Int) -> String {
  let cells =
    u.lines(s)
    |> list.index_map(fn(row, y) {
      row |> string.to_graphemes |> list.index_map(fn(c, x) { #(#(x, y), c) })
    })
    |> list.flatten
  let assert [#(start, _)] = list.filter(cells, fn(c) { c.1 == "S" })
  let assert [#(end, _)] = list.filter(cells, fn(c) { c.1 == "E" })
  let heights =
    list.map(cells, fn(cell) {
      let c = case cell.1 {
        "S" -> "a"
        "E" -> "z"
        c -> c
      }
      let assert Ok(h) =
        u.find_index(
          string.to_graphemes("abcdefghijklmnopqrstuvwxyz"),
          fn(letter) { c == letter },
        )
      #(cell.0, h)
    })
    |> dict.from_list
  search([end], dict.from_list([#(end, Nil)]), heights, start, part, 0)
  |> int.to_string
}

pub fn self_test(part: Int) {
  let assert True =
    solve("SabcdefghijklmnopqrstuvwxyzE", part)
    == case part {
      1 -> "27"
      _ -> "26"
    }
  Nil
}
