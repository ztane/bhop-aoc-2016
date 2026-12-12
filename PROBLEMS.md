# Problems found while solving AoC 2016 in BunnyHopper

Compiler: `bhopc` built from https://github.com/bhop-lang/bhop at commit `32fd4d3`
(Linux x86-64, GCC). "Friction" is a design choice that cost time; "missing" is a
library gap; "bug" is behavior that looks wrong.

| # | Day | Kind | Problem | Workaround |
|---|-----|------|---------|------------|
| 1 | — | friction | `bhopc --version` is an unknown command; there's no way to print the compiler version. | Use the git commit. |
| 2 | 1 | missing | No integer `abs` in the prelude or `std/math` (`bhopc info --search abs` finds nothing). | Wrote `aoc.abs`. |
| 3 | 1 | friction | Ignoring a `bool` result (`seen.insert(0);`) is a hard error (`unused-result`), not a warning. | `_ = seen.insert(0);` |
| 4 | 1 | friction | An unused `catch (e)` binding is a hard error (`unused-binding`). | `catch { ... }` without the binding. |
| 5 | 1 | friction | `[]u8` cannot be a local: `let b = s.bytes();` is `parameter-only-type`, so a byte loop has to call `s.bytes()[i]` every time or pass the slice to a helper function. | Repeated `s.bytes()[i]`. |
| 6 | 5 | friction | `for (i in 0..16)` makes `i` an `i64`, so `arr[i]` fails with `index-not-usize`. The range doesn't take its type from how the variable is used. | `for (i in 0..(16 as usize))`. |
| 7 | 5 | friction | In `mask & (1 << k)` with a `u32` mask, the literal `1` defaults to `i64` instead of taking `u32` from the other operand (`operand-type-mismatch`). | `(1 as u32) << k`. |
| 8 | 5 | missing | No MD5 (or other digest) in `std` or `pkg`; days 5, 14 and 17 need it. | Wrote MD5 in `aoc/md5.bhop` (checked against `md5sum`). |
| 9 | — | missing | No list constructor for `n` copies of a value (like `vec![x; n]`); `[N]T{}` only works for compile-time `N`. | Wrote `aoc.filled`. |
| 10 | 5 | perf | MD5 on the default native backend (`--opt=3`) runs about 2M hashes/s; `--backend=c` is about 1.5× faster on the same code (0.69 s vs 1.05 s for 2M hashes). | Noted; native stays the default for now. |
| 11 | 5, 14 | perf | Root cause of #10: the native x86-64 backend keeps nearly every intermediate on the stack (`md5_compress` has a 3.5 KB frame; every value is stored and reloaded), and it doesn't remove the bounds check on `blk[off + k]` even with constant `k`. Rewriting MD5 (built-in `rotate_left`, full unroll with literal constants) changed nothing. | Hashed in parallel with `par.map`: day 5 went from 19 s to 3.8 s, day 14 from 30 s to 8.5 s. |
| 12 | 13 | docs | `count_ones`, `rotate_left` and the other integer methods are in spec 3.2 but `bhopc info u64` and `bhopc info --search popcount` don't show them. | Found them by grepping `spec/`. |
| 13 | 14, 17 | friction | `fmt.str` (used throughout the cheatsheet) needs `import "std/fmt"`; without it the error is a bare `undefined-name: fmt is not declared`, with no hint to import the module. | Added the import. |

## What worked well

- Once the code type-checked, every day gave the right answer on its first
  run; no day ever printed a wrong answer. The only later trouble was speed
  (#10, #11).
- The compiler is fast: a clean build of a day is well under a second, so
  edit-compile-run felt like a scripting language.
- `Set`, `Map`, `Deque`, `sort.sort` and `par.map` worked from their
  `bhopc info` signatures alone.
- `par.map` made it a ten-line change to spread the MD5 searches (days 5, 14)
  across cores.
- Diagnostics are precise (file:line:col plus a slug such as
  `index-not-usize`), which made each fix quick.
