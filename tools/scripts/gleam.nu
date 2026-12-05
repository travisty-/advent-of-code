#!/usr/bin/env nu

$env.ERL_FLAGS = "+Bd"

# List all available commands.
def main []: nothing -> string {
    help main
}

# Solve a puzzle.
def "main solve" [
    day: string # The day of the month
]: nothing -> nothing {
    ^gleam run --no-print-progress --module $"day_($day)"
}

# Solve all of the puzzles.
def "main all" [
    ...days: string # The day(s) of the month
]: nothing -> nothing {
    run-multi [] $days
}

# Run one or more tests.
def "main test" [
    day?: string # The day of the month
]: nothing -> nothing {
    let file = $"test/day_($day)_test.gleam"
    match [$day ($file | path exists)] {
        [null _] => { ^gleam test }
        [_ true] => { ^gleam test -- $file }
        [_ false] => { print $"🔔 No tests exist for day ($day | into int)" }
    }
}

# Time one or more puzzles.
def "main time" [
    ...days: string # The day(s) of the month
]: nothing -> nothing {
    run-multi ["--" "--time"] $days
}

# Run a command across multiple days, ignoring errors.
def run-multi [
    run_arguments: list<string>
    days: list<string>
]: nothing -> nothing {
    ^gleam build --no-print-progress # Check for compilation errors

    for day in $days {
        if $day != $days.0 { print "" }
        print $"(ansi attr_bold)Day ($day)(ansi reset)"
        print "------"

        try { ^gleam run --no-print-progress --module $"day_($day)" ...$run_arguments }
    }
}
