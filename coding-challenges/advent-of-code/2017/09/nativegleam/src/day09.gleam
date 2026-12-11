import gleam/string

pub fn solve(source: String, part: Int) -> Int {
  stream(string.to_graphemes(string.trim(source)), 0, 0, 0, False, False, part)
}

fn stream(cs, depth, score, garbage, inside, cancel, part) {
  case cs {
    [] -> {
      let assert True = depth == 0 && !inside && !cancel
      case part {
        1 -> score
        _ -> garbage
      }
    }
    [c, ..rest] ->
      case cancel, inside, c {
        True, _, _ -> stream(rest, depth, score, garbage, inside, False, part)
        _, True, "!" -> stream(rest, depth, score, garbage, True, True, part)
        _, True, ">" -> stream(rest, depth, score, garbage, False, False, part)
        _, True, _ -> stream(rest, depth, score, garbage + 1, True, False, part)
        _, _, "<" -> stream(rest, depth, score, garbage, True, False, part)
        _, _, "{" ->
          stream(
            rest,
            depth + 1,
            score + depth + 1,
            garbage,
            False,
            False,
            part,
          )
        _, _, "}" -> {
          let assert True = depth > 0
          stream(rest, depth - 1, score, garbage, False, False, part)
        }
        _, _, "," -> stream(rest, depth, score, garbage, False, False, part)
        _, _, _ -> panic as "invalid stream"
      }
  }
}
