import aoc
import gleam/io
import gleam/list
import gleam/string

fn has_two_pairs(letters: List(Int), pairs: List(Int)) -> Bool {
  case letters {
    [a, b, ..rest] if a == b ->
      has_two_pairs(rest, case list.contains(pairs, a) {
        True -> pairs
        False -> [a, ..pairs]
      })
    [_, ..rest] -> has_two_pairs(rest, pairs)
    [] -> list.length(pairs) >= 2
  }
}

fn has_straight(letters: List(Int)) -> Bool {
  case letters {
    [a, b, c, ..] if a + 1 == b && b + 1 == c -> True
    [_, ..rest] -> has_straight(rest)
    [] -> False
  }
}

fn forbidden(letter: Int) -> Bool {
  letter == 105 || letter == 111 || letter == 108
}

fn valid(letters: List(Int)) -> Bool {
  !list.any(letters, forbidden)
  && has_straight(letters)
  && has_two_pairs(letters, [])
}

fn carry(reversed: List(Int)) -> List(Int) {
  case reversed {
    [] -> panic as "No next eight-letter password"
    [122, ..rest] -> [97, ..carry(rest)]
    [letter, ..rest] -> [letter + 1, ..rest]
  }
}

fn skip_forbidden(letters: List(Int)) -> List(Int) {
  case letters {
    [] -> []
    [letter, ..rest] ->
      case forbidden(letter) {
        True -> [letter + 1, ..list.repeat(97, list.length(rest))]
        False -> [letter, ..skip_forbidden(rest)]
      }
  }
}

fn search(letters: List(Int)) -> List(Int) {
  let candidate =
    letters |> list.reverse |> carry |> list.reverse |> skip_forbidden
  case valid(candidate) {
    True -> candidate
    False -> search(candidate)
  }
}

fn codes(text: String) -> List(Int) {
  text |> string.to_utf_codepoints |> list.map(string.utf_codepoint_to_int)
}

fn next_password(password: String) -> String {
  let letters = codes(password)
  let assert True =
    list.length(letters) == 8
    && list.all(letters, fn(c) { c >= 97 && c <= 122 })
  search(letters)
  |> list.map(fn(c) {
    let assert Ok(letter) = string.utf_codepoint(c)
    letter
  })
  |> string.from_utf_codepoints
}

pub fn main() {
  let assert False = has_two_pairs(codes("aaaa"), [])
  let assert False = valid(codes("abcaaaaa"))
  let assert False = valid(codes("hijklmmn"))
  let assert "abcdffaa" = next_password("abcdefgh")
  let assert "abcdffbb" = next_password("abcdffaa")
  let assert "ghjaabcc" = next_password("ghijklmn")
  io.println(
    "Gleam: " <> next_password(next_password(string.trim(aoc.read_input()))),
  )
}
