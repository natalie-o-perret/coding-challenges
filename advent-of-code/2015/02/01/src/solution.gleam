import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn calculate_wrapping_paper(dimensions: String) -> Int {
  let assert [length, width, height] = string.split(dimensions, "x")
  let assert Ok(length) = int.parse(length)
  let assert Ok(width) = int.parse(width)
  let assert Ok(height) = int.parse(height)
  let assert True = length > 0 && width > 0 && height > 0
  let front = length * width
  let side = width * height
  let top = height * length
  2 * { front + side + top } + int.min(front, int.min(side, top))
}

fn total_wrapping_paper(source: String) -> Int {
  source
  |> string.split("\n")
  |> list.map(string.trim)
  |> list.filter(fn(line) { line != "" })
  |> list.map(calculate_wrapping_paper)
  |> int.sum
}

pub fn main() {
  let assert 58 = calculate_wrapping_paper("2x3x4")
  let assert 43 = calculate_wrapping_paper("1x1x10")
  let assert 101 = total_wrapping_paper("2x3x4\r\n\n1x1x10\n")
  let assert 0 = total_wrapping_paper("")

  io.println("Gleam: " <> int.to_string(total_wrapping_paper(aoc.read_input())))
}
