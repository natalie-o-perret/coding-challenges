import gleam/bit_array
import gleam/string

type FileError

@external(erlang, "file", "read_file")
fn read_file(path: String) -> Result(BitArray, FileError)

pub fn read_input() -> String {
  let assert Ok(contents) = read_file("../input.txt")
    as "Cannot read ../input.txt"
  let assert Ok(text) = bit_array.to_string(contents)
    as "Input is not valid UTF-8"
  text
}

type HashAlgorithm {
  Md5
}

@external(erlang, "crypto", "hash")
fn hash(algorithm: HashAlgorithm, text: String) -> BitArray

pub fn md5_bytes(text: String) -> BitArray {
  hash(Md5, text)
}

pub fn md5(text: String) -> String {
  text |> md5_bytes |> bit_array.base16_encode |> string.lowercase
}
