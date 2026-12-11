import aoc2021/util as u
import gleam/dict
import gleam/int
import gleam/list

pub fn solve(text: String, part: Int) -> Int {
  let #(_, _, heights) = u.digit_grid(text, "0123456789")
  let lows =
    dict.keys(heights)
    |> list.filter(fn(p) {
      list.all(u.neighbours(p), fn(q) {
        u.get(heights, p, 10) < u.get(heights, q, 10)
      })
    })
  case part {
    1 -> lows |> list.map(fn(p) { u.get(heights, p, 0) + 1 }) |> int.sum
    _ -> {
      let low_set = u.set(lows)
      let cells =
        dict.to_list(heights)
        |> list.filter(fn(p) { p.1 < 9 })
        |> list.sort(fn(a, b) { int.compare(a.1, b.1) })
      let owners =
        list.fold(cells, dict.new(), fn(owners, cell) {
          let #(p, h) = cell
          let owner = case dict.has_key(low_set, p) {
            True -> p
            False -> {
              let inherited =
                u.neighbours(p)
                |> list.filter(fn(q) { u.get(heights, q, 10) < h })
                |> list.map(fn(q) {
                  let assert Ok(owner) = dict.get(owners, q)
                  owner
                })
                |> list.unique
              let assert [owner] = inherited
              owner
            }
          }
          dict.insert(owners, p, owner)
        })
      let sizes =
        dict.values(owners)
        |> u.frequencies
        |> dict.values
        |> list.sort(fn(a, b) { int.compare(b, a) })
      let assert [a, b, c, ..] = sizes
      a * b * c
    }
  }
}

pub fn check() {
  let assert 8 = solve("219\n398\n985", 1)
  let assert 1 = solve("09090", 2)
  let assert 3 = solve("01221012210", 1)
  let assert 45 = solve("01221012210", 2)
}
