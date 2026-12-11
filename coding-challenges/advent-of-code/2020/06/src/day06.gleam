import gleam/list
import gleam/set
import gleam/string

pub fn solve(text: String, part: Int) -> Int {
  text
  |> string.replace("\r\n", "\n")
  |> string.trim
  |> string.split("\n\n")
  |> list.filter(fn(b) { b != "" })
  |> list.fold(0, fn(total, block) {
    let people =
      block
      |> string.split("\n")
      |> list.map(fn(p) {
        let chars = string.to_graphemes(p)
        let assert True =
          chars != []
          && list.all(chars, fn(c) {
            string.contains("abcdefghijklmnopqrstuvwxyz", c)
          })
        set.from_list(chars)
      })
    let assert [first, ..rest] = people
    let answers =
      list.fold(rest, first, fn(a, b) {
        case part {
          1 -> set.union(a, b)
          _ -> set.intersection(a, b)
        }
      })
    total + set.size(answers)
  })
}
