import aoc
import aoc/parse
import gleam/int
import gleam/list
import gleam/pair
import gleam/result

pub fn main() -> Nil {
  aoc.run("03", part_one, part_two)
}

pub fn part_one(input: String) -> Result(Int, Nil) {
  input
  |> parse.grid
  |> to_coordinates
  |> count_squares
  |> Ok
}

pub fn part_two(_input: String) -> Result(Int, Nil) {
  Error(Nil)
}

fn to_coordinates(grid: List(List(String))) -> List(#(Int, Int)) {
  list.index_map(grid, fn(line, row) {
    list.index_map(line, fn(char, col) {
      case char {
        "#" -> Ok(#(row, col))
        _ -> Error(Nil)
      }
    })
  })
  |> list.flatten
  |> result.values
}

fn count_squares(coordinates: List(#(Int, Int))) -> Int {
  let assert Ok(row_max) =
    coordinates
    |> list.map(pair.first)
    |> list.max(int.compare)

  let assert Ok(col_max) =
    coordinates
    |> list.map(pair.second)
    |> list.max(int.compare)

  list.map(coordinates, fn(coordinate) {
    let #(row, col) = coordinate

    let bounds = int.min(row_max - row, col_max - col) + 1

    int.range(1, bounds, [], list.prepend)
    |> list.count(fn(n) {
      let corners = [
        #(row, col),
        #(row, col + n),
        #(row + n, col),
        #(row + n, col + n),
      ]

      list.all(corners, fn(corner) { list.contains(coordinates, corner) })
    })
  })
  |> int.sum
}
