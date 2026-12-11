import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/set.{type Set}
import gleam/string

type Rule {
  Terminal(String)
  Branches(List(List(Int)))
}

type Chart =
  Dict(#(Int, Int), Set(Int))

fn number(s: String) -> Int {
  let assert True =
    s != ""
    && list.all(string.to_graphemes(s), fn(c) {
      list.contains(["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"], c)
    })
  let assert Ok(n) = int.parse(s)
  n
}

fn validate(rules: Dict(Int, Rule)) {
  let assert True = dict.has_key(rules, 0)
  rules
  |> dict.values
  |> list.each(fn(rule) {
    case rule {
      Terminal(_) -> Nil
      Branches(branches) ->
        branches
        |> list.flatten
        |> list.each(fn(n) {
          let assert True = dict.has_key(rules, n) as "Undefined rule"
        })
    }
  })
}

fn cell(chart: Chart, rule: Int, start: Int) -> Set(Int) {
  let assert Ok(ends) = dict.get(chart, #(rule, start))
  ends
}

fn fixedpoint(
  rules: Dict(Int, Rule),
  message: List(String),
  chart: Chart,
) -> Chart {
  let next =
    rules
    |> dict.to_list
    |> list.fold(chart, fn(chart, pair) {
      let #(id, rule) = pair
      int.range(0, list.length(message), chart, fn(chart, start) {
        let ends = case rule {
          Terminal(c) ->
            case list.first(list.drop(message, start)) {
              Ok(found) if found == c -> set.from_list([start + 1])
              _ -> set.new()
            }
          Branches(branches) ->
            list.fold(branches, set.new(), fn(ends, branch) {
              let positions =
                list.fold(branch, set.from_list([start]), fn(positions, child) {
                  positions
                  |> set.to_list
                  |> list.fold(set.new(), fn(next, p) {
                    set.union(next, cell(chart, child, p))
                  })
                })
              set.union(ends, positions)
            })
        }
        dict.insert(
          chart,
          #(id, start),
          set.union(cell(chart, id, start), ends),
        )
      })
    })
  case next == chart {
    True -> chart
    False -> fixedpoint(rules, message, next)
  }
}

pub fn solve(source: String, part: Int) -> String {
  let assert [definitions, messages] =
    source
    |> string.replace("\r\n", "\n")
    |> string.trim
    |> string.split("\n\n")
  let rules =
    definitions
    |> string.split("\n")
    |> list.fold(dict.new(), fn(rules, line) {
      let assert [key, body] = string.split(line, ": ")
      let id = number(key)
      let assert False = dict.has_key(rules, id) as "Duplicate rule"
      let rule = case body {
        "\"a\"" -> Terminal("a")
        "\"b\"" -> Terminal("b")
        _ ->
          Branches(
            body
            |> string.split(" | ")
            |> list.map(fn(branch) {
              let words =
                string.split(branch, " ") |> list.filter(fn(s) { s != "" })
              let assert False = list.is_empty(words)
              list.map(words, number)
            }),
          )
      }
      dict.insert(rules, id, rule)
    })
  validate(rules)
  let rules = case part == 2 && dict.has_key(rules, 8) {
    True -> dict.insert(rules, 8, Branches([[42], [42, 8]]))
    False -> rules
  }
  let rules = case part == 2 && dict.has_key(rules, 11) {
    True -> dict.insert(rules, 11, Branches([[42, 31], [42, 11, 31]]))
    False -> rules
  }
  validate(rules)
  messages
  |> string.split("\n")
  |> list.filter(fn(message) {
    let chars = string.to_graphemes(message)
    let assert True =
      message != "" && list.all(chars, fn(c) { c == "a" || c == "b" })
    let n = list.length(chars)
    let chart =
      rules
      |> dict.keys
      |> list.fold(dict.new(), fn(chart, id) {
        int.range(0, n + 1, chart, fn(chart, start) {
          dict.insert(chart, #(id, start), set.new())
        })
      })
    set.contains(cell(fixedpoint(rules, chars, chart), 0, 0), n)
  })
  |> list.length
  |> int.to_string
}

pub fn check() {
  let assert "3" = solve("0: 1\n1: 1 2 | 2\n2: \"a\"\n\na\naa\naaa\nb", 1)
  let text =
    "0: 8 11\n8: 42\n11: 42 31\n42: \"a\"\n31: \"b\"\n\naab\naaab\naaaabb\nab"
  let assert "1" = solve(text, 1)
  let assert "3" = solve(text, 2)
}
