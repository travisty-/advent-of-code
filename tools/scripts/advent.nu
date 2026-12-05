#!/usr/bin/env nu

cd $env.DEVENV_ROOT

# List all available commands.
def main []: nothing -> string {
    scope commands
        | where name starts-with "main "
        | select name description
        | update name { str replace "main" "advent" }
        | rename command
        | table --index false
}

# Scaffold a language template.
def "main scaffold" [
    day: int    # The day of the month
    --download  # Download the input and puzzle text
    --overwrite # Overwrite language template files
]: nothing -> nothing {
    validate-day-in-range $day
    let padded = pad-left $day
    let paths = get-paths $day

    let files = get-templates | each {
        let name = $in.name
            | str replace --all "{{ year }}" $env.AOC_YEAR
            | str replace --all "{{ day }}" $padded
            | str replace --regex '\.tmpl$' ""

        let content = open --raw $in.path
            | str replace --all "{{ year }}" $env.AOC_YEAR
            | str replace --all "{{ day }}" $padded

        {
            name: $name
            content: $content
            path: ([$env.DEVENV_ROOT $name] | path join)
        }
    }

    if ($files | is-empty) {
        error $"No template exists for ($env.AOC_LANGUAGE)"
    }

    if not $overwrite {
        for file in $files {
            if ($file.path | path exists) {
                error $"($file.name) already exists"
            }
        }
    }

    for file in $files {
        mkdir ($file.path | path dirname)
        $file.content | save --force=$overwrite $file.path
        print $'Created file "($file.name)"'
    }

    if not ($paths.input | path exists) {
        mkdir ($paths.input | path dirname)
        touch $paths.input
        print $'Created empty input file "($paths.input)"'
    }

    if not ($paths.example | path exists) {
        mkdir ($paths.example | path dirname)
        touch $paths.example
        print $'Created empty example file "($paths.example)"'
    }

    print "---"
    print $"🎄 Type `advent solve ($day)` to run your solution."

    if $download {
        main download $day
    }
}

# Download input and puzzle text.
def "main download" [
    day: int # The day of the month
]: nothing -> nothing {
    validate-day-in-range $day
    let paths = get-paths $day

    mkdir ($paths.input | path dirname) ($paths.puzzle | path dirname)

    ^aoc download --year $env.AOC_YEAR --day $day --input-file $paths.input --puzzle-file $paths.puzzle --overwrite

    print "---"
    print $'🎄 Successfully wrote input to "($paths.input)".'
    print $'🎄 Successfully wrote puzzle to "($paths.puzzle)".'
}

# Read the puzzle text.
def "main read" [
    day: int # The day of the month
]: nothing -> nothing {
    validate-day-in-range $day
    ^aoc read --year $env.AOC_YEAR --day $day
}

# Scaffold, download, and read today's puzzle.
def "main today" []: nothing -> nothing {
    let now = date now
        | date to-timezone "-0500" # Puzzles unlock at midnight UTC-5
        | into record

    if $now.month != 12 {
        error "There is no puzzle today. Run `advent scaffold <day>` instead."
    }

    main scaffold $now.day
    main download $now.day
    main read $now.day
}

# Solve a puzzle.
def "main solve" [
    day: int      # The day of the month
    --submit: int # The part to submit
]: nothing -> nothing {
    validate-day-in-range $day
    if $submit == null {
        run-with-language solve $day
        return
    }

    let solution = run-with-language solve $day | complete
    print --no-newline --stderr $solution.stderr
    print --no-newline $solution.stdout

    if $solution.exit_code != 0 {
        exit $solution.exit_code
    }

    # This is somewhat of a hack... it parses the answer out of each language's
    # solver so that we don't have to implement submission logic for each one.
    # "Part <n>: <answer> (<time>)"
    let answer = $solution.stdout
        | lines
        | parse --regex '^Part (?<part>\d): (?<answer>.+) \(.+\)$'
        | where part == ($submit | into string)
        | get answer.0?

    if $answer == null {
        error $"No answer to submit for part ($submit)"
    }

    print "Submitting result via aoc-cli..."

    ^aoc submit --year $env.AOC_YEAR --day $day -- $submit $answer
}

# Solve all puzzles.
def "main all" []: nothing -> nothing {
    run-with-language all ...(get-all-days)
}

# Run one or more tests.
def "main test" [
    day?: int # The day of the month
]: nothing -> nothing {
    if $day == null {
        run-with-language test
        return
    }

    validate-day-in-range $day
    run-with-language test $day
}

# Time one or more puzzles.
def "main time" [
    day?: int # The day of the month
]: nothing -> nothing {
    if $day == null {
        run-with-language time ...(get-all-days)
        return
    }

    validate-day-in-range $day
    run-with-language time $day
}

# Validate that a day is within the correct range of days for a year.
def validate-day-in-range [day: int]: nothing -> nothing {
    get-all-days | if $day not-in $in {
        error $"Day must be between ($in | first) and ($in | last); got ($day)"
    }
}

# Get all the days that have a puzzle in the year.
def get-all-days []: nothing -> list<int> {
    seq 1 (if ($env.AOC_YEAR | into int) < 2025 { 25 } else { 12 })
}

# Zero-pad a day number to two digits.
def pad-left [day: int]: nothing -> string {
    $day | fill --alignment right --character "0" --width 2
}

# List the data files for a day, as paths from the project folder.
def get-paths [day: int]: nothing -> record<input: string, example: string, puzzle: string> {
    pad-left $day | {
        input: $"../data/inputs/($in).txt"
        example: $"../data/examples/($in).txt"
        puzzle: $"../data/puzzles/($in).md"
    }
}

# List the template files for the language.
def get-templates []: nothing -> table<path: string, name: string> {
    let folder = [$env.AOC_TOOLS_DIR templates $env.AOC_LANGUAGE] | path join

    glob ($folder | path join "**/*") --no-dir
        | wrap path
        | insert name { $in.path | path relative-to $folder }
        | sort-by name
}

# Run a command that each language implements in its own script.
def run-with-language [command: string, ...days: int]: nothing -> nothing {
    let script = [$env.AOC_TOOLS_DIR scripts $"($env.AOC_LANGUAGE).nu"] | path join

    if not ($script | path exists) {
        error $"No script exists for ($env.AOC_LANGUAGE)"
    }

    ^nu $script $command ...($days | each { pad-left $in })
}

# Print a message to standard error and exit with code 1.
def error [message: string]: nothing -> nothing {
    print --stderr $message
    exit 1
}
