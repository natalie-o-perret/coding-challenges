import aoc2021/util as u
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string

pub fn velocities(text: String) -> Result(Dict(#(Int, Int), Nil), Nil) {
  let assert True =
    u.matches(
      string.trim(text),
      "target area: x=-?[0-9]+\\.\\.-?[0-9]+, y=-?[0-9]+\\.\\.-?[0-9]+",
    )
  let assert [xl, xh, yl, yh] = u.ints(text)
  let assert True = xl <= xh && yl <= yh
  let vxs = u.range(int.min(xl, 0), int.max(xh, 0))
  let tails =
    list.any(vxs, fn(v) {
      let stop =
        u.sign(v) * int.absolute_value(v) * { int.absolute_value(v) + 1 } / 2
      stop >= xl && stop <= xh
    })
  case tails && yl <= 0 && yh >= 0 {
    True -> Error(Nil)
    False -> {
      // At nonzero y, an integer hit time divides 2y.
      let limit = case tails {
        True -> 2 * int.max(int.absolute_value(yl), int.absolute_value(yh))
        False -> int.max(int.absolute_value(xl), int.absolute_value(xh))
      }
      let hits =
        list.fold(u.range(1, limit), dict.new(), fn(hits, t) {
          let fall = t * { t - 1 } / 2
          let low = u.ceil_div(yl + fall, t)
          let high = u.floor_div(yh + fall, t)
          list.fold(vxs, hits, fn(hits, vx) {
            let n = int.min(t, int.absolute_value(vx))
            let x =
              u.sign(vx) * { n * int.absolute_value(vx) - n * { n - 1 } / 2 }
            case x >= xl && x <= xh {
              False -> hits
              True ->
                list.fold(u.range(low, high), hits, fn(hits, vy) {
                  dict.insert(hits, #(vx, vy), Nil)
                })
            }
          })
        })
      Ok(hits)
    }
  }
}

pub fn solve(text: String, part: Int) -> Int {
  let assert Ok(hits) = velocities(text)
  case part {
    2 -> dict.size(hits)
    _ -> {
      let assert True = dict.size(hits) > 0
      dict.keys(hits)
      |> list.fold(0, fn(best, v) {
        let height = case v.1 > 0 {
          True -> v.1 * { v.1 + 1 } / 2
          False -> 0
        }
        int.max(best, height)
      })
    }
  }
}

pub fn check() {
  let assert 45 = solve("target area: x=20..30, y=-10..-5", 1)
  let assert 112 = solve("target area: x=-30..-20, y=-10..-5", 2)
  let assert 1 = solve("target area: x=2..2, y=0..0", 2)
  let assert 6 = solve("target area: x=1..1, y=2..3", 1)
  let assert Error(Nil) = velocities("target area: x=1..1, y=0..0")
}
