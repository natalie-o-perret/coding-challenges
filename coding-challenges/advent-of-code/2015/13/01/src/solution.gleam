import aoc
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn valid_name(name: String) -> Bool {
  !string.is_empty(name)
  && list.all(string.to_graphemes(name), fn(c) {
    string.contains("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ", c)
  })
}

fn parse_line(
  edges: Dict(#(String, String), Int),
  line: String,
) -> Dict(#(String, String), Int) {
  let assert [
    from,
    "would",
    sign,
    amount,
    "happiness",
    "units",
    "by",
    "sitting",
    "next",
    "to",
    target,
  ] = string.split(line, " ")
    as "Invalid happiness statement"
  let assert True = string.ends_with(target, ".")
  let to = string.drop_end(target, 1)
  let assert True = valid_name(from) && valid_name(to) && from != to
  let assert True =
    !string.is_empty(amount)
    && list.all(string.to_graphemes(amount), fn(c) {
      string.contains("0123456789", c)
    })
  let assert Ok(amount) = int.parse(amount)
  let value = case sign {
    "gain" -> amount
    "lose" -> 0 - amount
    _ -> panic as "Invalid happiness sign"
  }
  let assert False = dict.has_key(edges, #(from, to)) as "Duplicate statement"
  dict.insert(edges, #(from, to), value)
}

fn edge(edges: Dict(#(String, String), Int), a: String, b: String) -> Int {
  let assert Ok(forward) = dict.get(edges, #(a, b))
    as "Missing happiness statement"
  let assert Ok(backward) = dict.get(edges, #(b, a))
    as "Missing happiness statement"
  forward + backward
}

fn search(
  edges: Dict(#(String, String), Int),
  first: String,
  previous: String,
  remaining: List(String),
) -> Int {
  case remaining {
    [] -> edge(edges, previous, first)
    _ -> {
      let scores =
        list.map(remaining, fn(guest) {
          edge(edges, previous, guest)
          + search(
            edges,
            first,
            guest,
            list.filter(remaining, fn(c) { c != guest }),
          )
        })
      let assert [first_score, ..rest] = scores
      list.fold(rest, first_score, fn(a, b) {
        case a > b {
          True -> a
          False -> b
        }
      })
    }
  }
}

fn solve(source: String, include_self: Bool) -> Int {
  let edges =
    source
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.filter(fn(line) { !string.is_empty(line) })
    |> list.fold(dict.new(), parse_line)
  let guests =
    dict.keys(edges)
    |> list.flat_map(fn(pair) { [pair.0, pair.1] })
    |> list.unique
  let assert True = list.length(guests) >= 2 as "Expected at least two guests"
  list.each(guests, fn(a) {
    list.each(guests, fn(b) {
      case a == b {
        True -> Nil
        False -> {
          let _ = edge(edges, a, b)
          Nil
        }
      }
    })
  })
  let #(edges, guests) = case include_self {
    False -> #(edges, guests)
    True -> #(
      list.fold(guests, edges, fn(graph, guest) {
        graph |> dict.insert(#("", guest), 0) |> dict.insert(#(guest, ""), 0)
      }),
      ["", ..guests],
    )
  }
  let assert [first, ..rest] = guests
  search(edges, first, first, rest)
}

const sample = "Alice would gain 54 happiness units by sitting next to Bob.
Alice would lose 79 happiness units by sitting next to Carol.
Alice would lose 2 happiness units by sitting next to David.
Bob would gain 83 happiness units by sitting next to Alice.
Bob would lose 7 happiness units by sitting next to Carol.
Bob would lose 63 happiness units by sitting next to David.
Carol would lose 62 happiness units by sitting next to Alice.
Carol would gain 60 happiness units by sitting next to Bob.
Carol would gain 55 happiness units by sitting next to David.
David would gain 46 happiness units by sitting next to Alice.
David would lose 7 happiness units by sitting next to Bob.
David would gain 41 happiness units by sitting next to Carol."

pub fn main() {
  let assert 330 = solve(sample, False)
  let assert 286 = solve(sample, True)
  let negative =
    dict.from_list([
      #(#("A", "B"), -1),
      #(#("B", "A"), -1),
      #(#("A", "C"), -1),
      #(#("C", "A"), -1),
      #(#("B", "C"), -1),
      #(#("C", "B"), -1),
    ])
  let assert -6 = search(negative, "A", "A", ["B", "C"])
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input(), False)))
}
