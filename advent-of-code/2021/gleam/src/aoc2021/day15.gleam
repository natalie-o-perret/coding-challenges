import aoc2021/util as u
import gleam/list

pub fn solve(text: String, tiles: Int) -> Int {
  let #(w, h, grid) = u.digit_grid(text, "123456789")
  let width = w * tiles
  let height = h * tiles
  u.dijkstra(#(0, 0), fn(p) { p == #(width - 1, height - 1) }, fn(p) {
    u.neighbours(p)
    |> list.filter(fn(q) { q.0 >= 0 && q.1 >= 0 && q.0 < width && q.1 < height })
    |> list.map(fn(q) {
      let base = u.get(grid, #(q.0 % w, q.1 % h), 0)
      #(q, 1 + { base - 1 + q.0 / w + q.1 / h } % 9)
    })
  })
}

pub fn check() {
  let assert 6 = solve("12\n34", 1)
  let assert 0 = solve("8", 1)
}
