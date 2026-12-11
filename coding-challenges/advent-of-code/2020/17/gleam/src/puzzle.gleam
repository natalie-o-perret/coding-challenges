import gleam/dict.{type Dict}
import gleam/list
import gleam/result
import gleam/string

type Point =
  #(Int, Int, Int, Int)

fn evolve(active: Dict(Point, Nil), offsets: List(Point), cycles: Int) -> Int {
  case cycles {
    0 -> dict.size(active)
    _ -> {
      let counts =
        list.fold(dict.keys(active), dict.new(), fn(counts, p) {
          list.fold(offsets, counts, fn(counts, d) {
            let q = #(p.0 + d.0, p.1 + d.1, p.2 + d.2, p.3 + d.3)
            dict.insert(counts, q, result.unwrap(dict.get(counts, q), 0) + 1)
          })
        })
      let next =
        counts
        |> dict.to_list
        |> list.filter(fn(pair) {
          pair.1 == 3 || pair.1 == 2 && dict.has_key(active, pair.0)
        })
        |> list.map(fn(pair) { #(pair.0, Nil) })
        |> dict.from_list
      evolve(next, offsets, cycles - 1)
    }
  }
}

pub fn solve(source: String, dimensions: Int, cycles: Int) -> Int {
  let assert True = list.contains([3, 4], dimensions) && cycles >= 0
  let rows =
    source
    |> string.trim
    |> string.split("\n")
    |> list.map(fn(s) { string.to_graphemes(string.trim(s)) })
  let assert [first, ..] = rows
  let w = list.length(first)
  let assert True =
    w > 0
    && list.all(rows, fn(r) {
      list.length(r) == w && list.all(r, fn(c) { c == "." || c == "#" })
    })
  let active =
    rows
    |> list.index_map(fn(row, y) {
      list.index_map(row, fn(c, x) { #(c, #(x, y, 0, 0)) })
      |> list.filter(fn(p) { p.0 == "#" })
      |> list.map(fn(p) { #(p.1, Nil) })
    })
    |> list.flatten
    |> dict.from_list
  let ds = case dimensions {
    3 -> [0]
    _ -> [-1, 0, 1]
  }
  let offsets =
    list.flat_map([-1, 0, 1], fn(a) {
      list.flat_map([-1, 0, 1], fn(b) {
        list.flat_map([-1, 0, 1], fn(c) {
          list.map(ds, fn(d) { #(a, b, c, d) })
        })
      })
    })
    |> list.filter(fn(p) { p != #(0, 0, 0, 0) })
  evolve(active, offsets, cycles)
}

pub fn check() {
  let assert 112 = solve(".#.\n..#\n###", 3, 6)
  let assert 848 = solve(".#.\n..#\n###", 4, 6)
  let assert 0 = solve("#", 4, 6)
}
