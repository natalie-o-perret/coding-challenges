import aoc2021/util as u
import gleam/dict.{type Dict}
import gleam/list
import gleam/string

fn enhance(
  pixels: Dict(u.Point, Nil),
  background: Bool,
  algorithm: Dict(Int, Bool),
  steps: Int,
) -> Result(Int, Nil) {
  case steps {
    0 ->
      case background {
        True -> Error(Nil)
        False -> Ok(dict.size(pixels))
      }
    _ -> {
      let index = case background {
        True -> 511
        False -> 0
      }
      let next_background = u.get(algorithm, index, False)
      let candidates =
        dict.keys(pixels) |> list.flat_map(u.around) |> u.set |> dict.keys
      let next =
        list.filter(candidates, fn(p) {
          let index =
            list.fold(u.around(p), 0, fn(index, q) {
              index
              * 2
              + case background != dict.has_key(pixels, q) {
                True -> 1
                False -> 0
              }
            })
          next_background != u.get(algorithm, index, False)
        })
        |> u.set
      enhance(next, next_background, algorithm, steps - 1)
    }
  }
}

pub fn count_lit(text: String, steps: Int) -> Result(Int, Nil) {
  let assert [algorithm, image] = u.blocks(text)
  let assert True = u.matches(algorithm, "[.#]{512}")
  let algorithm =
    string.to_graphemes(algorithm)
    |> list.index_map(fn(c, i) { #(i, c == "#") })
    |> dict.from_list
  let #(_, _, grid) = u.grid(image, ".#")
  let pixels =
    dict.to_list(grid)
    |> list.filter(fn(p) { p.1 == "#" })
    |> list.map(fn(p) { p.0 })
    |> u.set
  enhance(pixels, False, algorithm, steps)
}

pub fn solve(text: String, steps: Int) -> Int {
  let assert Ok(n) = count_lit(text, steps)
  n
}

pub fn check() {
  let identity =
    u.range(0, 511)
    |> list.map(fn(i) {
      case i / 16 % 2 == 1 {
        True -> "#"
        False -> "."
      }
    })
    |> string.join("")
  let toggle = "#" <> string.repeat(".", 511)
  let assert 2 = solve(identity <> "\n\n#.#", 50)
  let assert Ok(0) = count_lit(toggle <> "\n\n.", 2)
  let assert Error(Nil) = count_lit(toggle <> "\n\n.", 1)
  let assert Error(Nil) = count_lit(string.repeat("#", 512) <> "\n\n.", 2)
  let assert 0 = solve(string.repeat(".", 512) <> "\r\n\r\n#\r\n", 2)
  let assert 0 = solve(string.repeat(".", 512) <> "\r\n\r\n#\r\n", 50)
}
