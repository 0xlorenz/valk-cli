# valk-cli

Build fast, ergonomic command-line tools in pure Valk — options, nested subcommands, auto-generated help, shell tab completion, and a zero-allocation tokenizer with zero external dependencies.

**[Documentation](https://0xlorenz.github.io/valk-cli/) · [Step-by-Step Guide](https://0xlorenz.github.io/valk-cli/tutorial.html) · [Recipes](https://0xlorenz.github.io/valk-cli/gallery.html) · [API Reference](docs/api.md)**

![valk-cli auto-generated help preview](site/images/cli-help.svg)

## Install

Requires Valk 0.12.0 or newer.

```sh
vman install github.com/0xlorenz/valk-cli
```

## Quick start

```rust
use cli

fn main(args: Array[String]) {
    let app = cli.App.new("greet", "Greet someone", "1.0.0")
    app.root.option("times", "n", "How often to greet", "1")
    app.root.flag("loud", "l", "Greet in capitals")
    app.root.argument("name", "Who to greet", true)
    app.root.on_run(fn(ctx: cli.Context) i32 !cli.Error {
        let times = ctx.int("times", 1) !>
        if times < 1 : throw .invalid_value("--times must be above zero", ctx.command.path())
        let i: int = 0
        while i++ < times {
            let line = "Hello " + ctx.arg("name") + "!"
            println(ctx.flag("loud") ? line.upper() : line)
        }
        return 0
    })
    exit(app.run(args))
}
```

```sh
$ greet Ada -n 2 --loud
HELLO ADA!
HELLO ADA!
```

Want to build a full multi-subcommand CLI? Follow the **[Step-by-Step Guide](https://0xlorenz.github.io/valk-cli/tutorial.html)**.

## Highlights

- **POSIX & GNU parsing** — Long/short options (`--out file`, `--out=file`, `-ofile`), combined & counted flags (`-vvv`), negatable flags (`--no-color`), `--` passthrough, and `@file` response-file expansion.
- **Rich options & constraints** — Choices, defaults, delimited lists, custom validators, `conflicts`, `requires`, `implies`, option groups (`mutually_exclusive`, `require_one_of`, `require_together`), and `app.env_prefix` auto-mapping.
- **Typed getters** — Built-in `int`, `uint`, `float`, `bool`, `duration_ms`/`duration_ns` (`1h30m`), `size` (`2GiB`), `map` (`key=value`), and list getters on `cli.Context`.
- **Subcommands & hooks** — Arbitrarily nested commands, aliases, default & hidden subcommands, deprecation warnings, global flags/options, and `on_before_run` / `on_after_run` lifecycle hooks.
- **Auto-generated help, docs & typo errors** — TTY- and `NO_COLOR`-aware colored `--help`, word wrapping, Levenshtein typo suggestions, plus one-call `app.markdown()` and `app.man_page()` export.
- **Shell tab completion** — Built-in `completion` scripts for **bash**, **zsh**, **fish**, and **PowerShell** with descriptions, dynamic completers, and deterministic testing via `app.complete()`.

## Testing without subprocesses

```rust
let ctx = app.parse(.{ "greet", "Ada", "-n", "2", "--loud" }) ! panic(E.message)
assert(ctx.arg("name") == "Ada")
assert(ctx.int("times", 1) == 2)
assert(ctx.flag("loud"))
```

<details>
<summary><strong>High-performance &amp; zero-allocation APIs</strong></summary>

Alongside the ergonomic `App` / `Command` / `Context` API, `valk-cli` provides zero-allocation and streaming primitives:

| Task | Ergonomic API | Zero-Alloc / Streaming API |
| :--- | :--- | :--- |
| Tokenizing argv | `app.parse(args)` / `app.run(args)` | `cli.Scanner.new(args)` + `scan.next()` / `scan.reset(...)` |
| Help &amp; usage text | `app.help()`, `cmd.usage()`, `cmd.path()` | `app.help_into(out)`, `cmd.usage_into(out)`, `cmd.path_into(out)` |
| Docs generation | `app.markdown()`, `app.man_page()` | `app.markdown_into(out)`, `app.man_page_into(out)` |
| Completion scripts | `app.completion_script(shell)` | `app.completion_script_into(shell, out)` |
| Value parsing | `ctx.duration_ms(...)`, `ctx.size(...)` | `cli.parse_bool`, `cli.parse_duration_ms`, `cli.parse_duration_ns`, `cli.parse_size` |

</details>

## Run the included example

```sh
make example
```

## Development

```sh
make test         # Run the test suite
make lint         # Lint with --deny-warnings
make example      # Build and run the greet example
make docs         # Regenerate docs/api.md and docs/api-full.md
make site-images  # Regenerate documentation terminal SVGs
make site-serve   # Preview docs locally at http://localhost:8000
```

## License

[MIT](LICENSE).
