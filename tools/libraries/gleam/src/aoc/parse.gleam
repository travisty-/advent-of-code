import gleam/int
import gleam/list
import gleam/string

pub fn chars(input: String) -> List(String) {
  input
  |> string.trim
  |> string.split("")
}

pub fn strings(input: String) -> List(String) {
  input
  |> string.trim
  |> string.split("\n")
}

pub fn ints(input: String) -> List(Int) {
  input |> strings |> list.filter_map(int.parse)
}

pub fn grid(input: String) -> List(List(String)) {
  input |> strings |> list.map(chars)
}
