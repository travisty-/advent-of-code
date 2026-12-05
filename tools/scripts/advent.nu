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

# Scaffold project files from a language template.
def "main scaffold" [
    day: int    # The day of the month
    --download  # Download the input and puzzle text
    --overwrite # Overwrite existing project files
]: nothing -> nothing {
    validate-day-in-range $day
    let paths = get-paths $day
    let files = render-template $day

    if ($files | is-empty) {
        error $"No template exists for ($env.AOC_LANGUAGE)"
    }

    if not $overwrite {
        for file in $files {
            if ($file.path | path exists) {
                error $"Failed to create module file '($file.path)'"
            }
        }
    }

    for file in $files {
        mkdir ($file.path | path dirname)
        $file.content | save --force=$overwrite $file.path
        print $"🎅 Created module file '($file.path)'"
    }

    if not ($paths.input | path exists) {
        mkdir ($paths.input | path dirname)
        touch $paths.input
        print $"🎅 Created empty input file '($paths.input)'"
    }

    if not ($paths.example | path exists) {
        mkdir ($paths.example | path dirname)
        touch $paths.example
        print $"🎅 Created empty example file '($paths.example)'"
    }

    if $download {
        print "---"
        main download $day
    }

    print "---"
    print $"🎄 Type `advent solve ($day)` to run your solution"
}

# Download the input and puzzle text.
def "main download" [
    day: int # The day of the month
]: nothing -> nothing {
    validate-day-in-range $day
    let paths = get-paths $day

    mkdir ($paths.input | path dirname) ($paths.puzzle | path dirname)

    aoc download $day --input-file $paths.input --puzzle-file $paths.puzzle --overwrite

    print $"🎅 Saved input to '($paths.input)'"
    print $"🎅 Saved puzzle to '($paths.puzzle)'"
}

# Read the puzzle text.
def "main read" [
    day: int # The day of the month
]: nothing -> nothing {
    validate-day-in-range $day
    aoc read $day
}

# Scaffold, download, and read today's puzzle.
def "main today" []: nothing -> nothing {
    let now = date now
        | date to-timezone "-0500" # Puzzles unlock at midnight UTC-5
        | into record

    if $now.month != 12 {
        error "There is no puzzle today. Run `advent scaffold <day>` instead"
    }

    main scaffold $now.day --download
    main read $now.day
}

# Solve a puzzle.
def "main solve" [
    day: int      # The day of the month
    --submit: int # The part to submit
]: nothing -> nothing {
    validate-day-in-range $day
    validate-day-is-scaffolded $day
    if $submit == null {
        dispatch solve $day
        return
    }

    validate-part-in-range $submit
    if (try { open --raw (get-paths $day).input } | is-empty) {
        error $"No input exists for day ($day). Run `advent download ($day)` first"
    }

    let solution = dispatch solve $day | tee { print --no-newline }

    # This is somewhat of a hack... it parses the answer out of each language's
    # solver so that we don't have to implement submission logic for each one.
    # "Part <n>: <answer> (<time>)"
    let answer = $solution
        | lines
        | parse --regex '^Part (?<part>\d): (?<answer>.+) \(.+\)$'
        | where part == ($submit | into string)
        | get answer.0?

    if $answer == null {
        error $"No answer to submit for part ($submit)"
    }

    print "🦌 Submitting answer..."

    aoc submit $day -- $submit $answer
}

# Solve all of the puzzles.
def "main all" []: nothing -> nothing {
    dispatch all ...(get-scaffolded-days)
}

# Run one or more tests.
def "main test" [
    day?: int # The day of the month
]: nothing -> nothing {
    if $day == null {
        dispatch test
        return
    }

    validate-day-in-range $day
    validate-day-is-scaffolded $day
    dispatch test $day
}

# Time one or more puzzles.
def "main time" [
    day?: int # The day of the month
]: nothing -> nothing {
    if $day == null {
        dispatch time ...(get-scaffolded-days)
        return
    }

    validate-day-in-range $day
    validate-day-is-scaffolded $day
    dispatch time $day
}

# Validate that a day is within the correct range of days for a year.
def validate-day-in-range [day: int]: nothing -> nothing {
    get-all-days | if $day not-in $in {
        error $"Day must be between ($in | first) and ($in | last); got ($day)"
    }
}

# Validate that a day has been scaffolded.
def validate-day-is-scaffolded [day: int]: nothing -> nothing {
    let files = render-template $day | get path

    if ($files | is-not-empty) and not ($files | any { path exists }) {
        error $"No solution exists for day ($day). Run `advent scaffold ($day)` first"
    }
}

# Validate that a part is one of the two parts of a puzzle.
def validate-part-in-range [part: int]: nothing -> nothing {
    if $part not-in [1 2] {
        error $"Part must be 1 or 2; got ($part)"
    }
}

# Get all the days that have a puzzle for the year.
def get-all-days []: nothing -> list<int> {
    seq 1 (if ($env.AOC_YEAR | into int) < 2025 { 25 } else { 12 })
}

# Get the days that have been scaffolded for the year.
def get-scaffolded-days []: nothing -> list<int> {
    get-all-days | where { render-template $in | get path | any { path exists } }
}

# List the data files for a day, as paths from the project folder.
def get-paths [day: int]: nothing -> record<input: string, example: string, puzzle: string> {
    pad-left $day | {
        input: $"../data/inputs/($in).txt"
        example: $"../data/examples/($in).txt"
        puzzle: $"../data/puzzles/($in).md"
    }
}

# Render the language template for a day.
def render-template [day: int]: nothing -> table<path: string, content: string> {
    let folder = [$env.AOC_TOOLS_DIR templates $env.AOC_LANGUAGE] | path join

    if not ($folder | path exists) {
        return []
    }

    cd $folder
    glob "**/*.tmpl" | sort | each {
        let path = $in
            | path relative-to $folder
            | str replace --regex '\.tmpl$' ""
            | str replace --all "{{ year }}" $env.AOC_YEAR
            | str replace --all "{{ day }}" (pad-left $day)

        let content = open --raw $in
            | str replace --all "{{ year }}" $env.AOC_YEAR
            | str replace --all "{{ day }}" (pad-left $day)

        { path: $path, content: $content }
    }
}

# Run an aoc-cli command for a day with its info lines hidden.
def --wrapped aoc [command: string, day: int, ...arguments]: nothing -> nothing {
    RUST_LOG=WARN ^aoc $command --year $env.AOC_YEAR --day $day ...$arguments
}

# Dispatch a command to the language script.
def dispatch [command: string, ...days: int]: nothing -> nothing {
    let script = [$env.AOC_TOOLS_DIR scripts $"($env.AOC_LANGUAGE).nu"] | path join

    if not ($script | path exists) {
        error $"No script exists for ($env.AOC_LANGUAGE)"
    }

    ^nu $script $command ...($days | each { pad-left $in })
}

# Print a message to standard error and exit with code 1.
def error [message: string]: nothing -> nothing {
    print --stderr $"🔔 ($message)"
    exit 1
}

# Zero-pad a day number to two digits.
def pad-left [day: int]: nothing -> string {
    $day | fill --alignment right --character "0" --width 2
}
