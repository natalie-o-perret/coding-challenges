import aoc2022/util as u
import gleam/dict
import gleam/int
import gleam/list
import gleam/string

fn ray(
  grid: dict.Dict(#(Int, Int), Int),
  x: Int,
  y: Int,
  dx: Int,
  dy: Int,
) -> List(Int) {
  case dict.get(grid, #(x + dx, y + dy)) {
    Error(_) -> []
    Ok(n) -> [n, ..ray(grid, x + dx, y + dy, dx, dy)]
  }
}

fn viewing(xs: List(Int), height: Int) -> Int {
  case xs {
    [] -> 0
    [x, ..rest] ->
      case x >= height {
        True -> 1
        False -> 1 + viewing(rest, height)
      }
  }
}

pub fn solve(s: String, part: Int) -> String {
  let grid =
    u.lines(s)
    |> list.index_map(fn(row, y) {
      row
      |> string.to_graphemes
      |> list.index_map(fn(c, x) { #(#(x, y), u.number(c)) })
    })
    |> list.flatten
    |> dict.from_list
  let scores =
    dict.to_list(grid)
    |> list.map(fn(cell) {
      let #(#(x, y), height) = cell
      let rays =
        list.map([#(1, 0), #(-1, 0), #(0, 1), #(0, -1)], fn(d) {
          ray(grid, x, y, d.0, d.1)
        })
      case part {
        1 ->
          case list.any(rays, fn(xs) { list.all(xs, fn(n) { n < height }) }) {
            True -> 1
            False -> 0
          }
        _ -> list.map(rays, viewing(_, height)) |> u.product
      }
    })
  case part {
    1 -> u.sum(scores)
    _ -> u.maximum(scores)
  }
  |> int.to_string
}

pub fn self_test(part: Int) {
  let assert True =
    solve("30373\n25512\n65332\n33549\n35390", part)
    == case part {
      1 -> "21"
      _ -> "8"
    }
  Nil
}
