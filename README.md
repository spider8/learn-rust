<p align="center"><img src="docs/icon.png" width="160" alt="Learn Rust icon"></p>

<h1 align="center">Learn Rust</h1>

<p align="center"><em>Rust with the compiler at your side</em></p>

<p align="center"><strong>English</strong> · <a href="README.pt-BR.md">Português</a></p>

<p align="center">
A native macOS app for learning Rust by reading short chapters, running every example<br>
and solving exercises graded by tests, with the rustc on your machine.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/macOS-26%2B-black?logo=apple" alt="macOS 26+">
  <img src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white" alt="Swift 6">
  <img src="https://img.shields.io/badge/SwiftUI-Liquid%20Glass-0A84FF" alt="SwiftUI">
  <img src="https://img.shields.io/badge/Rust-edition%202024-B7410E?logo=rust&logoColor=white" alt="Rust, edition 2024">
</p>

![Welcome](docs/screenshots/welcome.png)

## What's inside

- **25 chapters**, from *Hello, compiler* to *Macros and Unsafe Rust*, covering ownership, borrowing, slices, structs, enums, collections, errors, modules, generics and traits, lifetimes, closures and iterators, smart pointers, interior mutability, concurrency, writing tests, cumulative review, 5 practical projects, files & JSON (`serde`), Clippy & Rustfmt, trait objects, `async`/`await` & Tokio, macros and `unsafe` Rust. There are 179 Rust blocks, 170 of which run in the app, including those that fail to compile on purpose, and 24 drawings of the stack and the heap.
- **121 exercises** of four kinds: **Make it compile**, where the file starts out broken and the compiler tells you what to do; **Implement**, where you write functions (or assertions that catch faulty implementations) until the 346 tests pass; **Predict**, where you read a program and bet on what rustc will do before you see it; and **Refactor**, where the code already works and has to keep working without a given word, such as `clone` or `len`.
- **Playground:** a multi-file Rust lab with **24 interactive experiments & full Cargo projects** (basics & `stdin`, memory & allocation, implementation comparisons, multi-file & Cargo, and 5 practical projects) plus **21 chapter examples**, an **Input (`stdin`)** editor, **Debug/Release** profiles, `// rustc --test`, and local **Cargo**, **rustfmt** and **Clippy** support.
- **Errors explained:** the most common codes (E0382, E0384, E0308, E0502, E0038, E0133 and 22 others) come with a short explanation, next to the original message and the full `rustc --explain`.

The whole app exists in English and in Brazilian Portuguese: interface, chapters, exercises, tests and explanations. The **Language** menu switches on the spot, and each language keeps its own progress. On first launch the app follows the first preferred language in macOS (any Portuguese variant opens in Portuguese; everything else, in English). Nothing leaves your machine: the app calls your local `rustc`.

## Chapters

Each chapter is a serif read in a narrow column. Rust blocks have **Run**: rustc compiles and runs the example and the output shows up below it, with the compile and run times. Examples that fail to compile on purpose have **Compile** and show the error, which is what the paragraph is about. Any example can be opened in the Playground.

In the chapters on ownership, borrowing, slices, collections, lifetimes and smart pointers, drawings show the stack and the heap at each step: each function's frame, pointers as arrows, the variable that lost ownership struck out and the block already given back. A pointer to freed memory is drawn dashed in red, which is what the compiler prevents.

![Stack and heap drawing: after the push, the old reference points to freed memory](docs/screenshots/memory.png)

![The Variables and mutability chapter, with one example run and another with an error](docs/screenshots/chapter.png)

## Exercises

Each exercise is a `.rs` file. **⌘↩** compiles the file with its tests and runs each test in its own process, with a 3-second limit. When the file doesn't compile, the tests don't run at all and the panel lists the compiler errors in order, each with a link to its line. When a test fails, the app shows the expected value, the actual one, the panic with the line in your file and what your code printed.

![The Oven time exercise, with a test that overflows the subtraction](docs/screenshots/exercise.png)

