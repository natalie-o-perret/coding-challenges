import aoc2022/util as u
import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string

fn segments(points: List(#(Int, Int))) -> List(#(Int, Int)) {
  case points {
    [a, b, ..rest] -> {
      let assert True = a.0 == b.0 || a.1 == b.1
      let cells =
        list.flat_map(u.range(int.min(a.0, b.0), int.max(a.0, b.0)), fn(x) {
          list.map(u.range(int.min(a.1, b.1), int.max(a.1, b.1)), fn(y) {
            #(x, y)
          })
        })
      list.append(cells, segments([b, ..rest]))
    }
    _ -> []
  }
}

fn fall(
  p: #(Int, Int),
  occupied: dict.Dict(#(Int, Int), Nil),
  bottom: Int,
  part: Int,
) -> Option(#(Int, Int)) {
  case part == 1 && p.1 > bottom {
    True -> None
    False -> {
      let next =
        list.find(
          [#(p.0, p.1 + 1), #(p.0 - 1, p.1 + 1), #(p.0 + 1, p.1 + 1)],
          fn(q) {
            !dict.has_key(occupied, q) && !{ part == 2 && q.1 == bottom + 2 }
          },
        )
      case next {
        Ok(q) -> fall(q, occupied, bottom, part)
        Error(_) -> Some(p)
      }
    }
  }
}

fn pour(
  occupied: dict.Dict(#(Int, Int), Nil),
  bottom: Int,
  part: Int,
  total: Int,
) -> Int {
  case dict.has_key(occupied, #(500, 0)) {
    True -> total
    False ->
      case fall(#(500, 0), occupied, bottom, part) {
        None -> total
        Some(p) -> pour(dict.insert(occupied, p, Nil), bottom, part, total + 1)
      }
  }
}

pub fn solve(s: String, part: Int) -> String {
  let rocks =
    u.lines(s)
    |> list.flat_map(fn(line) {
      line
      |> string.split(" -> ")
      |> list.map(fn(p) {
        let assert [x, y] = u.numbers(p)
        #(x, y)
      })
      |> segments
    })
  pour(
    rocks |> list.map(fn(p) { #(p, Nil) }) |> dict.from_list,
    rocks |> list.map(fn(p) { p.1 }) |> u.maximum,
    part,
    0,
  )
  |> int.to_string
}

pub fn self_test(part: Int) {
  let assert True =
    solve("500,2 -> 500,2", part)
    == case part {
      1 -> "0"
      _ -> "15"
    }
  Nil
}
