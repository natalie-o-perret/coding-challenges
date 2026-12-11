import aoc
import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn lines(s: String) -> List(String) {
  string.split(string.replace(s, "\r", ""), "\n")
  |> list.filter(fn(l) { string.trim(l) != "" })
}

fn parse_number(s: String) -> Int {
  let assert Ok(n) = int.parse(string.trim(s))
  n
}

fn order(
  pending: List(Int),
  edges: List(#(Int, Int)),
  ordered: List(Int),
) -> List(Int) {
  case pending {
    [] -> list.reverse(ordered)
    _ -> {
      let assert Ok(v) =
        list.find(pending, fn(v) {
          !list.any(edges, fn(e) { e.1 == v && list.contains(pending, e.0) })
        })
      order(list.filter(pending, fn(n) { n != v }), edges, [v, ..ordered])
    }
  }
}

pub fn solve(source: String, part2: Bool) -> Int {
  let assert [rules, updates] =
    string.split(string.trim(string.replace(source, "\r", "")), "\n\n")
  let edges =
    list.map(lines(rules), fn(line) {
      let assert [a, b] = list.map(string.split(line, "|"), parse_number)
      #(a, b)
    })
  list.fold(lines(updates), 0, fn(total, line) {
    let row = list.map(string.split(line, ","), parse_number)
    let assert True =
      list.length(row) % 2 == 1
      && list.length(list.unique(row)) == list.length(row)
    let positions = dict.from_list(list.index_map(row, fn(n, i) { #(n, i) }))
    let valid =
      list.all(edges, fn(e) {
        case dict.get(positions, e.0), dict.get(positions, e.1) {
          Ok(a), Ok(b) -> a < b
          _, _ -> True
        }
      })
    case valid != part2 {
      False -> total
      True -> {
        let sorted = case valid {
          True -> row
          False -> order(row, edges, [])
        }
        let assert Ok(middle) =
          list.first(list.drop(sorted, list.length(sorted) / 2))
        total + middle
      }
    }
  })
}

pub fn main() {
  let assert 2 = solve("1|2\n2|3\n\n1,2,3\n3,1,2\n2,3,1\n", False)
  let assert 4 = solve("1|2\n2|3\n\n1,2,3\n3,1,2\n2,3,1\n", True)
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input(), False)))
}
