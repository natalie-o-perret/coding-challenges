import aoc
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn require(condition: Bool) {
  let assert True = condition
  Nil
}

fn number(s: String) -> Int {
  let assert Ok(n) = int.parse(s)
  n
}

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

fn get(d: Dict(k, v), key: k) -> v {
  let assert Ok(v) = dict.get(d, key)
  v
}

fn execute(
  line: String,
  state: #(Dict(String, Int), Int),
) -> #(Dict(String, Int), Int) {
  let assert [name, operation, amount, "if", condition, comparison, value] =
    words(line)
  require(operation == "inc" || operation == "dec")
  let registers = case dict.has_key(state.0, name) {
    True -> state.0
    False -> dict.insert(state.0, name, 0)
  }
  let registers = case dict.has_key(registers, condition) {
    True -> registers
    False -> dict.insert(registers, condition, 0)
  }
  let a = get(registers, condition)
  let b = number(value)
  let yes = case comparison {
    ">" -> a > b
    "<" -> a < b
    ">=" -> a >= b
    "<=" -> a <= b
    "==" -> a == b
    "!=" -> a != b
    _ -> panic as "invalid comparison"
  }
  let amount = number(amount)
  let next =
    get(registers, name)
    + case yes {
      False -> 0
      True ->
        case operation {
          "inc" -> amount
          _ -> 0 - amount
        }
    }
  #(dict.insert(registers, name, next), int.max(state.1, next))
}

fn solve(source: String, part: Int) -> String {
  let #(registers, highest) =
    list.fold(lines(source), #(dict.new(), 0), fn(state, line) {
      execute(line, state)
    })
  case part {
    1 ->
      case dict.values(registers) {
        [] -> 0
        [first, ..rest] -> list.fold(rest, first, int.max)
      }
    _ -> highest
  }
  |> int.to_string
}

pub fn main() {
  let assert "0" = solve("a dec 1 if b == 0", 2)
  let assert "5" = solve("a inc 5 if a == 0\na dec 10 if a == 5", 2)

  let assert "10" =
    solve(
      "b inc 5 if a > 1\na inc 1 if b < 5\nc dec -10 if a >= 1\nc inc -20 if c == 10",
      2,
    )
  io.println("Gleam: " <> solve(aoc.read_input(), 2))
}
