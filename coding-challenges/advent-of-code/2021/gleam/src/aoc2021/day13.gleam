import aoc2021/util as u
import gleam/dict
import gleam/int
import gleam/list
import gleam/string

pub fn solve(text: String, part: Int) -> String {
  let assert [dots, folds] = u.blocks(text)
  let points =
    u.lines(dots)
    |> list.map(fn(line) {
      let assert True = u.matches(line, "[0-9]+,[0-9]+")
      let assert [x, y] = u.ints(line)
      #(x, y)
    })
    |> u.set
  let folds =
    u.lines(folds)
    |> list.map(fn(line) {
      let assert True = u.matches(line, "fold along [xy]=[0-9]+")
      let assert [axis, n] =
        string.replace(line, "fold along ", "") |> string.split("=")
      #(axis, u.number(n))
    })
  let folds = case part {
    1 -> list.take(folds, 1)
    _ -> folds
  }
  let points =
    list.fold(folds, points, fn(points, fold) {
      dict.keys(points)
      |> list.map(fn(p) {
        let #(axis, n) = fold
        case axis, p {
          "x", #(x, y) if x > n -> #(2 * n - x, y)
          "y", #(x, y) if y > n -> #(x, 2 * n - y)
          _, _ -> p
        }
      })
      |> u.set
    })
  case part {
    1 -> int.to_string(dict.size(points))
    _ -> {
      let ps = dict.keys(points)
      let assert True = ps != [] && list.all(ps, fn(p) { p.0 >= 0 && p.1 >= 0 })
      let max_x = list.fold(ps, 0, fn(n, p) { int.max(n, p.0) })
      let max_y = list.fold(ps, 0, fn(n, p) { int.max(n, p.1) })
      list.map(u.range(0, max_y), fn(y) {
        list.map(u.range(0, max_x), fn(x) {
          case dict.has_key(points, #(x, y)) {
            True -> "#"
            False -> "."
          }
        })
        |> string.join("")
      })
      |> string.join("\n")
    }
  }
}

pub fn check() {
  let assert "1" = solve("0,0\n2,0\n\nfold along x=1", 1)
  let assert "#" = solve("0,0\n2,0\n\nfold along x=1", 2)
  let assert "1" = solve("0,0\r\n2,0\r\n\r\nfold along x=1\r\n", 1)
  let assert "#" = solve("0,0\r\n2,0\r\n\r\nfold along x=1\r\n", 2)
}
