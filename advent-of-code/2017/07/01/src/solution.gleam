import aoc
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn require(condition: Bool) {
  let assert True = condition
  Nil
}

fn number(s: String) -> Int {
  let assert Ok(n) = int.parse(s)
  n
}

fn words(s: String) -> List(String) {
  s
  |> string.replace("\t", " ")
  |> string.replace("\r", " ")
  |> string.replace("\n", " ")
  |> string.split(" ")
  |> list.filter(fn(w) { w != "" })
}

fn lines(s: String) -> List(String) {
  s |> string.trim |> string.split("\n")
}

fn get(d: Dict(k, v), key: k) -> v {
  let assert Ok(v) = dict.get(d, key)
  v
}

type Node {
  Node(weight: Int, children: List(String))
}

fn calculate_total(
  nodes: Dict(String, Node),
  name: String,
  visiting: List(String),
  totals: Dict(String, Int),
) -> #(Int, Dict(String, Int)) {
  require(!list.contains(visiting, name))
  let node = get(nodes, name)
  let #(sum, totals) =
    list.fold(node.children, #(node.weight, totals), fn(state, child) {
      let #(value, next) =
        calculate_total(nodes, child, [name, ..visiting], state.1)
      #(state.0 + value, next)
    })
  #(sum, dict.insert(totals, name, sum))
}

fn balanced_children(
  children: List(String),
  nodes: Dict(String, Node),
  changed: String,
  delta: Int,
  previous: Result(Int, Nil),
  sum: Int,
) -> Result(Int, Nil) {
  case children {
    [] -> Ok(sum)
    [child, ..rest] ->
      case balanced(nodes, child, changed, delta) {
        Error(_) -> Error(Nil)
        Ok(value) ->
          case previous {
            Ok(p) if p != value -> Error(Nil)
            _ ->
              balanced_children(
                rest,
                nodes,
                changed,
                delta,
                Ok(value),
                sum + value,
              )
          }
      }
  }
}

fn balanced(
  nodes: Dict(String, Node),
  name: String,
  changed: String,
  delta: Int,
) -> Result(Int, Nil) {
  let node = get(nodes, name)
  let weight =
    node.weight
    + case name == changed {
      True -> delta
      False -> 0
    }
  balanced_children(node.children, nodes, changed, delta, Error(Nil), weight)
}

fn correction(
  nodes: Dict(String, Node),
  parents: Dict(String, String),
  totals: Dict(String, Int),
  root: String,
  name: String,
  branch: String,
) -> Result(Int, Nil) {
  case dict.get(parents, branch) {
    Error(_) -> Error(Nil)
    Ok(parent) -> {
      let siblings =
        list.filter(get(nodes, parent).children, fn(c) { c != branch })
      case siblings {
        [] -> correction(nodes, parents, totals, root, name, parent)
        [sibling, ..] -> {
          let delta = get(totals, sibling) - get(totals, branch)
          case balanced(nodes, root, name, delta) {
            Ok(_) if delta != 0 -> Ok(get(nodes, name).weight + delta)
            _ -> Error(Nil)
          }
        }
      }
    }
  }
}

fn solve(source: String, part: Int) -> String {
  let entries =
    lines(source)
    |> list.map(fn(line) {
      let f =
        line
        |> string.replace("(", "")
        |> string.replace(")", "")
        |> string.replace(",", "")
        |> words
      let assert [name, weight, ..tail] = f
      let children = case tail {
        [] -> []
        ["->", ..children] -> children
        _ -> panic as "invalid node"
      }
      #(name, Node(number(weight), children))
    })
  let nodes = dict.from_list(entries)
  require(dict.size(nodes) == list.length(entries))
  let parents =
    list.fold(entries, dict.new(), fn(parents, entry) {
      list.fold(entry.1.children, parents, fn(parents, child) {
        require(dict.has_key(nodes, child) && !dict.has_key(parents, child))
        dict.insert(parents, child, entry.0)
      })
    })
  let assert [root] =
    dict.keys(nodes) |> list.filter(fn(name) { !dict.has_key(parents, name) })
  let #(_, totals) = calculate_total(nodes, root, [], dict.new())
  require(dict.size(totals) == dict.size(nodes))
  case part {
    1 -> root
    _ -> {
      let assert [answer] =
        dict.keys(nodes)
        |> list.filter_map(fn(name) {
          correction(nodes, parents, totals, root, name, name)
        })
      int.to_string(answer)
    }
  }
}

pub fn main() {
  let assert "root" =
    solve(
      "root (1) -> left, right\nleft (1) -> a, b, c\na (2)\nb (2)\nc (3)\nright (7)",
      1,
    )

  let assert "tknk" =
    solve(
      "pbga (66)\nxhth (57)\nebii (61)\nhavc (66)\nktlj (57)\nfwft (72) -> ktlj, cntj, xhth\nqoyq (66)\npadx (45) -> pbga, havc, qoyq\ntknk (41) -> ugml, padx, fwft\njptl (61)\nugml (68) -> gyxo, ebii, jptl\ngyxo (61)\ncntj (57)",
      1,
    )
  io.println("Gleam: " <> solve(aoc.read_input(), 1))
}
