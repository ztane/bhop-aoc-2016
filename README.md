# Advent of Code 2016 in BunnyHopper

All 25 days of [Advent of Code 2016](https://adventofcode.com/2016), solved in
[BunnyHopper](https://github.com/bhop-lang/bhop), a young systems language
with C-like syntax. Every answer was checked against the answers that
adventofcode.com had already accepted from an earlier Python solution.

[`PROBLEMS.md`](PROBLEMS.md) lists the problems with the language, compiler and
library found along the way.

## Layout

| Path | What |
|---|---|
| `2016/dayNN.bhop` | One solution per day; prints part 1 and part 2 on separate lines. |
| `2016/aoc/` | Helpers: `input()`, `int()`, `ints()`, `abs()`, `filled()`, and an MD5 implementation (`md5()`, `hex32()`, `nibble()`). |
| `2016/bunny/` | The assembunny interpreter shared by days 12, 23 and 25, with shortcuts for its add and multiply loops. |
| `bhop/` | The compiler, as a git submodule pinned to the commit used here. |
| `run.sh` | Builds each day, runs it on its input and checks the output. |

Puzzle inputs, the puzzle text and answers are not included. Advent of Code
asks people not to republish them.

## Running

```sh
git clone --recurse-submodules <this repository>
make -C bhop -j4                      # builds bhop/bootstrap/build/bhopc (needs a C11 compiler)
mkdir -p inputs/2016                  # then save your inputs as inputs/2016/day01.txt ...
./run.sh                              # build every day with --opt=3 and run it
./run.sh 5 14                         # only some days
```

To check results, put your answers in `answers-2016.txt`, one line per day:
`day01:<part 1> <part 2>`. Without that file `run.sh` prints the answers
without checking them.

Each solution takes its input file as its only argument:

```sh
bhop/bootstrap/build/bhopc build --opt=3 2016/day11.bhop -o build/day11
build/day11 inputs/2016/day11.txt
```

## Notes

- Days 5 and 14 search MD5 hashes in parallel batches with `par.map` from
  `pkg/par`.
- Day 8 prints the screen to standard error and reads the letters with a small
  glyph table.
- Day 11 searches states that keep only the sorted (generator floor, chip
  floor) pairs, since pairs of elements are interchangeable.
- Day 21 part 2 unscrambles by trying all 40,320 orderings.
