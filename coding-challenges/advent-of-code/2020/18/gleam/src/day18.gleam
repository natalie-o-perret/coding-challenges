import gleam/int
import gleam/list
import gleam/string

type Token {
  Number(Int)
  Plus
  Times
  Open
  Close
}

fn digit(c: String) -> Bool {
  list.contains(["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"], c)
}

fn number(chars: List(String), value: Int) -> #(Int, List(String)) {
  case chars {
    [c, ..rest] ->
      case digit(c) {
        True -> {
          let assert Ok(n) = int.parse(c)
          number(rest, value * 10 + n)
        }
        False -> #(value, chars)
      }
    [] -> #(value, [])
  }
}

fn tokens(chars: List(String)) -> List(Token) {
  case chars {
    [] -> []
    [c, ..rest] ->
      case c {
        " " | "\t" | "\r" -> tokens(rest)
        "+" -> [Plus, ..tokens(rest)]
        "*" -> [Times, ..tokens(rest)]
        "(" -> [Open, ..tokens(rest)]
        ")" -> [Close, ..tokens(rest)]
        _ -> {
          let assert True = digit(c) as "Invalid arithmetic token"
          let #(n, rest) = number(chars, 0)
          [Number(n), ..tokens(rest)]
        }
      }
  }
}

fn expression(
  tokens: List(Token),
  minimum: Int,
  advanced: Bool,
) -> #(Int, List(Token)) {
  let #(value, rest) = case tokens {
    [Number(n), ..rest] -> #(n, rest)
    [Open, ..rest] -> {
      let #(n, rest) = expression(rest, 0, advanced)
      let assert [Close, ..rest] = rest as "Missing parenthesis"
      #(n, rest)
    }
    _ -> panic as "Expected operand"
  }
  operators(value, rest, minimum, advanced)
}

fn operators(
  value: Int,
  tokens: List(Token),
  minimum: Int,
  advanced: Bool,
) -> #(Int, List(Token)) {
  case tokens {
    [Plus, ..rest] -> operation(value, tokens, rest, minimum, advanced, True)
    [Times, ..rest] -> operation(value, tokens, rest, minimum, advanced, False)
    _ -> #(value, tokens)
  }
}

fn operation(
  value: Int,
  original: List(Token),
  rest: List(Token),
  minimum: Int,
  advanced: Bool,
  plus: Bool,
) -> #(Int, List(Token)) {
  let precedence = case advanced && plus {
    True -> 2
    False -> 1
  }
  case precedence < minimum {
    True -> #(value, original)
    False -> {
      let #(right, rest) = expression(rest, precedence + 1, advanced)
      let value = case plus {
        True -> value + right
        False -> value * right
      }
      operators(value, rest, minimum, advanced)
    }
  }
}

pub fn solve(source: String, part: Int) -> String {
  let lines = source |> string.trim_end |> string.split("\n")
  let assert True = list.all(lines, fn(line) { string.trim(line) != "" })
  lines
  |> list.map(fn(line) {
    let #(value, rest) =
      expression(tokens(string.to_graphemes(line)), 0, part == 2)
    let assert [] = rest as "Trailing arithmetic tokens"
    value
  })
  |> list.fold(0, fn(a, b) { a + b })
  |> int.to_string
}

pub fn check() {
  let assert "71" = solve("1 + 2 * 3 + 4 * 5 + 6", 1)
  let assert "231" = solve("1 + 2 * 3 + 4 * 5 + 6", 2)
  let assert "84" = solve("12 * (3 + 4)", 2)
}
