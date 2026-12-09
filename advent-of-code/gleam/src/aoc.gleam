import gleam/bit_array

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

type HexCase {
  Lowercase
}

@external(erlang, "binary", "encode_hex")
fn encode_hex(bytes: BitArray, casing: HexCase) -> String

pub fn md5(text: String) -> String {
  encode_hex(md5_bytes(text), Lowercase)
}
