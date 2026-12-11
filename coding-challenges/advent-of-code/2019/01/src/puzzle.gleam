import gleam/int
import gleam/list
import gleam/string

fn fuel(mass: Int, part: Int, total: Int) -> Int {
  let next = mass / 3 - 2
  case part, next > 0 {
    1, _ -> next
    _, False -> total
    _, True -> fuel(next, part, total + next)
  }
}

pub fn solve(text: String, part: Int) -> String {
  text
  |> string.replace("\n", " ")
  |> string.replace("\r", " ")
  |> string.replace("\t", " ")
  |> string.split(" ")
  |> list.filter(fn(s) { s != "" })
  |> list.fold(0, fn(total, token) {
    let assert Ok(mass) = int.parse(token)
    let assert True = mass >= 0
    total + fuel(mass, part, 0)
  })
  |> int.to_string
}

pub fn check() -> Bool {
  solve("12 14 1969 100756", 1) == "34241"
  && solve("12 14 1969 100756", 2) == "51316"
  && solve("0 2", 2) == "0"
  && solve("2", 1) == "-2"
}
