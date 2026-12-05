import aoc
import day_01

pub fn part_one_test() -> Nil {
  let input = aoc.example("01")
  assert day_01.part_one(input) == Ok(186_276)
}

pub fn part_two_test() -> Nil {
  let input = aoc.example("01")
  assert day_01.part_two(input) == Ok(193_050)
}
