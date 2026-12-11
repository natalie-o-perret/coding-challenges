import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

@external(erlang, "file", "get_cwd")
fn cwd() -> Result(List(Int), Nil)

fn gcd(a: Int, b: Int) -> Int {
  case b {
    0 -> a
    _ -> gcd(b, a % b)
  }
}

fn align(time: Int, step: Int, size: Int, offset: Int) -> Int {
  case { time + offset } % size {
    0 -> time
    _ -> align(time + step, step, size, offset)
  }
}

fn solve(text: String, extra: Bool) -> Int {
  let discs =
    string.trim(text)
    |> string.split("\n")
    |> list.index_map(fn(line, index) {
      let assert [
        "Disc",
        id,
        "has",
        size,
        "positions;",
        "at",
        "time=0,",
        "it",
        "is",
        "at",
        "position",
        pos,
      ] = string.split(string.trim(line), " ")
      let assert True = id == "#" <> int.to_string(index + 1)
      let assert True = string.ends_with(pos, ".")
      let assert Ok(size) = int.parse(size)
      let assert Ok(pos) = int.parse(string.drop_end(pos, 1))
      let assert True = size > 0 && pos >= 0 && pos < size
      #(size, pos)
    })
  let discs = case extra {
    True -> list.append(discs, [#(11, 0)])
    False -> discs
  }
  let #(time, _, _) =
    list.fold(discs, #(0, 1, 1), fn(state, disc) {
      let #(time, step, i) = state
      let #(size, pos) = disc
      let d = gcd(step, size)
      let assert 0 = { time + i + pos } % d
      #(align(time, step, size, i + pos), step / d * size, i + 1)
    })
  time
}

pub fn main() {
  let sample =
    "Disc #1 has 5 positions; at time=0, it is at position 4.\nDisc #2 has 2 positions; at time=0, it is at position 1."
  let assert 5 = solve(sample, False)
  let assert 85 = solve(sample, True)
  let assert Ok(path) = cwd()
  let extra = case list.reverse(path) {
    [50, 48, 47, ..] -> True
    _ -> False
  }
  io.println("Gleam: " <> int.to_string(solve(aoc.read_input(), extra)))
}
