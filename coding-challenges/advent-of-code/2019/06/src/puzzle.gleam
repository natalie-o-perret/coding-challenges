import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/string

fn ancestors(
  tree: Dict(String, String),
  node: String,
  seen: List(String),
  path: List(String),
) -> List(String) {
  case dict.get(tree, node) {
    Error(_) -> list.reverse(path)
    Ok(parent) -> {
      let assert False = list.contains(seen, parent)
      ancestors(tree, parent, [parent, ..seen], [parent, ..path])
    }
  }
}

pub fn solve(text: String, part: Int) -> String {
  let tree =
    text
    |> string.replace("\n", " ")
    |> string.replace("\r", " ")
    |> string.replace("\t", " ")
    |> string.split(" ")
    |> list.filter(fn(s) { s != "" })
    |> list.fold(dict.new(), fn(tree, line) {
      let assert [a, b] = string.split(line, ")")
      let assert True = a != "" && b != "" && !dict.has_key(tree, b)
      dict.insert(tree, b, a)
    })
  case part {
    1 ->
      tree
      |> dict.keys
      |> list.fold(0, fn(total, node) {
        total + list.length(ancestors(tree, node, [node], []))
      })
    _ -> {
      let assert True = dict.has_key(tree, "YOU") && dict.has_key(tree, "SAN")
      let a =
        ancestors(tree, "YOU", ["YOU"], [])
        |> list.index_map(fn(n, i) { #(n, i) })
        |> dict.from_list
      let b = ancestors(tree, "SAN", ["SAN"], [])
      let candidates =
        b
        |> list.index_map(fn(n, j) {
          case dict.get(a, n) {
            Ok(i) -> Ok(i + j)
            Error(_) -> Error(Nil)
          }
        })
        |> list.filter_map(fn(x) { x })
      let assert Ok(answer) = list.reduce(candidates, int.min)
      answer
    }
  }
  |> int.to_string
}

pub fn check() -> Bool {
  let s = "COM)B B)C C)D D)E E)F B)G G)H D)I E)J J)K K)L"
  solve(s, 1) == "42" && solve(s <> " K)YOU I)SAN", 2) == "4"
}
