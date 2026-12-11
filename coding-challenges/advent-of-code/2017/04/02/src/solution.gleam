import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn words(s: String) -> List(String) {
  s
  |> string.replace("\t", " ")
  |> string.replace("\r", " ")
  |> string.replace("\n", " ")
  |> string.split(" ")
  |> list.filter(fn(w) { w != "" })
}

fn lines(s: String) -> List(String) {
  s |> string.trim |> string.split("\n")
}

fn solve(source: String, part: Int) -> String {
  lines(source)
  |> list.count(fn(line) {
    let ws =
      words(line)
      |> list.map(fn(w) {
        case part {
          1 -> w
          _ ->
            string.to_graphemes(w) |> list.sort(string.compare) |> string.concat
        }
      })
    list.length(ws) == list.length(list.unique(ws))
  })
  |> int.to_string
}

pub fn main() {
  let assert "1" = solve("abc bca\nfoo bar\nx x\nabc cab bca", 2)

  let assert "2" =
    solve("aa bb cc dd ee\naa bb cc dd aa\naa bb cc dd aaa\nabc bca", 2)
  io.println("Gleam: " <> solve(aoc.read_input(), 2))
}
