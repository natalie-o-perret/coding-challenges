import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string

type Rule {
  Rule(name: String, a: Int, b: Int, c: Int, d: Int)
}

fn natural(s: String) -> Int {
  let assert True =
    s != ""
    && list.all(string.to_graphemes(s), fn(c) {
      string.contains("0123456789", c)
    })
  let assert Ok(n) = int.parse(s)
  n
}

fn accepts(r: Rule, n: Int) -> Bool {
  r.a <= n && n <= r.b || r.c <= n && n <= r.d
}

fn ticket(line: String, width: Int) -> List(Int) {
  let values = line |> string.split(",") |> list.map(natural)
  let assert True = list.length(values) == width
  values
}

fn search(
  candidates: List(#(Int, List(Int))),
  used: List(Int),
  mapping: Dict(Int, Int),
  solutions: List(Dict(Int, Int)),
) -> List(Dict(Int, Int)) {
  case list.length(solutions) >= 2 {
    True -> solutions
    False ->
      case candidates {
        [] -> [mapping, ..solutions]
        _ -> {
          let available =
            list.map(candidates, fn(p) {
              #(p.0, list.filter(p.1, fn(r) { !list.contains(used, r) }))
            })
            |> list.sort(fn(a, b) {
              int.compare(list.length(a.1), list.length(b.1))
            })
          let assert [#(col, rules), ..rest] = available
          list.fold(rules, solutions, fn(solutions, r) {
            search(rest, [r, ..used], dict.insert(mapping, col, r), solutions)
          })
        }
      }
  }
}

pub fn solve(source: String, part: Int) -> Int {
  let normalized = string.replace(source, "\r\n", "\n") |> string.trim
  let assert [fields, own, nearby] = string.split(normalized, "\n\n")
  let rules =
    fields
    |> string.split("\n")
    |> list.map(fn(line) {
      let assert [name, text] = string.split(line, ": ")
      let assert True =
        name != ""
        && list.all(string.to_graphemes(name), fn(c) {
          string.contains("abcdefghijklmnopqrstuvwxyz ", c)
        })
      let assert [left, right] = string.split(text, " or ")
      let assert [a, b] = string.split(left, "-") |> list.map(natural)
      let assert [c, d] = string.split(right, "-") |> list.map(natural)
      let assert True = a <= b && c <= d
      Rule(name, a, b, c, d)
    })
  let names = list.map(rules, fn(r) { r.name })
  let assert True = list.length(names) == list.length(list.unique(names))
  let assert ["your ticket:", line] = string.split(own, "\n")
  let mine = ticket(line, list.length(rules))
  let assert ["nearby tickets:", ..lines] = string.split(nearby, "\n")
  let tickets = list.map(lines, fn(s) { ticket(s, list.length(rules)) })
  let valid_number = fn(n) { list.any(rules, fn(r) { accepts(r, n) }) }
  case part {
    1 ->
      tickets
      |> list.flatten
      |> list.filter(fn(n) { !valid_number(n) })
      |> list.fold(0, fn(a, b) { a + b })
    _ -> {
      let valid = [
        mine,
        ..list.filter(tickets, fn(t) { list.all(t, valid_number) })
      ]
      let candidates =
        list.index_map(mine, fn(_, col) {
          let options =
            rules
            |> list.index_map(fn(r, i) { #(r, i) })
            |> list.filter(fn(p) {
              list.all(valid, fn(t) {
                let assert Ok(n) = list.first(list.drop(t, col))
                accepts(p.0, n)
              })
            })
            |> list.map(fn(p) { p.1 })
          #(col, options)
        })
      let assert [mapping] = search(candidates, [], dict.new(), [])
        as "Impossible or ambiguous assignment"
      mine
      |> list.index_fold(1, fn(answer, n, col) {
        let assert Ok(r) = dict.get(mapping, col)
        let assert Ok(rule) = list.first(list.drop(rules, r))
        case string.starts_with(rule.name, "departure") {
          True -> answer * n
          False -> answer
        }
      })
    }
  }
}

pub fn check() {
  let s =
    "departure class: 0-1 or 4-19\nrow: 0-5 or 8-19\nseat: 0-13 or 16-19\n\nyour ticket:\n11,12,13\n\nnearby tickets:\n3,9,18\n15,1,5\n5,14,9"
  let assert 0 = solve(s, 1)
  let assert 12 = solve(s, 2)
  let assert 71 =
    solve(
      "class: 1-3 or 5-7\nrow: 6-11 or 33-44\nseat: 13-40 or 45-50\n\nyour ticket:\n7,1,14\n\nnearby tickets:\n7,3,47\n40,4,50\n55,2,20\n38,6,12",
      1,
    )
  let assert [_, _] = search([#(0, [0, 1]), #(1, [0, 1])], [], dict.new(), [])
}
