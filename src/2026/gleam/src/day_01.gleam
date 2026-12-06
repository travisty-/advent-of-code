import aoc
import aoc/parse
import gleam/dict
import gleam/function
import gleam/int
import gleam/list
import gleam/pair

pub fn main() -> Nil {
  aoc.run("01", part_one, part_two)
}

pub fn part_one(input: String) -> Result(Int, Nil) {
  parse.ints(input)
  |> list_frequencies
  |> list.reverse
  |> list.take(3)
  |> int.product
  |> Ok
}

pub fn part_two(input: String) -> Result(Int, Nil) {
  parse.ints(input)
  |> list_frequencies
  |> list.take(3)
  |> int.product
  |> Ok
}

fn list_frequencies(ids: List(Int)) -> List(Int) {
  ids
  |> list.group(function.identity)
  |> dict.map_values(fn(_, value) { list.length(value) })
  |> dict.to_list
  |> list.sort(fn(a, b) { int.compare(a.1, b.1) })
  |> list.map(pair.first)
}
