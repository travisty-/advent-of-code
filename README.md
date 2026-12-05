# Advent of Code

This is my personal monorepo containing solutions to [Advent of Code](https://adventofcode.com) puzzles in various languages.
I typically use this event to learn about languages and ecosystems that I don't get much exposure to professionally.

## Layout

```text
.
├── src/                    # Solutions by year and language
│   └── <year>/
│       ├── data/           # Puzzle data for <year>
│       │   ├── examples/   # Example inputs (committed)
│       │   ├── inputs/     # Puzzle inputs (gitignored)
│       │   └── puzzles/    # Puzzle text (gitignored)
│       └── <language>/
└── tools/                  # Tools, scripts, templates, etc.
    ├── common/             # Common development environment
    ├── libraries/          # Language-specific shared libraries
    │   └── <language>/
    ├── scripts/            # Provides a common interface across languages
    │   ├── advent.nu       # Implements language-agnostic commands (e.g. download, read)
    │   └── <language>.nu   # Implements language-specific commands (e.g. test, time)
    └── templates/          # Language-specific templates for scaffolding
        └── <language>/
```

## Usage

These commands can be run from a project leaf (`src/<year>/<language>`):

| Command                              | Description                                                                      |
| ------------------------------------ | -------------------------------------------------------------------------------- |
| `advent scaffold <day>`              | Scaffolds project files from a language template                                 |
| `advent scaffold <day> --download`   | Scaffolds, then downloads the input and puzzle text                              |
| `advent scaffold <day> --overwrite`  | Scaffolds and overwrites existing project files                                  |
| `advent download <day>`              | Downloads the input and puzzle text for `<day>`                                  |
| `advent read <day>`                  | Prints the puzzle text for reading in your console                               |
| `advent today`                       | Scaffolds, downloads, and reads the puzzle for today                             |
| `advent solve <day>`                 | Solves the puzzle for `<day>` using its input                                    |
| `advent solve <day> --submit <part>` | Solves, then submits the answer for `<day>` and `<part>`                         |
| `advent all`                         | Solves the puzzle for every scaffolded day using its input                       |
| `advent test <day?>`                 | Runs the tests for `<day>` (or every scaffolded day) using its example           |
| `advent time <day?>`                 | Times the solution for `<day>` (or every scaffolded day) and reports the average |

Put your session cookie in `~/.config/adventofcode.session`.

## What is it?

Advent of Code is an Advent calendar of small programming puzzles for a variety of skill levels that can be solved in any programming language you like.
People use them as interview prep, company training, university coursework, practice problems, a speed contest, or to challenge each other.

You don't need a computer science background to participate - just a little programming knowledge and some problem solving skills will get you pretty far.
Nor do you need a fancy computer; every problem has a solution that completes in at most 15 seconds on ten-year-old hardware.