Hints open one at a time. The solution is one click away, with a confirmation, and can be loaded into the editor or just compared with yours.

| Chapter | Exercise | Kind | What it practices |
| --- | --- | --- | --- |
| 1 | Hello, compiler | Make it compile | reading the error and following the `help` |
| 1 | Profile card | Implement | `format!`, decimal places and alignment |
| 1 | Does it fit? | Predict | minimum width in format! |
| 2 | Mutable by choice | Make it compile | `let mut` and E0384 |
| 2 | Text that becomes a number | Make it compile | shadowing |
| 2 | Points per correct answer | Make it compile | `const` with an explicit type |
| 2 | Two identical names | Predict | shadowing and scope |
| 3 | One semicolon too many | Make it compile | expressions and E0308 |
| 3 | Oven time | Implement | constants and `saturating_sub` |
| 3 | Rounded percentage | Implement | `as`, integer division and rounding |
| 3 | Volume control | Implement | `u8`, saturation and overflow |
| 3 | Division with a remainder | Implement | tuples as return values |
| 3 | When to convert? | Predict | integer division before a cast |
| 3 | Area without reassignment | Refactor | return expression |
| 4 | A number as a condition | Predict | `if` only takes a `bool` |
| 4 | The value of a loop | Predict | `break` with a value |
| 4 | Collatz sequence | Implement | `while` and `if` as an expression |
| 4 | Fibonacci with a loop | Implement | `for` over a range, without exponential recursion |
| 4 | Both endpoints | Refactor | inclusive range |
| 4 | Review · Tiered fares | Implement | function, condition and tuple |
| 5 | Copy or move | Predict | `Copy` types and `String` |
| 5 | Tuples that copy and tuples that move | Predict | `Copy` in tuples |
| 5 | Ownership coming back | Make it compile | moving into a function and back, E0382 |
| 5 | Measure and give back | Implement | returning ownership in a tuple |
| 5 | A large array | Predict | Copy for arrays |
| 6 | Borrowing to read and to change | Make it compile | `&` and `&mut` as parameters |
| 6 | Is the borrow over yet? | Predict | a borrow lasts until its last use |
| 6 | Looking and changing at the same time | Make it compile | E0502 |
| 6 | Two writers | Make it compile | E0499 |
| 6 | Borrow instead of copying | Refactor | replacing `clone` with references |
| 7 | First and last word | Implement | returning a `&str` from inside the text |
| 7 | Cut at the accent | Predict | ranges count bytes, not letters |
| 7 | The middle of the list | Implement | slices of arrays and short lists |
| 7 | Accept both | Make it compile | `&str` instead of `&String` in parameters |
| 7 | Measuring café | Predict | bytes and characters |
| 7 | Slice without allocating | Refactor | string slice |
| 8 | Rectangles | Implement | `impl`, `&self`, associated functions and `Self` |
| 8 | Print and compare | Make it compile | `#[derive(Debug, PartialEq)]` |
| 8 | The rest from another | Predict | `..other` moves the fields that aren't `Copy` |
| 8 | An account in cents | Implement | `&mut self` and formatting with `{:02}` |
| 9 | Traffic light | Implement | a simple `enum` and `match` |
| 9 | Overlapping ranges | Predict | the first arm that matches |
| 9 | The area of each shape | Implement | variants with data and patterns |
| 9 | The new variant | Make it compile | E0004: `match` has to cover everything |
| 9 | A division that might be missing | Implement | `Option` instead of null |
| 9 | Optional points | Refactor | Option patterns |
| 10 | Fourth in line | Predict | `get` returns an `Option`, indexing panics |
| 10 | Mean and median | Implement | `Vec`, sorting and `Option<f64>` |
| 10 | Counting words | Implement | `HashMap` and `entry` |
| 10 | Backwards | Implement | `chars()` and multi-byte letters |
| 10 | No counting positions | Refactor | `for` over `&v` and `&mut v` |
| 10 | Clean the queue | Refactor | Vec::retain |
| 11 | Stops at the first error | Predict | `?` returns from the function |
| 11 | Parsing a port | Implement | `Result` with an error enum |
| 11 | ? without a Result | Make it compile | E0277: `?` needs a `Result` to return |
| 11 | Adding line by line | Implement | the `?` operator |
| 11 | Does the fallback run? | Predict | evaluation of unwrap_or |
| 11 | The short path | Refactor | propagation with ? |
| 11 | Review · Order line | Implement | slice, tuple and Result |
| 12 | Who is who | Predict | `self`, `super` and `crate` |
| 12 | Locked scoreboard | Make it compile | E0624: private methods |
| 12 | Thermometer | Implement | a private field that enforces a rule |
| 13 | Largest and smallest of anything | Implement | generic functions with `PartialOrd` |
| 13 | Default or its own | Predict | the implementation's method beats the default |
| 13 | Animals that introduce themselves | Implement | implementing a trait and replacing the default method |
| 13 | A point on the screen | Make it compile | implementing `Display` |
| 13 | Convert the error | Make it compile | E0277: `?` converts the error with `From` |
| 13 | Widen without a cast | Refactor | From and lossless conversion |
| 14 | The longest one | Make it compile | E0106: saying where the reference comes from |
| 14 | Short scope | Predict | the result lives as long as the shorter one |
| 14 | Tied too tightly | Make it compile | E0597: tying only the parameter the output comes from |
| 14 | Words of a sentence | Implement | a struct with a lifetime |
| 15 | A closure that changes things | Make it compile | E0596: calling an `FnMut` closure |
| 15 | When map runs | Predict | iterators are lazy |
| 15 | Class grades | Implement | `filter`, `map`, `count`, `sum` and `collect` |
| 15 | Countdown | Implement | implementing `Iterator` |
| 15 | No loops | Refactor | `map`, `filter`, `collect` and `all` instead of `for` |
| 15 | Stop at the first | Refactor | lazy search |
| 15 | Review · Podium | Implement | lifetimes, tuples and iterators |
| 16 | A folder inside a folder | Make it compile | E0072: a recursive type needs a `Box` |
| 16 | Linked list | Implement | `Box` in a recursive type |
| 16 | How many owners | Predict | `Rc` counts the owners |
| 16 | A temporary owner | Predict | Weak and upgrade |
| 16 | Live shortcuts | Implement | Weak::upgrade and filter_map |
| 17 | The reader is still here | Predict | RefCell guard lifetime |
| 17 | Release the guard | Refactor | RefMut scope |
| 17 | Shift change | Implement | Cell::replace |
| 17 | Try without panicking | Implement | try_borrow_mut |
| 18 | Taking it to the thread | Make it compile | E0373: `move` in the thread's closure |
| 18 | Splitting the work | Implement | `spawn`, `JoinHandle`, `join` and `Arc<Mutex<T>>` |
| 18 | The last sender | Predict | queued mpsc messages |
| 18 | The last message | Implement | channel shutdown |
| 18 | Double on another thread | Implement | spawn, move and JoinHandle |
| 19 | The missed case | Predict | boundaries and assert_eq! |
| 19 | Test capacity | Implement | assert! and boundary cases |
| 19 | Test the bounds | Implement | assert_eq! at boundaries |
| 19 | Return value and state | Implement | side effects on &mut Vec |
| 19 | Distinguish errors | Implement | assertions on Result |
| 20 | Parse a reading | Implement | slices, error enum and Result |
| 20 | Totals by station | Implement | BTreeMap, i64 and ordering |
| 20 | Filter and highlight | Implement | lifetimes, iterators and Option |
| 20 | Complete report | Implement | cumulative course review |
| 21 | Project · Calculator | Implement | recursive parser, precedence and Result |
| 21 | Project · Banking system | Implement | invariants, integer cents and atomic transfers |
| 21 | Project · Text analyzer | Implement | Unicode, HashMap and deterministic sorting |
| 21 | Project · Task manager | Implement | in-memory CRUD and text serialization |
| 21 | Project · Parallel processor | Implement | batched threads, JoinHandle and ordered aggregation |
| 22 | Joining an absolute path | Predict | Path::join with a root |
| 22 | Save and load config | Implement | std::fs, Path and BTreeMap |
| 22 | Serialize to JSON | Implement | string escaping and JSON formatting |
| 22 | The Clippy way | Refactor | is_empty and no needless clone |
| 23 | The weight of dyn | Predict | fat pointer for Box<dyn Trait> |
| 23 | Make it dyn-compatible | Make it compile | dyn compatibility and E0038 |
| 23 | Heterogeneous rule pipeline | Implement | Vec<Box<dyn Trait>> and polymorphism |
| 24 | A future nobody awaited | Predict | lazy execution of async fn |
| 24 | Implement a Future | Implement | Future, Pin and Poll |
| 24 | Join two futures | Implement | join Future combinator |
| 25 | Does the macro touch my variable? | Predict | hygiene in macro_rules! |
| 25 | HashMap macro | Implement | macro_rules! with repetitions |
| 25 | Reading through a raw pointer | Make it compile | raw pointers and E0133 |
| 25 | Safe swap over unsafe | Implement | safety invariants and ptr::swap |

