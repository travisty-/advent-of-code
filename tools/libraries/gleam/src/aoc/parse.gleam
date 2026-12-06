import gleam/int
import gleam/list
import gleam/string

pub fn ints(input: String) -> List(Int) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.filter_map(int.parse)
}
