import gleam/dict
import gleam/int
import gleam/list
import gleam/set
import gleam/string

type Rules =
  dict.Dict(String, List(#(String, Int)))

fn colour(s: String) -> Bool {
  let words = string.split(s, " ")
  list.length(words) == 2
  && list.all(words, fn(w) {
    w != ""
    && list.all(string.to_graphemes(w), fn(c) {
      string.contains("abcdefghijklmnopqrstuvwxyz", c)
    })
  })
}

fn parse(text: String) -> Rules {
  text
  |> string.trim_end
  |> string.split("\n")
  |> list.fold(dict.new(), fn(rules, raw) {
    let line = string.trim_end(raw)
    let assert True = string.ends_with(line, ".")
    let assert [outer, contents] =
      string.split(string.drop_end(line, 1), " bags contain ")
    let assert True = colour(outer) && !dict.has_key(rules, outer)
    let children = case contents {
      "no other bags" -> []
      _ ->
        contents
        |> string.split(", ")
        |> list.map(fn(item) {
          let suffix = case
            string.ends_with(item, " bags"),
            string.ends_with(item, " bag")
          {
            True, _ -> 5
            _, True -> 4
            _, _ -> panic as "Invalid bag suffix"
          }
          let assert [count, a, b] =
            string.split(string.drop_end(item, suffix), " ")
          let assert True =
            count != ""
            && list.all(string.to_graphemes(count), fn(c) {
              string.contains("0123456789", c)
            })
          let assert Ok(n) = int.parse(count)
          let child = a <> " " <> b
          let assert True = n > 0 && colour(child)
          #(child, n)
        })
    }
    dict.insert(rules, outer, children)
  })
}

fn visit(
  c: String,
  rules: Rules,
  part: Int,
  memo: dict.Dict(String, Int),
  active: set.Set(String),
) -> #(Int, dict.Dict(String, Int)) {
  case dict.get(memo, c) {
    Ok(v) -> #(v, memo)
    Error(_) -> {
      let assert False = set.contains(active, c) as "Cyclic bag rules"
      let assert Ok(children) = dict.get(rules, c) as "Undefined bag colour"
      let #(total, memo) =
        list.fold(children, #(0, memo), fn(state, bag) {
          let #(v, memo) =
            visit(bag.0, rules, part, state.1, set.insert(active, c))
          let total = case part {
            2 -> state.0 + bag.1 * { 1 + v }
            _ ->
              case bag.0 == "shiny gold" || v != 0 {
                True -> 1
                False -> state.0
              }
          }
          #(total, memo)
        })
      #(total, dict.insert(memo, c, total))
    }
  }
}

pub fn solve(text: String, part: Int) -> Int {
  let rules = parse(text)
  let assert True = dict.has_key(rules, "shiny gold")
  let memo =
    list.fold(dict.keys(rules), dict.new(), fn(memo, c) {
      let #(_, memo) = visit(c, rules, part, memo, set.new())
      memo
    })
  case part {
    2 -> {
      let assert Ok(v) = dict.get(memo, "shiny gold")
      v
    }
    _ ->
      memo
      |> dict.to_list
      |> list.fold(0, fn(n, entry) {
        case entry.0 {
          "shiny gold" -> n
          _ -> n + entry.1
        }
      })
  }
}
