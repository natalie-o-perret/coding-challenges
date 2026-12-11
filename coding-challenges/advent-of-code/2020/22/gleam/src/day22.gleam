import gleam/int
import gleam/list
import gleam/set.{type Set}
import gleam/string

fn game(
  left: List(Int),
  right: List(Int),
  recursive: Bool,
  seen: Set(#(List(Int), List(Int))),
) -> #(Int, List(Int)) {
  case left, right {
    [], _ -> #(2, right)
    _, [] -> #(1, left)
    [a, ..l], [b, ..r] ->
      case set.contains(seen, #(left, right)) {
        True -> {
          let assert True = recursive as "Non-terminating ordinary combat"
          #(1, left)
        }
        False -> {
          let seen = set.insert(seen, #(left, right))
          let winner = case
            recursive && a <= list.length(l) && b <= list.length(r)
          {
            True -> game(list.take(l, a), list.take(r, b), True, set.new()).0
            False ->
              case a > b {
                True -> 1
                False -> 2
              }
          }
          case winner {
            1 -> game(list.append(l, [a, b]), r, recursive, seen)
            _ -> game(l, list.append(r, [b, a]), recursive, seen)
          }
        }
      }
  }
}

fn deck(block: String, header: String) -> List(Int) {
  let assert [found, ..cards] = string.split(block, "\n")
  let assert True = found == header && !list.is_empty(cards)
  list.map(cards, fn(s) {
    let assert True =
      s != ""
      && list.all(string.to_utf_codepoints(s), fn(cp) {
        let c = string.utf_codepoint_to_int(cp)
        c >= 48 && c <= 57
      })
    let assert Ok(n) = int.parse(s)
    let assert True = n > 0
    n
  })
}

pub fn solve(source: String, part: Int) -> String {
  let assert [a, b] =
    source
    |> string.replace("\r\n", "\n")
    |> string.trim
    |> string.split("\n\n")
  let a = deck(a, "Player 1:")
  let b = deck(b, "Player 2:")
  let cards = list.append(a, b)
  let assert True = set.size(set.from_list(cards)) == list.length(cards)
  game(a, b, part == 2, set.new()).1
  |> list.reverse
  |> list.index_map(fn(card, i) { card * { i + 1 } })
  |> list.fold(0, fn(a, b) { a + b })
  |> int.to_string
}

pub fn check() {
  let text = "Player 1:\n9\n2\n6\n3\n1\n\nPlayer 2:\n5\n8\n4\n7\n10"
  let assert "306" = solve(text, 1)
  let assert "291" = solve(text, 2)
  let assert #(1, _) = game([43, 19], [2, 29, 14], True, set.new())
}
