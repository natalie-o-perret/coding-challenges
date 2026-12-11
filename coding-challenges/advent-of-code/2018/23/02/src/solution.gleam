import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/order
import gleam/string

type Cube {
  Cube(count: Int, distance: Int, size: Int, x: Int, y: Int, z: Int)
}

fn parse(line: String) -> #(Int, Int, Int, Int) {
  let assert True = string.starts_with(line, "pos=<")
  let assert [position, radius] =
    string.split(string.drop_start(line, 5), ">, r=")
  let coordinates =
    string.split(position, ",")
    |> list.map(fn(s) {
      let assert Ok(n) = int.parse(s)
      n
    })
  let assert [x, y, z] = coordinates
  let assert Ok(r) = int.parse(radius)
  let assert True = r >= 0
  #(x, y, z, r)
}

fn axis(p: Int, c: Int, size: Int) -> Int {
  int.max(0, int.max(c - p, p - { c + size - 1 }))
}

fn cube(
  bots: List(#(Int, Int, Int, Int)),
  x: Int,
  y: Int,
  z: Int,
  size: Int,
) -> Cube {
  let count =
    bots
    |> list.filter(fn(b) {
      axis(b.0, x, size) + axis(b.1, y, size) + axis(b.2, z, size) <= b.3
    })
    |> list.length
  Cube(
    count,
    axis(0, x, size) + axis(0, y, size) + axis(0, z, size),
    size,
    x,
    y,
    z,
  )
}

fn compare(a: Cube, b: Cube) -> order.Order {
  case int.compare(b.count, a.count) {
    order.Eq ->
      case int.compare(a.distance, b.distance) {
        order.Eq -> int.compare(a.size, b.size)
        other -> other
      }
    other -> other
  }
}

fn search(bots: List(#(Int, Int, Int, Int)), queue: List(Cube)) -> Int {
  let assert [c, ..rest] = queue
  case c.size {
    1 -> c.distance
    _ -> {
      let half = c.size / 2
      let children =
        list.flat_map([0, half], fn(x) {
          list.flat_map([0, half], fn(y) {
            list.map([0, half], fn(z) {
              cube(bots, c.x + x, c.y + y, c.z + z, half)
            })
          })
        })
      search(bots, list.sort(list.append(rest, children), compare))
    }
  }
}

fn power(size: Int, span: Int) -> Int {
  case size > span {
    True -> size
    False -> power(size * 2, span)
  }
}

fn solve(source: String) -> Int {
  let bots =
    source
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.filter(fn(s) { s != "" })
    |> list.map(parse)
  let assert [first, ..] = bots
  let #(x, y, z, high) =
    list.fold(
      bots,
      #(
        first.0 - first.3,
        first.1 - first.3,
        first.2 - first.3,
        #(first.0 + first.3, first.1 + first.3, first.2 + first.3),
      ),
      fn(a, b) {
        #(
          int.min(a.0, b.0 - b.3),
          int.min(a.1, b.1 - b.3),
          int.min(a.2, b.2 - b.3),
          #(
            int.max(a.3.0, b.0 + b.3),
            int.max(a.3.1, b.1 + b.3),
            int.max(a.3.2, b.2 + b.3),
          ),
        )
      },
    )
  let size = power(1, int.max(high.0 - x, int.max(high.1 - y, high.2 - z)))
  search(bots, [cube(bots, x, y, z, size)])
}

pub fn main() {
  let assert 10 =
    solve("pos=<-10,0,0>, r=0\npos=<-10,0,0>, r=0\npos=<1,0,0>, r=0")
  let assert 2 = solve("pos=<5,0,0>, r=0\npos=<2,0,0>, r=0")
  let assert 14 = solve("pos=<-5,-5,-5>, r=1\npos=<-4,-5,-5>, r=0")
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
