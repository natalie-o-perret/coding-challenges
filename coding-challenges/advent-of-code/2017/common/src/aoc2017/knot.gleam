import gleam/dict.{type Dict}
import gleam/int
import gleam/list

@external(erlang, "binary", "bin_to_list")
fn bytes(value: BitArray) -> List(Int)

fn get(values: Dict(Int, Int), index: Int) -> Int {
  let assert Ok(value) = dict.get(values, index)
  value
}

fn reverse(
  values: Dict(Int, Int),
  position: Int,
  length: Int,
  size: Int,
  i: Int,
) -> Dict(Int, Int) {
  case i >= length / 2 {
    True -> values
    False -> {
      let a = { position + i } % size
      let b = { position + length - 1 - i } % size
      values
      |> dict.insert(a, get(values, b))
      |> dict.insert(b, get(values, a))
      |> reverse(position, length, size, i + 1)
    }
  }
}

fn rounds(
  values: Dict(Int, Int),
  lengths: List(Int),
  size: Int,
  count: Int,
  position: Int,
  skip: Int,
) -> Dict(Int, Int) {
  case count == 0 {
    True -> values
    False -> {
      let #(values, position, skip) =
        list.fold(lengths, #(values, position, skip), fn(state, length) {
          let #(values, position, skip) = state
          #(
            reverse(values, position, length, size, 0),
            { position + length + skip } % size,
            { skip + 1 } % size,
          )
        })
      rounds(values, lengths, size, count - 1, position, skip)
    }
  }
}

pub fn sparse(lengths: List(Int), size: Int, count: Int) -> List(Int) {
  let assert True = size > 0 && count >= 0
  let assert True = list.all(lengths, fn(n) { n >= 0 && n <= size })
  let indices =
    int.range(0, size, [], fn(acc, i) { [i, ..acc] }) |> list.reverse
  let values = indices |> list.map(fn(i) { #(i, i) }) |> dict.from_list
  let values = rounds(values, lengths, size, count, 0, 0)
  list.map(indices, fn(i) { get(values, i) })
}

fn dense(values: List(Int)) -> List(Int) {
  case values {
    [] -> []
    _ -> [
      list.fold(list.take(values, 16), 0, int.bitwise_exclusive_or),
      ..dense(list.drop(values, 16))
    ]
  }
}

pub fn hash(text: String) -> List(Int) {
  let lengths = list.append(bytes(<<text:utf8>>), [17, 31, 73, 47, 23])
  sparse(lengths, 256, 64) |> dense
}
