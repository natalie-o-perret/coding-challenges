import gleam/int
import gleam/list
import gleam/string

pub type Links

@external(erlang, "day23_array", "new")
fn new(size: Int) -> Links

@external(erlang, "day23_array", "get")
fn get(links: Links, index: Int) -> Int

@external(erlang, "day23_array", "put")
fn put(links: Links, index: Int, value: Int) -> Nil

fn destination(d: Int, total: Int, a: Int, b: Int, c: Int) -> Int {
  let d = case d == 0 {
    True -> total
    False -> d
  }
  case d == a || d == b || d == c {
    True -> destination(d - 1, total, a, b, c)
    False -> d
  }
}

fn moves(links: Links, current: Int, total: Int, remaining: Int) {
  case remaining {
    0 -> Nil
    _ -> {
      let a = get(links, current)
      let b = get(links, a)
      let c = get(links, b)
      let d = destination(current - 1, total, a, b, c)
      put(links, current, get(links, c))
      put(links, c, get(links, d))
      put(links, d, a)
      moves(links, get(links, current), total, remaining - 1)
    }
  }
}

fn connect(links: Links, labels: List(Int), previous: Int) -> Int {
  case labels {
    [] -> previous
    [label, ..rest] -> {
      put(links, previous, label)
      connect(links, rest, label)
    }
  }
}

fn cups(source: String, total: Int, count: Int) -> Links {
  let labels =
    source
    |> string.trim
    |> string.to_graphemes
    |> list.map(fn(c) {
      let assert True =
        list.contains(["1", "2", "3", "4", "5", "6", "7", "8", "9"], c)
      let assert Ok(n) = int.parse(c)
      n
    })
  let n = list.length(labels)
  let assert True = n >= 4 && total >= n && count >= 0
  let expected =
    int.range(1, n + 1, [], fn(xs, i) { [i, ..xs] }) |> list.reverse
  let assert True = list.sort(labels, int.compare) == expected
  let assert [first, ..rest] = labels
  let links = new(total)
  let previous = connect(links, rest, first)
  let previous =
    int.range(n + 1, total + 1, previous, fn(previous, label) {
      put(links, previous, label)
      label
    })
  put(links, previous, first)
  moves(links, first, total, count)
  links
}

fn order(links: Links, label: Int, answer: String) -> String {
  case label {
    1 -> answer
    _ -> order(links, get(links, label), answer <> int.to_string(label))
  }
}

pub fn solve(source: String, part: Int) -> String {
  case part {
    2 -> {
      let links = cups(source, 1_000_000, 10_000_000)
      int.to_string(get(links, 1) * get(links, get(links, 1)))
    }
    _ -> {
      let links = cups(source, string.length(string.trim(source)), 100)
      order(links, get(links, 1), "")
    }
  }
}

pub fn check() {
  let links = cups("389125467", 9, 10)
  let assert 9 = get(links, 1)
  let assert 2 = get(links, 9)
  let assert "67384529" = solve("389125467", 1)
  let assert 2 = get(cups("1234", 4, 1), 1)
}
