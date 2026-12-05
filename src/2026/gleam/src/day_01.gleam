import aoc
import gleam/dict
import gleam/function
import gleam/int
import gleam/list
import gleam/result
import gleam/string

pub fn main() -> Nil {
  aoc.run("01", part_one, part_two)
}

pub fn part_one(input: String) -> Result(Int, Nil) {
  parse_input(input)
  |> list.group(function.identity)
  |> dict.values
  |> list.sort(fn(a, b) { int.compare(list.length(a), list.length(b)) })
  |> list.reverse
  |> list.take(3)
  |> list.map(list.first)
  |> result.values
  |> list.fold(1, int.multiply)
  |> Ok
}

pub fn part_two(input: String) -> Result(Int, Nil) {
  parse_input(input)
  |> list.group(function.identity)
  |> dict.values
  |> list.sort(fn(a, b) { int.compare(list.length(a), list.length(b)) })
  |> list.take(3)
  |> list.map(list.first)
  |> result.values
  |> list.fold(1, int.multiply)
  |> Ok
}

fn parse_input(input: String) -> List(Int) {
  input
  |> string.trim
  |> string.split("\n")
  |> list.map(int.parse)
  |> result.values
}
