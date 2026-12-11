import aoc2021/util as u
import gleam/dict.{type Dict}
import gleam/list

fn flash(
  grid: Dict(u.Point, Int),
  flashed: Dict(u.Point, Nil),
) -> #(Dict(u.Point, Int), Int) {
  case
    dict.to_list(grid)
    |> list.find(fn(p) { p.1 > 9 && !dict.has_key(flashed, p.0) })
  {
    Error(_) -> #(
      dict.map_values(grid, fn(p, n) {
        case dict.has_key(flashed, p) {
          True -> 0
          False -> n
        }
      }),
      dict.size(flashed),
    )
    Ok(#(p, _)) -> {
      let next =
        list.fold(u.around(p), grid, fn(g, q) {
          case dict.has_key(g, q) {
            True -> u.add(g, q, 1)
            False -> g
          }
        })
      flash(next, dict.insert(flashed, p, Nil))
    }
  }
}

fn run(
  grid: Dict(u.Point, Int),
  part: Int,
  n: Int,
  total: Int,
  seen: Dict(Dict(u.Point, Int), Nil),
) -> Int {
  case part == 1 && n == 100 {
    True -> total
    False -> {
      let assert True = part == 1 || !dict.has_key(seen, grid)
      let #(next, flashes) =
        flash(dict.map_values(grid, fn(_, n) { n + 1 }), dict.new())
      case part == 2 && flashes == dict.size(grid) {
        True -> n + 1
        False ->
          run(next, part, n + 1, total + flashes, dict.insert(seen, grid, Nil))
      }
    }
  }
}

pub fn solve(text: String, part: Int) -> Int {
  let #(_, _, grid) = u.digit_grid(text, "0123456789")
  run(grid, part, 0, 0, dict.new())
}

pub fn check() {
  let assert 10 = solve("0", 1)
  let assert 10 = solve("0", 2)
}