In a **Predict** exercise, the program is read-only. Once you answer, the app shows whether you got it right, explains why and compiles the program for real, with rustc's output or error next to the explanation. In a **Refactor**, the forbidden words (outside comments and quoted strings) reject the answer before it compiles, with the line of each one.

![A Predict exercise answered wrong, with the explanation and error E0382](docs/screenshots/predict.png)

## Playground

![The Playground with error E0382](docs/screenshots/playground.png)

The Playground runs single- or multi-file projects via `rustc` or **Cargo**, in **Debug** (where integer overflow and out-of-bounds indexing panic) or **Release** (optimizations on, for timing comparisons). Use the tab bar to add `.rs` modules, edit `Cargo.toml`, format with `rustfmt`, lint with `cargo clippy`, or export a standalone Cargo folder; use the **Input (`stdin`)** tab to pass standard input; press **⌘↩** to run and **⇧⌘↩** to run tests (`rustc --test` or `cargo test`). The inspector includes 24 categorized interactive experiments and complete practical projects alongside all 21 chapter examples. Execution stops after 5 seconds and the project is saved between launches.

## Running it

Requirements: macOS 26 or later, Xcode 26 (or the Swift 6.2 toolchain) and Rust installed with [rustup](https://rustup.rs):

```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
```

The app looks for `rustc` in `$CARGO_HOME/bin`, `~/.cargo/bin`, `/opt/homebrew/bin` and `/usr/local/bin`. Without it, the chapters can still be read, and the welcome screen shows how to install it and a button to look again. To link the executable, rustc uses the `cc` from the Xcode Command Line Tools.

```bash
git clone https://github.com/spider8/learn-rust.git
```

```bash
cd learn-rust && ./build.sh run
```

`build.sh` compiles in release mode, compiles the icon and assembles `build/Learn Rust.app`. With `run`, it also opens the app. You can open straight into a screen, for example `./build.sh run -route exercise:forno` or `-route chapter:variaveis` (the ids are the same in both languages). The other arguments are in the header of `build.sh`: `-lang en` or `-lang pt` (opens in that language for this run only, without changing the one picked in the menu), `-appearance light`, `-window 1160x680`, `-test solution` (runs the tests on launch, without saving to your progress) and `-toolchain missing` (pretends Rust isn't installed).

The window needs at least 1160 × 732 pt with the sidebar and the panel open.

Progress (each exercise's code, opened hints, chapters read and the Playground) is kept in `~/Library/Application Support/LearnRust/`, in `progress-en.json` for English and `progresso.json` for Portuguese. **Learn Rust › Reset Progress…** erases the current language's progress after a confirmation.

### Tests

```bash
swift test
```

With rustc installed, the 48 tests (some repeated for each exercise or language) check, in both languages, that:

- each exercise's solution passes every test, and the starter code doesn't (in **Implement** exercises it compiles and fails; in **Make it compile** it doesn't compile, and the error code the exercise mentions is the one rustc gives; in **Refactor** it uses the forbidden word);
- 105 plausible wrong answers per language fail at least one test or are rejected;
- the right answer to each **Predict** is what rustc does with the program: the same error, the same output or the same panic;
- each chapter example does what the text says: it compiles and runs without warnings, doesn't compile (with the error code the text mentions), panics or warns, according to the block's tag;
- every memory drawing in the chapters parses without errors, and every section heading is second-level;
- an infinite loop is stopped, both in a program and in a test, and a process's output arrives whole, without waiting for a child process left running;
- errors, panics, `assert_eq!` and what the test printed are read from rustc's output;
- English and Portuguese have the same chapters, sections, examples (with the same tags), exercises, tests, hints and Predict answers, and neither has sentences left over from the other language;
- the language on first launch comes from the macOS preferences, and the error glossary has the same entries in both languages.

Without rustc, the tests that need it are skipped.

## Shortcuts

| Shortcut | Action |
| --- | --- |
| ⌘↩ | Test the exercise (or answer, in a **Predict**), or run the Playground |
| ⇧⌘↩ | Run tests in the Playground (`rustc --test` or `cargo test`) |
| ⌘[ and ⌘] | Previous and next exercise |
| ⌥⌘0 | Show or hide the panel |
| ⌘+, ⌘− and ⌘0 | Make text bigger, smaller and back to normal |

## Layout

```
Sources/RustCore/      the core, with no UI: finds rustc, compiles, runs and reads the output
  Toolchain.swift        where rustc is and which environment to call it with
  RustRunner.swift       exercise tests and running the Playground (rustc and Cargo) and examples
  PlaygroundProject.swift multi-file workspace, Cargo export and 19 bilingual experiments
  PlaygroundProjects.swift 5 complete practical Cargo projects (calculator, bank, text analyzer, tasks, parallel processor)
  Diagnostic.swift       errors and warnings from --error-format=json
  ErrorGlossary.swift    explanations of the most common errors, in English and Portuguese
  Course.swift           chapters and exercises read from Resources/<language>/
  AppLanguage.swift      the two languages and which one to open in
  MemoryDiagram.swift    the format of the stack and heap drawings
  Highlighter.swift      Rust syntax highlighting
Sources/LearnRust/     the SwiftUI app
Resources/en/, pt/     the course in each language, with the same ids:
  chapters/              the chapters in Markdown and the index
  exercises/             each exercise: statement, starter code, solution and tests
Tests/RustCoreTests/   core tests and wrong answers for each exercise (WrongAnswers/en and pt)
Icon/                  the layered icon (Icon Composer) and the script that compiles it
```

The chapter code blocks follow mdBook's tags, and are the same in both languages: `rust` runs, `rust,playground` also lists the example in the Playground panel, `rust,compile_fail` fails to compile on purpose, `rust,should_panic` panics, `rust,ignore` is only shown. There is one extra tag, `rust,aviso`, for examples that exist to show a compiler warning, and the expected error code can come along: `rust,compile_fail,E0382`.

A ` ```memoria ` block becomes a drawing. A line with no indent opens a stack frame (the function's name) or the `heap`; indented lines are `name: value`, where the value is text, `moved` or `-> target note`, and the target is a heap block, one of its cells counting from zero (`a[4]`, for a slice that starts in the middle) or `frame.variable`. In the heap, `id: [c e l l s]` or `id: freed`. A `--- title` line starts a new step. The Portuguese chapters write `movido` and `liberado`; both spellings work in either language.

```
main
  name: -> a  len 6, cap 6
heap
  a: [F e r r i s]
```

## License

MIT. The text and exercises are original. The order of topics follows [the official book](https://doc.rust-lang.org/book/), and the idea behind the **Make it compile** exercises comes from [Rustlings](https://github.com/rust-lang/rustlings) (MIT).
