import gleam/int
import gleam/list
import gleam/string

pub fn decode(text: String, width: Int, height: Int, part: Int) -> String {
  let digits = text |> string.trim |> string.to_graphemes
  let size = width * height
  let assert True = !list.is_empty(digits) && list.length(digits) % size == 0
  let assert True =
    list.all(digits, fn(c) {
      case int.parse(c) {
        Ok(n) -> n >= 0 && n <= 9
        Error(_) -> False
      }
    })
  let layers = list.sized_chunk(digits, size)
  case part {
    1 -> {
      let assert Ok(layer) =
        list.reduce(layers, fn(a, b) {
          case
            list.count(b, fn(c) { c == "0" })
            < list.count(a, fn(c) { c == "0" })
          {
            True -> b
            False -> a
          }
        })
      int.to_string(
        list.count(layer, fn(c) { c == "1" })
        * list.count(layer, fn(c) { c == "2" }),
      )
    }
    _ ->
      layers
      |> list.transpose
      |> list.map(fn(column) {
        let pixel = case list.find(column, fn(c) { c != "2" }) {
          Ok(c) -> c
          Error(_) -> "2"
        }
        case pixel {
          "1" -> "#"
          "0" | "2" -> " "
          _ -> panic as "invalid visible pixel"
        }
      })
      |> list.sized_chunk(width)
      |> list.map(fn(row) { string.join(row, "") })
      |> string.join("\n")
  }
}

pub fn solve(text: String, part: Int) -> String {
  decode(text, 25, 6, part)
}

pub fn check() -> Bool {
  decode("123456789012", 3, 2, 1) == "1"
  && decode("0222112222120000", 2, 2, 2) == " #\n# "
}
