import gleam/dict
import gleam/int
import gleam/list
import gleam/string

fn stones(v, n, memo) {
  case n == 0 {
    True -> #(1, memo)
    False ->
      case dict.get(memo, #(v, n)) {
        Ok(answer) -> #(answer, memo)
        Error(_) -> {
          let text = int.to_string(v)
          let half = string.length(text) / 2
          let #(answer, memo) = case v == 0, string.length(text) % 2 == 0 {
            True, _ -> stones(1, n - 1, memo)
            _, True -> {
              let assert Ok(a) = int.parse(string.slice(text, 0, half))
              let assert Ok(b) = int.parse(string.drop_start(text, half))
              let #(aa, memo) = stones(a, n - 1, memo)
              let #(bb, memo) = stones(b, n - 1, memo)
              #(aa + bb, memo)
            }
            _, _ -> stones(v * 2024, n - 1, memo)
          }
          #(answer, dict.insert(memo, #(v, n), answer))
        }
      }
  }
}

pub fn solve(source: String, steps: Int) -> Int {
  let fields =
    source
    |> string.replace("\n", " ")
    |> string.replace("\r", " ")
    |> string.replace("\t", " ")
    |> string.split(" ")
    |> list.filter(fn(s) { !string.is_empty(s) })
  let assert False = list.is_empty(fields)
  list.fold(fields, #(0, dict.new()), fn(acc, text) {
    let assert True =
      string.to_graphemes(text)
      |> list.all(fn(c) {
        case int.parse(c) {
          Ok(n) -> n >= 0 && n <= 9
          Error(_) -> False
        }
      })
    let assert Ok(v) = int.parse(text)
    let #(n, memo) = stones(v, steps, acc.1)
    #(acc.0 + n, memo)
  }).0
}

pub fn check() {
  let assert 55_312 = solve("125 17", 25)
  let assert 65_601_038_650_482 = solve("125 17", 75)
  let assert 2 = solve("1000", 1)
}
