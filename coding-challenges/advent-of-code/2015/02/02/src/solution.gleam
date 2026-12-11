import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/string

fn calculate_ribbon(dimensions: String) -> Int {
  let assert [length, width, height] = string.split(dimensions, "x")
  let assert Ok(length) = int.parse(length)
  let assert Ok(width) = int.parse(width)
  let assert Ok(height) = int.parse(height)
  let assert True = length > 0 && width > 0 && height > 0
  let smallest_perimeter =
    2 * { length + width + height - int.max(length, int.max(width, height)) }
  smallest_perimeter + length * width * height
}

fn total_ribbon(source: String) -> Int {
  source
  |> string.split("\n")
  |> list.map(string.trim)
  |> list.filter(fn(line) { line != "" })
  |> list.map(calculate_ribbon)
  |> int.sum
}

pub fn main() {
  let assert 34 = calculate_ribbon("2x3x4")
  let assert 14 = calculate_ribbon("1x1x10")
  let assert 14 = calculate_ribbon("10x1x1")
  let assert 48 = total_ribbon("2x3x4\r\n\n1x1x10\n")
  let assert 0 = total_ribbon("")

  io.println("Gleam: " <> int.to_string(total_ribbon(aoc.read_input())))
}
