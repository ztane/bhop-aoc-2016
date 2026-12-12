# Problems found while solving AoC 2016 in BunnyHopper

Compiler: `bhopc` built from https://github.com/bhop-lang/bhop at commit `32fd4d3`
(Linux x86-64, GCC). "Friction" is a design choice that cost time; "missing" is a
library gap; "perf" is slow generated code; "docs" is missing documentation.
"Upstream" links the pull request or issue filed for it. #3, #4 and #5 are
deliberate design choices and weren't filed.

| # | Day | Kind | Problem | Workaround | Upstream |
|---|-----|------|---------|------------|---|
| 1 | — | friction | `bhopc --version` is an unknown command; there's no way to print the compiler version. | Use the git commit. | bhop-lang/bhop#1 |
| 2 | 1 | docs | `abs`, `min`, `max` and `clamp` exist in `std/math` (`math.abs[i64](x)`), but `bhopc info std/math` shows only `PI` and `TAU`: `info` skips every `kernel` function. The cheatsheet's `max[i32](a, b)` also needs the `math.` prefix. I first reported them as missing. | Wrote `aoc.abs`; `math.abs` would have done. | bhop-lang/bhop#4 |
| 3 | 1 | friction | Ignoring a `bool` result (`seen.insert(0);`) is a hard error (`unused-result`), not a warning. | `_ = seen.insert(0);` | — |
| 4 | 1 | friction | An unused `catch (e)` binding is a hard error (`unused-binding`). | `catch { ... }` without the binding. | — |
| 5 | 1 | friction | `[]u8` cannot be a local: `let b = s.bytes();` is `parameter-only-type`, so a byte loop has to call `s.bytes()[i]` every time or pass the slice to a helper function. | Repeated `s.bytes()[i]`. | — |
| 6 | 5 | friction | `for (i in 0..16)` makes `i` an `i64`, so `arr[i]` fails with `index-not-usize`. The range doesn't take its type from how the variable is used. | `for (i in 0..(16 as usize))`. | bhop-lang/bhop#3 |
| 7 | 5 | friction | In `mask & (1 << k)` with a `u32` mask, the literal `1` defaults to `i64` instead of taking `u32` from the other operand (`operand-type-mismatch`). | `(1 as u32) << k`. | bhop-lang/bhop#3 |
| 8 | 5 | missing | No MD5 in `std` or `pkg`; days 5, 14 and 17 need it. The only digest is `oauth.sha256`, inside `pkg/oauth`. | Wrote MD5 in `aoc/md5.bhop` (checked against `md5sum`). | bhop-lang/bhop#5, PR bhop-lang/bhop#10 (`pkg/digest`: SHA-2, SHA-3, SHAKE, Keccak, MD5, SHA-1) |
| 9 | — | missing | No list constructor for `n` copies of a value (like `vec![x; n]`); `[N]T{}` only works for compile-time `N`. | Wrote `aoc.filled`. | bhop-lang/bhop#4 |
| 10 | 5 | perf | MD5 on the default native backend (`--opt=3`) runs about 2M hashes/s; `--backend=c` is about 1.5× faster on the same code (0.69 s vs 1.05 s for 2M hashes). | Noted; native stays the default for now. | bhop-lang/bhop#6 |
| 11 | 5, 14 | perf | Root cause of #10, measured on `md5_compress` (16 message words + 4 state words live, more than x86-64 has registers): the native backend emits 2,649 instructions with 972 stack loads/stores and a 3,504-byte frame; the C backend emits 1,476 with 49 and a 56-byte frame. The native backend also lowers `rotate_left` to `shl`/`shr`/`or` (0 `rol` vs 44) and leaves no-op moves like `mov %r12d,%r12d`. Both backends keep all 64 per-byte bounds checks. With few live values (a 4-accumulator loop) the native backend keeps everything in registers, but is still 1.6× slower than the C backend. Rewriting MD5 (`rotate_left`, full unroll) changed nothing. | Hashed in parallel with `par.map`: day 5 went from 19 s to 3.8 s, day 14 from 30 s to 8.5 s. | bhop-lang/bhop#6 |
| 12 | 13 | docs | `count_ones`, `rotate_left` and the other integer methods are in spec 3.2 but `bhopc info u64` and `bhopc info --search popcount` don't show them. | Found them by grepping `spec/`. | bhop-lang/bhop#2 |
| 14 | — | bug | `pkg/oauth` doesn't compile on Linux: `crypto-linux.c` uses `mode_t` without a POSIX feature-test macro, so Railgun doesn't build either. Found while writing `pkg/digest`. | — | PR bhop-lang/bhop#9 |
| 15 | — | bug | `bhopc fmt` writes `"abc" .bytes()` and `~b[i]& c`, and drops continuation-line indentation. | Restructured the lines in `pkg/digest`. | bhop-lang/bhop#11 |
| 16 | — | friction | A leading `0` isn't octal (`0777` is 777; octal is `0o777`), and it compiles silently, so a constant copied from C changes value. Hex `0x`, octal `0o`, binary `0b` and `_` separators are all supported. | — | PR bhop-lang/bhop#12 (`0777` becomes `error[leading-zero]`) |
| 13 | 14, 17 | friction | `fmt.str` (used throughout the cheatsheet) needs `import "std/fmt"`; without it the error is a bare `undefined-name: fmt is not declared`, with no hint to import the module. | Added the import. | bhop-lang/bhop#8 |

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
