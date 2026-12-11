import gleam/dict
import gleam/int
import gleam/list
import gleam/result
import gleam/string

fn ways(design, towels, memo) {
  case dict.get(memo, design) {
    Ok(n) -> #(n, memo)
    Error(_) -> {
      let #(n, memo) =
        list.fold(towels, #(0, memo), fn(acc, t) {
          let #(n, memo) = acc
          case string.starts_with(design, t) {
            False -> acc
            True -> {
              let #(w, memo) =
                ways(string.drop_start(design, string.length(t)), towels, memo)
              #(n + w, memo)
            }
          }
        })
      #(n, dict.insert(memo, design, n))
    }
  }
}

pub fn solve(text: String, part: Int) -> Int {
  let assert [head, body] =
    string.split(string.trim(string.replace(text, "\r", "")), "\n\n")
  let towels = string.split(head, ", ")
  let assert True = list.all(towels, fn(t) { !string.is_empty(t) })
  string.split(body, "\n")
  |> list.map(fn(d) {
    let #(n, _) = ways(d, towels, dict.from_list([#("", 1)]))
    case part == 1 {
      True ->
        case n > 0 {
          True -> 1
          False -> 0
        }
      False -> n
    }
  })
  |> list.fold(0, int.add)
}
