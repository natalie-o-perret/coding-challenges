import gleam/dict
import gleam/int
import gleam/list
import gleam/result
import gleam/string

fn get(d, p) {
  dict.get(d, p) |> result.unwrap(-1)
}

fn blocks(d, l, r) {
  case l >= r {
    True -> d
    False ->
      case get(d, l) >= 0, get(d, r) < 0 {
        True, _ -> blocks(d, l + 1, r)
        _, True -> blocks(d, l, r - 1)
        _, _ ->
          blocks(
            d |> dict.insert(l, get(d, r)) |> dict.insert(r, -1),
            l + 1,
            r - 1,
          )
      }
  }
}

fn first_gap(gaps, index, size) {
  case dict.get(gaps, index) {
    Error(_) -> #(index, Error(Nil))
    Ok(#(start, length)) ->
      case length >= size {
        True -> #(index, Ok(#(start, length)))
        False -> first_gap(gaps, index + 1, size)
      }
  }
}

fn whole_files(sizes) {
  let #(files, gaps, _) =
    list.index_fold(sizes, #([], [], 0), fn(acc, size, i) {
      let #(files, gaps, pos) = acc
      case i % 2 {
        0 -> #([#(i / 2, pos, size), ..files], gaps, pos + size)
        _ -> {
          let gaps = case size, gaps {
            0, _ -> gaps
            _, [#(start, n), ..rest] if start + n == pos -> [
              #(start, n + size),
              ..rest
            ]
            _, _ -> [#(pos, size), ..gaps]
          }
          #(files, gaps, pos + size)
        }
      }
    })
  let gaps =
    gaps
    |> list.reverse
    |> list.index_map(fn(gap, i) { #(i, gap) })
    |> dict.from_list
  let #(total, _, _) =
    list.fold(files, #(0, gaps, dict.new()), fn(acc, file) {
      let #(total, gaps, first) = acc
      let #(id, start, size) = file
      case size == 0 {
        True -> acc
        False -> {
          let index = dict.get(first, size) |> result.unwrap(0)
          let #(index, gap) = first_gap(gaps, index, size)
          let first = dict.insert(first, size, index)
          let #(start, gaps) = case gap {
            Ok(#(p, n)) if p < start -> #(
              p,
              dict.insert(gaps, index, #(p + size, n - size)),
            )
            _ -> #(start, gaps)
          }
          // Freed space lies to the right of every remaining file and cannot be reused.
          #(
            total + id * { size * start + size * { size - 1 } / 2 },
            gaps,
            first,
          )
        }
      }
    })
  total
}

pub fn solve(source: String, whole: Bool) -> Int {
  let text = string.trim(source)
  let assert False = string.is_empty(text)
  let sizes =
    text
    |> string.to_graphemes
    |> list.map(fn(c) {
      let assert Ok(n) = int.parse(c)
      let assert True = n >= 0 && n <= 9
      n
    })
  case whole {
    True -> whole_files(sizes)
    False -> {
      let #(d, n) =
        list.index_fold(sizes, #(dict.new(), 0), fn(acc, size, i) {
          let #(d, p) = acc
          let id = case i % 2 {
            0 -> i / 2
            _ -> -1
          }
          #(
            int.range(0, size, d, fn(d, j) { dict.insert(d, p + j, id) }),
            p + size,
          )
        })
      blocks(d, 0, n - 1)
      |> dict.fold(0, fn(sum, p, id) {
        sum
        + case id >= 0 {
          True -> p * id
          False -> 0
        }
      })
    }
  }
}

pub fn check() {
  let assert 1928 = solve("2333133121414131402", False)
  let assert 2858 = solve("2333133121414131402", True)
  let assert 12 = solve("12023", True)
  let assert 0 = solve("0", False)
}
