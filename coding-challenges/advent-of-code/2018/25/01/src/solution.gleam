import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn distance(a: List(Int), b: List(Int)) -> Int {
  list.zip(a, b)
  |> list.fold(0, fn(n, pair) { n + int.absolute_value(pair.0 - pair.1) })
}

fn merge(
  groups: List(List(List(Int))),
  joined: List(List(Int)),
) -> List(List(List(Int))) {
  let #(near, far) =
    list.partition(groups, fn(group) {
      list.any(group, fn(p) { list.any(joined, fn(q) { distance(p, q) <= 3 }) })
    })
  case near {
    [] -> [joined, ..far]
    _ -> merge(far, list.append(joined, list.flatten(near)))
  }
}

fn solve(source: String) -> Int {
  source
  |> string.split("\n")
  |> list.filter(fn(s) { string.trim(s) != "" })
  |> list.map(fn(line) {
    let p =
      line
      |> string.split(",")
      |> list.map(fn(s) {
        let assert Ok(n) = int.parse(string.trim(s))
        n
      })
    let assert 4 = list.length(p)
    p
  })
  |> list.fold([], fn(groups, p) { merge(groups, [p]) })
  |> list.length
}

pub fn main() {
  let assert 2 = solve("0,0,0,0\n0,0,0,0\n3,0,0,0\n6,0,0,0\n10,0,0,0")
  let assert 0 = solve("")
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
