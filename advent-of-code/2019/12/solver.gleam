import gleam/int
import gleam/list
import gleam/string

fn parse(text: String) -> List(List(Int)) {
  let moons =
    text
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.filter(fn(s) { s != "" })
    |> list.map(fn(line) {
      let assert True =
        string.starts_with(line, "<x=") && string.ends_with(line, ">")
      let inner = string.drop_start(line, 3) |> string.drop_end(1)
      let assert [x, y, z] = string.split(inner, ", ")
      let assert True =
        string.starts_with(y, "y=") && string.starts_with(z, "z=")
      let assert Ok(x) = int.parse(x)
      let assert Ok(y) = int.parse(string.drop_start(y, 2))
      let assert Ok(z) = int.parse(string.drop_start(z, 2))
      [x, y, z]
    })
  let assert False = list.is_empty(moons)
  moons
}

fn at(xs: List(Int), i: Int) -> Int {
  let assert Ok(x) = list.first(list.drop(xs, i))
  x
}

fn range(first: Int, last: Int) -> List(Int) {
  int.range(first, last + 1, [], fn(xs, i) { [i, ..xs] }) |> list.reverse
}

fn axis_step(p: List(Int), v: List(Int)) -> #(List(Int), List(Int)) {
  let v =
    list.map2(p, v, fn(x, velocity) {
      velocity
      + list.fold(p, 0, fn(n, y) {
        n
        + case y > x, y < x {
          True, _ -> 1
          _, True -> -1
          _, _ -> 0
        }
      })
    })
  #(list.map2(p, v, fn(x, v) { x + v }), v)
}

fn advance(p: List(Int), v: List(Int), steps: Int) -> #(List(Int), List(Int)) {
  case steps {
    0 -> #(p, v)
    _ -> {
      let #(p, v) = axis_step(p, v)
      advance(p, v, steps - 1)
    }
  }
}

fn energy(moons: List(List(Int)), steps: Int) -> Int {
  let assert True = steps >= 0
  let axes =
    list.map([0, 1, 2], fn(k) {
      advance(
        list.map(moons, fn(p) { at(p, k) }),
        list.repeat(0, list.length(moons)),
        steps,
      )
    })
  range(0, list.length(moons) - 1)
  |> list.fold(0, fn(total, m) {
    let potential =
      list.fold(axes, 0, fn(n, axis) { n + int.absolute_value(at(axis.0, m)) })
    let kinetic =
      list.fold(axes, 0, fn(n, axis) { n + int.absolute_value(at(axis.1, m)) })
    total + potential * kinetic
  })
}

fn axis_period(initial: List(Int), p: List(Int), v: List(Int), n: Int) -> Int {
  let #(p, v) = axis_step(p, v)
  case p == initial && list.all(v, fn(x) { x == 0 }) {
    True -> n + 1
    False -> axis_period(initial, p, v, n + 1)
  }
}

fn gcd(a: Int, b: Int) -> Int {
  case b {
    0 -> a
    _ -> gcd(b, a % b)
  }
}

fn period(moons: List(List(Int))) -> Int {
  list.fold([0, 1, 2], 1, fn(result, k) {
    let p = list.map(moons, fn(p) { at(p, k) })
    let n = axis_period(p, p, list.repeat(0, list.length(p)), 0)
    result / gcd(result, n) * n
  })
}

pub fn solve(text: String, part: Int) -> String {
  let p = parse(text)
  int.to_string(case part {
    1 -> energy(p, 1000)
    _ -> period(p)
  })
}

pub fn self_test() {
  let p =
    parse(
      "<x=-1, y=0, z=2>\n<x=2, y=-10, z=-7>\n<x=4, y=-8, z=8>\n<x=3, y=5, z=-1>",
    )
  let assert 179 = energy(p, 10)
  let assert 2772 = period(p)
  let assert 1 = period([[0, 0, 0]])
}
