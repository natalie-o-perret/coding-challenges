import gleam/dict
import gleam/int
import gleam/list
import gleam/string

fn advance(state, w, h) {
  let cells = state |> list.index_map(fn(c, i) { #(i, c) }) |> dict.from_list
  list.index_map(state, fn(c, i) {
    let x = i % w
    let y = i / w
    let neighbours =
      int.range(int.max(0, y - 1), int.min(h, y + 2), [], fn(acc, ny) {
        int.range(int.max(0, x - 1), int.min(w, x + 2), acc, fn(acc, nx) {
          case nx == x && ny == y {
            True -> acc
            False -> {
              let assert Ok(n) = dict.get(cells, ny * w + nx)
              [n, ..acc]
            }
          }
        })
      })
    let trees = list.count(neighbours, fn(n) { n == "|" })
    let yards = list.count(neighbours, fn(n) { n == "#" })
    case c {
      "." if trees >= 3 -> "|"
      "|" if yards >= 3 -> "#"
      "#" if trees == 0 || yards == 0 -> "."
      _ -> c
    }
  })
}

fn run(state, w, h, t, minutes, seen) {
  case t == minutes {
    True ->
      list.count(state, fn(c) { c == "|" })
      * list.count(state, fn(c) { c == "#" })
    False -> {
      let skip = case dict.get(seen, state) {
        Ok(old) -> {
          let period = t - old
          { minutes - t } / period * period
        }
        Error(_) -> 0
      }
      case skip > 0 {
        True -> run(state, w, h, t + skip, minutes, seen)
        False ->
          run(
            advance(state, w, h),
            w,
            h,
            t + 1,
            minutes,
            dict.insert(seen, state, t),
          )
      }
    }
  }
}

pub fn solve(source: String, minutes: Int) -> Int {
  let assert True = minutes >= 0
  let rows =
    source
    |> string.trim
    |> string.split("\n")
    |> list.map(fn(r) { r |> string.trim_end |> string.to_graphemes })
  let assert [first, ..] = rows
  let w = list.length(first)
  let assert True =
    w > 0
    && list.all(rows, fn(r) {
      list.length(r) == w
      && list.all(r, fn(c) { c == "." || c == "|" || c == "#" })
    })
  run(list.flatten(rows), w, list.length(rows), 0, minutes, dict.new())
}

pub fn check() {
  let cycle =
    "#....|..|.|.\n..|.#.#||...\n..#|.|..|#|#\n#..##|||.#|.\n...|#|||#...\n|||#||##|#..\n#....|.||###\n|||||||##.#|\n.#|.|.#.|###\n.|.|.#.|#...\n....|.||..||\n.|##.#||.|||"
  let assert 160 = solve(cycle, 10)
  let assert 360 = solve(cycle, 1_000_000_000)
  let assert 1147 =
    solve(
      ".#.#...|#.\n.....#|##|\n.|..|...#.\n..|#.....#\n#.#|||#|#|\n...#.||...\n.|....|...\n||...#|.#|\n|.||||..|.\n...#.|..|.",
      10,
    )
  let assert 0 = solve(".|\n#.", 1_000_000_000)
}
