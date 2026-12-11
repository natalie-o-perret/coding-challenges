import gleam/int
import gleam/list
import gleam/string

fn distance(x, y) {
  int.max(
    int.absolute_value(x),
    int.max(int.absolute_value(y), int.absolute_value(x + y)),
  )
}

pub fn solve(source: String, part: Int) -> Int {
  let #(x, y, peak) =
    list.fold(
      string.split(string.trim(source), ","),
      #(0, 0, 0),
      fn(state, step) {
        let #(x, y, peak) = state
        let #(dx, dy) = case step {
          "n" -> #(0, 1)
          "ne" -> #(1, 0)
          "se" -> #(1, -1)
          "s" -> #(0, -1)
          "sw" -> #(-1, 0)
          "nw" -> #(-1, 1)
          _ -> panic as "invalid direction"
        }
        #(x + dx, y + dy, int.max(peak, distance(x + dx, y + dy)))
      },
    )
  case part {
    1 -> distance(x, y)
    _ -> peak
  }
}
