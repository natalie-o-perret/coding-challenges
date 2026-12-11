import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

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

fn solve(source: String) -> Int {
  let bots =
    source
    |> string.split("\n")
    |> list.map(string.trim)
    |> list.filter(fn(s) { s != "" })
    |> list.map(parse)
  let assert [first, ..] = bots
  let best =
    list.fold(bots, first, fn(a, b) {
      case b.3 > a.3 {
        True -> b
        False -> a
      }
    })
  bots
  |> list.filter(fn(b) {
    int.absolute_value(b.0 - best.0)
    + int.absolute_value(b.1 - best.1)
    + int.absolute_value(b.2 - best.2)
    <= best.3
  })
  |> list.length
}

pub fn main() {
  let assert 2 =
    solve("pos=<-10,0,0>, r=0\npos=<-10,0,0>, r=0\npos=<1,0,0>, r=0")
  let assert 2 = solve("pos=<-5,-5,-5>, r=1\npos=<-4,-5,-5>, r=0")
  let assert 1 = solve("pos=<5,0,0>, r=0\npos=<2,0,0>, r=0")
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input())))
}
