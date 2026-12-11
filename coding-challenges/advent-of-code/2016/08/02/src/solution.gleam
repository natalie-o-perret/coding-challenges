import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn at(items: List(a), index: Int) -> a {
  case items, index {
    [v, ..], 0 -> v
    [_, ..rest], n if n > 0 -> at(rest, n - 1)
    _, _ -> panic as "index out of bounds"
  }
}

fn range(start: Int, end: Int) -> List(Int) {
  case start > end {
    True -> []
    False -> [start, ..range(start + 1, end)]
  }
}

fn number(s: String) -> Int {
  let assert Ok(n) = int.parse(s)
  let assert True = n >= 0
  n
}

fn modulo(a: Int, b: Int) -> Int {
  let assert Ok(n) = int.modulo(a, b)
  n
}

fn display(source: String, width: Int, height: Int) -> List(Bool) {
  source
  |> string.trim
  |> string.split("\n")
  |> list.fold(list.repeat(False, width * height), fn(p, line) {
    case string.split(string.trim(line), " ") {
      ["rect", size] -> {
        let assert [a, b] = string.split(size, "x")
        let a = number(a)
        let b = number(b)
        let assert True = a <= width && b <= height
        list.index_map(p, fn(old, i) {
          old || modulo(i, width) < a && i / width < b
        })
      }
      ["rotate", axis, arg, "by", shift] -> {
        let assert [coordinate, position] = string.split(arg, "=")
        let pos = number(position)
        let shift = number(shift)
        case #(axis, coordinate) {
          #("row", "y") -> {
            let assert True = pos < height
            list.index_map(p, fn(old, i) {
              case i / width == pos {
                True ->
                  at(
                    p,
                    pos
                      * width
                      + modulo(
                      modulo(i, width) - modulo(shift, width) + width,
                      width,
                    ),
                  )
                False -> old
              }
            })
          }
          #("column", "x") -> {
            let assert True = pos < width
            list.index_map(p, fn(old, i) {
              case modulo(i, width) == pos {
                True ->
                  at(
                    p,
                    modulo(i / width - modulo(shift, height) + height, height)
                      * width
                      + pos,
                  )
                False -> old
              }
            })
          }
          _ -> panic as "invalid axis"
        }
      }
      _ -> panic as "invalid instruction"
    }
  })
}

fn solve(source: String, part: Int) -> String {
  let p = display(source, 50, 6)
  case part {
    1 -> p |> list.filter(fn(b) { b }) |> list.length |> int.to_string
    _ ->
      range(0, 5)
      |> list.map(fn(y) {
        range(0, 49)
        |> list.map(fn(x) {
          case at(p, y * 50 + x) {
            True -> "#"
            False -> "."
          }
        })
        |> string.join("")
      })
      |> string.join("\n")
  }
}

pub fn main() {
  let assert True =
    solve(
      "rect 3x2\nrotate column x=1 by 1\nrotate row y=0 by 4\nrotate column x=1 by 1",
      2,
    )
    == at(
      [
        "6",
        "....#.#...........................................\n#.#...............................................\n.#................................................\n.#................................................\n..................................................\n..................................................",
      ],
      2 - 1,
    )
  let assert True =
    display(
      "rect 3x2\nrotate column x=1 by 1\nrotate row y=0 by 4\nrotate column x=1 by 1",
      7,
      3,
    )
    == list.flat_map([".#..#.#", "#.#....", ".#....."], fn(row) {
      row |> string.to_graphemes |> list.map(fn(c) { c == "#" })
    })
  io.println("Gleam: " <> solve(aoc.read_input(), 2))
}
