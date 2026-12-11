import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string

fn search(
  front: List(#(Int, Int, String)),
  back: List(#(Int, Int, String)),
  code: String,
  longest: Bool,
  best: Option(String),
) -> String {
  case front {
    [] ->
      case back {
        [] -> {
          let assert Some(answer) = best
          answer
        }
        _ -> search(list.reverse(back), [], code, longest, best)
      }
    [#(3, 3, path), ..rest] ->
      case longest {
        False -> path
        True ->
          search(
            rest,
            back,
            code,
            longest,
            Some(int.to_string(string.length(path))),
          )
      }
    [#(x, y, path), ..rest] -> {
      let hash = aoc.md5(code <> path) |> string.to_graphemes |> list.take(4)
      let next =
        list.zip(hash, [
          #(0, -1, "U"),
          #(0, 1, "D"),
          #(-1, 0, "L"),
          #(1, 0, "R"),
        ])
        |> list.filter_map(fn(pair) {
          let #(door, #(dx, dy, c)) = pair
          let xx = x + dx
          let yy = y + dy
          case
            list.contains(["b", "c", "d", "e", "f"], door)
            && xx >= 0
            && xx < 4
            && yy >= 0
            && yy < 4
          {
            True -> Ok(#(xx, yy, path <> c))
            False -> Error(Nil)
          }
        })
      search(
        rest,
        list.fold(next, back, fn(acc, s) { [s, ..acc] }),
        code,
        longest,
        best,
      )
    }
  }
}

fn solve(code: String, longest: Bool) -> String {
  let assert True =
    code != "" && !string.contains(code, " ") && !string.contains(code, "\n")
  search([#(0, 0, "")], [], code, longest, None)
}

pub fn main() {
  let assert "DDRRRD" = solve("ihgpwlah", False)
  let assert "370" = solve("ihgpwlah", True)
  io.println("Gleam: " <> solve(string.trim(aoc.read_input()), False))
}
