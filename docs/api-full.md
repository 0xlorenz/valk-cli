
# Documentation

Namespaces: [main](#main)

---

# main

## Enums for 'main'

```js
// Controls how a shell falls back when completing an option or argument.
+ enum CompleteMode { default, files, directories, no_files }
// The shells that can be taught to complete a program.
+ enum Shell { bash, zsh, fish, powershell }
```

### CompleteMode

Controls how a shell falls back when completing an option or argument.

### Shell

The shells that can be taught to complete a program.

## Functions for 'main'

```js
// Expands `@file` response-file tokens in `args` (keeping `args[0]` untouched and stopping after `--`).
+ fn expand_argfiles(args: Array[String], max_depth: uint (8)) Array[String] !Error
// Returns the help text of a command: what it does, how it is used, and every command, option and argument it has.
+ fn help_text(command: Command, version: String (""), env_prefix: String ("")) String
// Writes the help text of a command directly into `out` without allocating an intermediate full string.
+ fn help_text_into(command: Command, out: Writer, version: String (""), use_colors: ?bool (null), max_width: uint (0), env_prefix: String ("")) void
// Generates a Unix man page (troff/roff format) for `command` (default section `1`).
+ fn man_page(command: Command, version: String (""), section: uint (1), env_prefix: String ("")) String
// Streams a Unix man page (troff/roff format) for `command` directly into `out`.
+ fn man_page_into(command: Command, out: Writer, version: String (""), section: uint (1), env_prefix: String ("")) void
// Generates Markdown documentation for `command` and all visible subcommands under it.
+ fn markdown_doc(command: Command, version: String (""), env_prefix: String ("")) String
// Streams Markdown documentation for `command` and all visible subcommands directly into `out`.
+ fn markdown_doc_into(command: Command, out: Writer, version: String (""), env_prefix: String ("")) void
// Parses a boolean string (`1`, `true`, `yes`, `on` or `0`, `false`, `no`, `off`, ASCII case-insensitive).
+ fn parse_bool(input: local &[u8]) bool !Error
// Parses a human-readable duration into milliseconds (e.g. `500ms`, `30s`, `1h30m`, `2d`).
+ fn parse_duration_ms(input: local &[u8]) uint !Error
// Parses a human-readable duration into nanoseconds (e.g. `500ms`, `30s`, `1h30m`, `1.5s`, `100us`, `2d`, `1w`).
+ fn parse_duration_ns(input: local &[u8]) uint !Error
// Parses a human-readable byte size into bytes (e.g. `512`, `10KB`, `10KiB`, `5M`, `1.5GB`, `2GiB`).
+ fn parse_size(input: local &[u8]) uint !Error
// Splits a shell-style argument string into words.
+ fn split_args(input: local &[u8]) Array[String] !Error
```

### expand_argfiles

Expands `@file` response-file tokens in `args` (keeping `args[0]` untouched and stopping after `--`).

Relative `@file` references inside an argument file are resolved relative to that file's directory.
`max_depth` guards against recursive or cyclic includes (default `8`).

### help_text

Returns the help text of a command: what it does, how it is used, and every command, option
and argument it has.

### help_text_into

Writes the help text of a command directly into `out` without allocating an intermediate full string.

- `use_colors`: overrides global `cli.colors` when non-null.
- `max_width`: wraps long descriptions to fit within `max_width` columns when greater than 0.
- `env_prefix`: optional environment variable prefix shown alongside options/flags/arguments.

### man_page

Generates a Unix man page (troff/roff format) for `command` (default section `1`).

### man_page_into

Streams a Unix man page (troff/roff format) for `command` directly into `out`.

### markdown_doc

Generates Markdown documentation for `command` and all visible subcommands under it.

### markdown_doc_into

Streams Markdown documentation for `command` and all visible subcommands directly into `out`.

### parse_bool

Parses a boolean string (`1`, `true`, `yes`, `on` or `0`, `false`, `no`, `off`, ASCII case-insensitive).

### parse_duration_ms

Parses a human-readable duration into milliseconds (e.g. `500ms`, `30s`, `1h30m`, `2d`).

Throws `.invalid_value` if a non-zero duration is smaller than 1ms (avoiding silent truncation to `0`).

### parse_duration_ns

Parses a human-readable duration into nanoseconds (e.g. `500ms`, `30s`, `1h30m`, `1.5s`, `100us`, `2d`, `1w`).

Supports compound durations (`1h30m15s500ms`) and fractional values (`1.5s`).
Bare `0` is accepted; any non-zero value requires a unit (`ns`, `us`/`µs`, `ms`, `s`, `m`, `h`, `d`, `w`).

### parse_size

Parses a human-readable byte size into bytes (e.g. `512`, `10KB`, `10KiB`, `5M`, `1.5GB`, `2GiB`).

SI units (`KB`, `MB`, `GB`, `TB`, `PB`) use powers of 1000.
Binary units (`K`/`KiB`, `M`/`MiB`, `G`/`GiB`, `T`/`TiB`, `P`/`PiB`) use powers of 1024.
Bare numbers and `B` are treated as bytes.

### split_args

Splits a shell-style argument string into words.

Supports single quotes (`'...'`), double quotes (`"..."` with `\"`, `\\`, `\n`, `\t`, `\r`),
backslash escapes outside quotes, whitespace delimiters, and `#` line comments at token start.

## Classes for 'main'

```js
// A program: its root command, and the running of it.
+ class App {
    // Per-app colour override (`null` follows `cli.colors` for stdout and terminal detection for stderr).
    + colors: ?bool
    // Optional environment variable prefix (e.g. `"MYAPP"` -> `MYAPP_PORT` for `--port` when no explicit `env` is set).
    + env_prefix: String
    // Where errors go. Standard error by default.
    + errors: Writer
    // When true, `@file` tokens before `--` are expanded from response files during `parse()` and `run()`.
    + expand_argfiles: bool
    // Optional maximum column width for wrapping long help descriptions (`0` disables wrapping).
    + help_width: uint
    // Where the help text goes. Standard output by default.
    + out: Writer
    // The command the program itself is.
    + root: Command
    // The version, shown by `--version`.
    + version: String

    // Adds a `completion` command, which prints the script for the shell it is given.
    + fn add_completion_command(name: String ("completion")) App
    // Adds a built-in `help [command...]` subcommand that prints help for the root or any nested subcommand.
    + fn add_help_command(name: String ("help")) App
    // Returns what a shell should offer for `words`, the command line up to the cursor.
    + fn complete(words: Array[String]) Array[String]
    // Returns completion candidates with descriptions and the shell file-fallback directive.
    + fn complete_result(words: Array[String]) CompletionResult
    // Returns the script that teaches `shell` to complete this program.
    + fn completion_script(shell: Shell) String
    // Returns the completion script for a shell by name (`"bash"`, `"zsh"`, `"fish"`, or `"powershell"` / `"pwsh"`).
    + fn completion_script_for(shell: String) String !Error
    // Writes the completion script for a shell by name (`"bash"`, `"zsh"`, `"fish"`, or `"powershell"` / `"pwsh"`) into `out`.
    + fn completion_script_for_into(shell: String, out: Writer) void !Error
    // Writes the completion script for `shell` directly into `out`.
    + fn completion_script_into(shell: Shell, out: Writer) void
    // Returns the help text of the root command.
    + fn help() String
    // Writes the help text of the root command directly into `out`.
    + fn help_into(out: Writer) void
    // Generates a Unix man page (troff/roff format) for the root command.
    + fn man_page(section: uint (1)) String
    // Streams a Unix man page (troff/roff format) for the root command directly into `out`.
    + fn man_page_into(out: Writer, section: uint (1)) void
    // Generates Markdown documentation for the entire command tree.
    + fn markdown() String
    // Streams Markdown documentation for the entire command tree directly into `out`.
    + fn markdown_into(out: Writer) void
    // Creates a program with a root command of the same name.
    + static fn new(name: String, summary: String (""), version: String ("")) App
    // Reads the command line without running anything, for a program that answers by itself.
    + fn parse(args: Array[String]) Context !Error
    // Reads the command line and runs the command it names.
    + fn run(args: Array[String]) i32
}
```

### App

A program: its root command, and the running of it.

```valk
use cli

fn main(args: Array[String]) {
    let app = cli.App.new("greet", "Greet someone", "1.0.0")
    app.root.option("times", "n", "How often to greet", "1")
    app.root.argument("name", "Who to greet", true)
    app.root.on_run(fn(ctx: cli.Context) i32 !cli.Error {
        let times = ctx.int("times", 1) !>
        let i: uint = 0
        while i++ < times.to(uint) : println("Hello " + ctx.arg("name"))
        return 0
    })
    exit(app.run(args))
}
```

#### colors

Per-app colour override (`null` follows `cli.colors` for stdout and terminal detection for stderr).

#### env_prefix

Optional environment variable prefix (e.g. `"MYAPP"` -> `MYAPP_PORT` for `--port` when no explicit `env` is set).

#### errors

Where errors go. Standard error by default.

#### expand_argfiles

When true, `@file` tokens before `--` are expanded from response files during `parse()` and `run()`.

#### help_width

Optional maximum column width for wrapping long help descriptions (`0` disables wrapping).

#### out

Where the help text goes. Standard output by default.

#### root

The command the program itself is.

#### version

The version, shown by `--version`.

#### add_completion_command

Adds a `completion` command, which prints the script for the shell it is given.

```valk
app.add_completion_command()
// mytool completion bash >> ~/.bashrc
```

#### add_help_command

Adds a built-in `help [command...]` subcommand that prints help for the root or any nested subcommand.

#### complete

Returns what a shell should offer for `words`, the command line up to the cursor.

The first word is the program, and the last is the word being completed, empty when the
cursor is after a space. This is what the `__complete` command answers with, and it is
what a test can check without a shell.

```valk
assert(app.complete(.{ "vcs", "remote", "--" }).contains("--help"))
```

#### complete_result

Returns completion candidates with descriptions and the shell file-fallback directive.

#### completion_script

Returns the script that teaches `shell` to complete this program.

The script is a few lines that ask the program itself what to offer, so it never has to
be written again when a command or an option is added.

```sh
mytool completion bash > /etc/bash_completion.d/mytool     # or source it from .bashrc
mytool completion zsh  > ~/.zfunc/_mytool
mytool completion fish > ~/.config/fish/completions/mytool.fish
mytool completion powershell | Out-String | Invoke-Expression
```

#### completion_script_for

Returns the completion script for a shell by name (`"bash"`, `"zsh"`, `"fish"`, or `"powershell"` / `"pwsh"`).

#### completion_script_for_into

Writes the completion script for a shell by name (`"bash"`, `"zsh"`, `"fish"`, or `"powershell"` / `"pwsh"`) into `out`.

#### completion_script_into

Writes the completion script for `shell` directly into `out`.

#### help

Returns the help text of the root command.

#### help_into

Writes the help text of the root command directly into `out`.

#### man_page

Generates a Unix man page (troff/roff format) for the root command.

#### man_page_into

Streams a Unix man page (troff/roff format) for the root command directly into `out`.

#### markdown

Generates Markdown documentation for the entire command tree.

#### markdown_into

Streams Markdown documentation for the entire command tree directly into `out`.

#### new

Creates a program with a root command of the same name.

#### parse

Reads the command line without running anything, for a program that answers by itself.

#### run

Reads the command line and runs the command it names.

Returns what the program should exit with: what the command returned, 0 after help or the
version, and 2 when the command line could not be read, which is what a shell expects for
a usage error.

`args` is what `main` is given, the program path first.

```js
// A value that is not written behind a name: `mytool build <target>`.
+ class Argument {
    // The values the argument allows, or empty when anything goes.
    + choices: Array[String]
    // Lists the values a shell should offer for this argument, given the words typed so far.
    + complete: ?fn(Array[String])(Array[String])
    // Controls file/directory fallback during shell completion.
    + complete_mode: CompleteMode
    // The value used when the argument is not given.
    + default: String
    // An environment variable read when the argument is not given.
    + env: String
    // One line for the help text.
    + help: String
    // The name, used in the usage line and to read the value.
    + name: String
    // Whether leaving it out is an error.
    + required: bool
    // Optional custom validation callback invoked during `parse()` for each value.
    + validate: ?fn(String)(!Error)
    // Whether it takes everything that is left, as `<files...>` does.
    + variadic: bool
}
```

### Argument

A value that is not written behind a name: `mytool build <target>`.

#### choices

The values the argument allows, or empty when anything goes.

#### complete

Lists the values a shell should offer for this argument, given the words typed so far.

#### complete_mode

Controls file/directory fallback during shell completion.

#### default

The value used when the argument is not given.

#### env

An environment variable read when the argument is not given.

#### help

One line for the help text.

#### name

The name, used in the usage line and to read the value.

#### required

Whether leaving it out is an error.

#### validate

Optional custom validation callback invoked during `parse()` for each value.

#### variadic

Whether it takes everything that is left, as `<files...>` does.

```js
// One command: its options, its arguments, what it does, and the commands under it.
+ class Command {
    // Optional hook run after the command handler (and inherited by subcommands, run bottom-up).
    + after_run: ?fn(Context)(!Error)
    // Alternate names accepted for this command.
    ~ aliases: Array[String]
    // The arguments of this command, in the order they are read.
    ~ arguments: Array[Argument]
    // Optional hook run before the command handler (and inherited by subcommands, run top-down).
    + before_run: ?fn(Context)(!Error)
    // The commands under this one.
    ~ commands: Array[Command]
    // Name of the default subcommand to run when no subcommand is given.
    + default_command: String
    // Deprecation notice; when non-empty, shown in help text and emitted as a warning when invoked.
    + deprecated: String
    // The longer text, shown under the usage line of this command's help.
    + description: String
    // Example invocations, shown under `Examples:` in this command's help.
    + examples: String
    // The switches of this command.
    ~ flags: Array[Flag]
    // Additional text shown at the bottom of this command's help.
    + footer: String
    // Optional help section heading under which this subcommand is grouped.
    + group: String
    // Option constraint groups declared on this command.
    ~ groups: Array[OptionGroup]
    // Whether this command is hidden from help text, completions, and typo suggestions.
    + hidden: bool
    // The name as it is typed.
    + name: String
    // The options of this command.
    ~ options: Array[Option]
    // The command this one sits under, or null for the root.
    ~ parent: ?Command
    // What the command does, returning the exit code of the program. A command without one prints its help.
    + run: ?fn(Context)(i32 !Error)
    // One line, shown in the list of commands.
    + summary: String

    // Adds an argument from an `Argument` struct, allowing named fields for defaults, choices, env, and validators.
    + fn add_argument(argument: Argument) Command
    // Adds a switch from a `Flag` struct, allowing named fields for readability.
    + fn add_flag(flag: Flag) Command
    // Adds an `OptionGroup` constraint (mutually exclusive, required one-of, or required together).
    + fn add_group(group: OptionGroup) Command
    // Adds an option from an `Option` struct, allowing named fields for readability.
    + fn add_option(option: Option) Command
    // Adds an alias for this command, e.g. `remove.alias("rm")`.
    + fn alias(name: String) Command
    // Adds an argument. A variadic one takes everything that is left and must come last.
    + fn argument(name: String, help: String (""), required: bool (false), variadic: bool (false)) Command
    // Adds a command under this one.
    + fn command(sub: Command) Command
    // Says what a shell should offer for an argument, the way `complete_option` does.
    + fn complete_argument(name: String, values: fn(Array[String])(Array[String])) Command
    // Says what a shell should offer as the value of an option.
    + fn complete_option(long: String, values: fn(Array[String])(Array[String])) Command
    // Returns the subcommand with this name or alias, or null.
    + fn find(name: String) ?Command
    // Returns the argument with this name, or null.
    + fn find_argument(name: String) ?Argument
    // Returns the switch with this long name, or null; a global switch of a command above this one counts too. Zero-allocation traversal.
    + fn find_flag(long: String) ?Flag
    // Returns the option with this long name, or null; a global option of a command above this one counts too. Zero-allocation traversal.
    + fn find_option(long: String) ?Option
    // Adds a switch, which is either given or not.
    + fn flag(long: String, short: String (""), help: String (""), env: String (""), global: bool (false)) Command
    // Declares a mutually exclusive group of flags or options (at most one may be given).
    + fn mutually_exclusive(members: Array[String], required: bool (false), name: String ("")) Command
    // Creates a command.
    + static fn new(name: String, summary: String ("")) Command
    // Sets a hook that runs after this command's handler (and after any subcommand under it).
    + fn on_after_run(handler: fn(Context)(!Error)) Command
    // Sets a hook that runs before this command's handler (and before any subcommand under it).
    + fn on_before_run(handler: fn(Context)(!Error)) Command
    // Sets what the command does. It returns the exit code of the program.
    + fn on_run(handler: fn(Context)(i32 !Error)) Command
    // Adds an option that takes a value. A `global` one is accepted by the commands under this one too, as `flag` describes.
    + fn option(long: String, short: String (""), help: String (""), default: String (""), placeholder: String ("value"), env: String (""), required: bool (false), repeated: bool (false), choices: Array[String] (.{}), global: bool (false)) Command
    // Returns the names of this command and the ones above it: `mytool remote add`.
    + fn path() String
    // Writes the full command path (e.g. `mytool remote add`) directly to `out`.
    + fn path_into(out: Writer) void
    // Declares a group where at least one of the listed flags or options must be provided.
    + fn require_one_of(members: Array[String], name: String ("")) Command
    // Declares a group where providing any member requires providing all members.
    + fn require_together(members: Array[String], name: String ("")) Command
    // Returns the `Usage:` line of this command.
    + fn usage() String
    // Writes the `Usage:` line of this command directly to `out`.
    + fn usage_into(out: Writer) void
    // Validates this command and all subcommands under it for definition errors: duplicate flag/option/subcommand/argument names, global option conflicts, invalid short letters, variadic or required argument ordering, defaults outside `choices`, and excessive nesting depth.
    + fn validate() void !Error
    // Adds multiple aliases for this command.
    + fn with_aliases(names: Array[String]) Command
}
```

### Command

One command: its options, its arguments, what it does, and the commands under it.

A program is a tree of these. The root command is the program itself, and a subcommand is a
command of its own with a name, its own options and possibly commands under it again.

```valk
let build = cli.Command.new("build", "Compile the project")
build.flag("release", "r", "Build with optimizations")
build.option("output", "o", "Where to write the binary", "./app")
build.argument("target", "What to build", false)
build.on_run(fn(ctx: cli.Context) i32 !cli.Error {
    println("building " + ctx.arg("target", "everything"))
    return 0
})
```

#### after_run

Optional hook run after the command handler (and inherited by subcommands, run bottom-up).

#### aliases

Alternate names accepted for this command.

#### arguments

The arguments of this command, in the order they are read.

#### before_run

Optional hook run before the command handler (and inherited by subcommands, run top-down).

#### commands

The commands under this one.

#### default_command

Name of the default subcommand to run when no subcommand is given.

#### deprecated

Deprecation notice; when non-empty, shown in help text and emitted as a warning when invoked.

#### description

The longer text, shown under the usage line of this command's help.

#### examples

Example invocations, shown under `Examples:` in this command's help.

#### flags

The switches of this command.

#### footer

Additional text shown at the bottom of this command's help.

#### group

Optional help section heading under which this subcommand is grouped.

#### groups

Option constraint groups declared on this command.

#### hidden

Whether this command is hidden from help text, completions, and typo suggestions.

#### name

The name as it is typed.

#### options

The options of this command.

#### parent

The command this one sits under, or null for the root.

#### run

What the command does, returning the exit code of the program. A command without one
prints its help.

#### summary

One line, shown in the list of commands.

#### add_argument

Adds an argument from an `Argument` struct, allowing named fields for defaults, choices, env, and validators.

#### add_flag

Adds a switch from a `Flag` struct, allowing named fields for readability.

```valk
cmd.add_flag(cli.Flag { long: "verbose", short: "v", help: "Say more", global: true })
```

#### add_group

Adds an `OptionGroup` constraint (mutually exclusive, required one-of, or required together).

#### add_option

Adds an option from an `Option` struct, allowing named fields for readability.

```valk
cmd.add_option(cli.Option {
    long: "mode"
    short: "m"
    help: "How to run"
    default: "fast"
    choices: .{ "fast", "slow" }
})
```

#### alias

Adds an alias for this command, e.g. `remove.alias("rm")`.

#### argument

Adds an argument. A variadic one takes everything that is left and must come last.

#### command

Adds a command under this one.

#### complete_argument

Says what a shell should offer for an argument, the way `complete_option` does.

#### complete_option

Says what a shell should offer as the value of an option.

The function is given the words typed so far and returns the candidates. An option with
`choices` needs none of this: those are offered as they are.

```valk
deploy.option("environment", "e", "Where to deploy to")
deploy.complete_option("environment", fn(words: Array[String]) Array[String] {
    return read_environments_from_the_config()
})
```

#### find

Returns the subcommand with this name or alias, or null.

#### find_argument

Returns the argument with this name, or null.

#### find_flag

Returns the switch with this long name, or null; a global switch of a command above this
one counts too. Zero-allocation traversal.

#### find_option

Returns the option with this long name, or null; a global option of a command above
this one counts too. Zero-allocation traversal.

#### flag

Adds a switch, which is either given or not.

A `global` one is accepted by the commands under this one too, before or after their
name: `tool -v remote add` and `tool remote add -v`. They cannot have an option of the
same name.

#### mutually_exclusive

Declares a mutually exclusive group of flags or options (at most one may be given).

#### new

Creates a command.

#### on_after_run

Sets a hook that runs after this command's handler (and after any subcommand under it).

#### on_before_run

Sets a hook that runs before this command's handler (and before any subcommand under it).

#### on_run

Sets what the command does. It returns the exit code of the program.

#### option

Adds an option that takes a value. A `global` one is accepted by the commands under this
one too, as `flag` describes.

#### path

Returns the names of this command and the ones above it: `mytool remote add`.

#### path_into

Writes the full command path (e.g. `mytool remote add`) directly to `out`.

#### require_one_of

Declares a group where at least one of the listed flags or options must be provided.

#### require_together

Declares a group where providing any member requires providing all members.

#### usage

Returns the `Usage:` line of this command.

#### usage_into

Writes the `Usage:` line of this command directly to `out`.

#### validate

Validates this command and all subcommands under it for definition errors:
duplicate flag/option/subcommand/argument names, global option conflicts, invalid short
letters, variadic or required argument ordering, defaults outside `choices`, and
excessive nesting depth.

#### with_aliases

Adds multiple aliases for this command.

```js
// One completion candidate with an optional description shown by shells that support it (zsh, fish, PowerShell).
+ class CompletionItem {
    // Optional short description shown alongside the candidate.
    + description: String
    // The text inserted by the shell.
    + value: String
}
```

### CompletionItem

One completion candidate with an optional description shown by shells that support it (zsh, fish, PowerShell).

#### description

Optional short description shown alongside the candidate.

#### value

The text inserted by the shell.

```js
// The result of tab completion: candidates and how the shell should handle file fallback.
+ class CompletionResult {
    // The matching candidates.
    + items: Array[CompletionItem]
    // Directive controlling file/directory completion fallback.
    + mode: CompleteMode
}
```

### CompletionResult

The result of tab completion: candidates and how the shell should handle file fallback.

#### items

The matching candidates.

#### mode

Directive controlling file/directory completion fallback.

```js
// What the command line said, ready to be read by the command that runs.
+ class Context {
    // The command that is running.
    + command: Command
    // Whether `--help` or `-h` was written.
    ~+ help_asked: bool
    // The program name as it was typed, which is the first item of the command line.
    + program: String
    // Whatever followed a `--`, handed on untouched, apart from the words a required argument that nothing else filled takes.
    ~ rest: Array[String]
    // Whether `--version` or `-V` was written.
    ~+ version_asked: bool
    // Non-fatal warnings collected while parsing (such as deprecated commands, flags, or options).
    ~ warnings: Array[String]

    // Returns an argument by name: what was given, else its environment variable, else its default, else `fallback`.
    + fn arg(name: String, fallback: String ("")) String
    // Returns an argument parsed as a boolean (`true`/`false`, `yes`/`no`, `on`/`off`, `1`/`0`).
    + fn arg_bool(name: String, fallback: bool (false)) bool !Error
    // Returns an argument parsed as a duration in milliseconds (e.g. `500ms`, `30s`, `1h30m`).
    + fn arg_duration_ms(name: String, fallback: uint (0)) uint !Error
    // Returns an argument parsed as a duration in nanoseconds (e.g. `100ns`, `500ms`, `30s`).
    + fn arg_duration_ns(name: String, fallback: uint (0)) uint !Error
    // Returns an argument as a number.
    + fn arg_float(name: String, fallback: float (0)) float !Error
    // Returns an argument as a whole number.
    + fn arg_int(name: String, fallback: int (0)) int !Error
    // Returns an argument parsed as a byte size (e.g. `512`, `10KB`, `5MiB`).
    + fn arg_size(name: String, fallback: uint (0)) uint !Error
    // Returns an argument as an unsigned whole number.
    + fn arg_uint(name: String, fallback: uint (0)) uint !Error
    // Returns every value of a variadic argument, in order.
    + fn args(name: String) Array[String]
    // Returns the value of an option parsed as a boolean (`true`/`false`, `yes`/`no`, `on`/`off`, `1`/`0`).
    + fn bool(long: String, fallback: bool (false)) bool !Error
    // Returns how many times a switch was given (e.g. `-vvv` returns `3`). Returns `0` when not given or negated with `--no-<long>`.
    + fn count(long: String) uint
    // Returns the value of an option parsed as a duration in milliseconds (e.g. `500ms`, `30s`, `1h30m`).
    + fn duration_ms(long: String, fallback: uint (0)) uint !Error
    // Returns the value of an option parsed as a duration in nanoseconds (e.g. `100ns`, `50us`, `500ms`, `30s`).
    + fn duration_ns(long: String, fallback: uint (0)) uint !Error
    // Returns whether a switch was given, or its environment variable is on.
    + fn flag(long: String) bool
    // Returns the value of an option as a number.
    + fn float(long: String, fallback: float (0)) float !Error
    // Returns every value of a repeatable option parsed as floating-point numbers.
    + fn floats(long: String) Array[float] !Error
    // Returns whether an option was given a value, on the command line or through its environment variable.
    + fn has(long: String) bool
    // Returns whether an argument was given (on the command line or through its environment variable).
    + fn has_arg(name: String) bool
    // Returns the value of an option as a whole number.
    + fn int(long: String, fallback: int (0)) int !Error
    // Returns every value of a repeatable option parsed as whole numbers.
    + fn ints(long: String) Array[int] !Error
    // Parses every value of a `key=value` option into a `Map[String]` (splitting on the first `=`).
    + fn map(long: String) Map[String] !Error
    // Returns the value of an option parsed as a byte size (e.g. `512`, `10KB`, `10KiB`, `1.5GB`).
    + fn size(long: String, fallback: uint (0)) uint !Error
    // Returns the value of an option as an unsigned whole number.
    + fn uint(long: String, fallback: uint (0)) uint !Error
    // Returns every value of a repeatable option parsed as unsigned whole numbers.
    + fn uints(long: String) Array[uint] !Error
    // Returns the value of an option: what was given, else its environment variable, else its default, else `fallback`.
    + fn value(long: String, fallback: String ("")) String
    // Returns every value an option was given, for one that may be repeated.
    + fn values(long: String) Array[String]
}
```

### Context

What the command line said, ready to be read by the command that runs.

```valk
build.on_run(fn(ctx: cli.Context) i32 !cli.Error {
    if ctx.flag("verbose") : println("building " + ctx.arg("target", "everything"))
    let jobs = ctx.int("jobs", 1) !>
    each ctx.rest as passed_through : println("extra: " + passed_through)
    return 0
})
```

#### command

The command that is running.

#### help_asked

Whether `--help` or `-h` was written.

#### program

The program name as it was typed, which is the first item of the command line.

#### rest

Whatever followed a `--`, handed on untouched, apart from the words a required argument
that nothing else filled takes.

#### version_asked

Whether `--version` or `-V` was written.

#### warnings

Non-fatal warnings collected while parsing (such as deprecated commands, flags, or options).

#### arg

Returns an argument by name: what was given, else its environment variable, else its default,
else `fallback`.

#### arg_bool

Returns an argument parsed as a boolean (`true`/`false`, `yes`/`no`, `on`/`off`, `1`/`0`).

#### arg_duration_ms

Returns an argument parsed as a duration in milliseconds (e.g. `500ms`, `30s`, `1h30m`).

#### arg_duration_ns

Returns an argument parsed as a duration in nanoseconds (e.g. `100ns`, `500ms`, `30s`).

#### arg_float

Returns an argument as a number.

#### arg_int

Returns an argument as a whole number.

#### arg_size

Returns an argument parsed as a byte size (e.g. `512`, `10KB`, `5MiB`).

#### arg_uint

Returns an argument as an unsigned whole number.

#### args

Returns every value of a variadic argument, in order.

#### bool

Returns the value of an option parsed as a boolean (`true`/`false`, `yes`/`no`, `on`/`off`, `1`/`0`).

#### count

Returns how many times a switch was given (e.g. `-vvv` returns `3`).
Returns `0` when not given or negated with `--no-<long>`.

#### duration_ms

Returns the value of an option parsed as a duration in milliseconds (e.g. `500ms`, `30s`, `1h30m`).

#### duration_ns

Returns the value of an option parsed as a duration in nanoseconds (e.g. `100ns`, `50us`, `500ms`, `30s`).

#### flag

Returns whether a switch was given, or its environment variable is on.

#### float

Returns the value of an option as a number.

Throws `invalid_value` when an explicit value (including `""`) or default is not a number.

#### floats

Returns every value of a repeatable option parsed as floating-point numbers.

#### has

Returns whether an option was given a value, on the command line or through its
environment variable.

#### has_arg

Returns whether an argument was given (on the command line or through its environment variable).

#### int

Returns the value of an option as a whole number.

Throws `invalid_value` when an explicit value (including `""`) or default is not a number, naming the option.

#### ints

Returns every value of a repeatable option parsed as whole numbers.

#### map

Parses every value of a `key=value` option into a `Map[String]` (splitting on the first `=`).

#### size

Returns the value of an option parsed as a byte size (e.g. `512`, `10KB`, `10KiB`, `1.5GB`).

#### uint

Returns the value of an option as an unsigned whole number.

Throws `invalid_value` when an explicit value (including `""`) or default is not a non-negative whole number.

#### uints

Returns every value of a repeatable option parsed as unsigned whole numbers.

#### value

Returns the value of an option: what was given, else its environment variable, else its
default, else `fallback`.

#### values

Returns every value an option was given, for one that may be repeated.

```js
// Thrown while the command line is read.
+ union Error {
    unknown_flag(String, String)
    unknown_command(String, String)
    missing_value(String, String)
    missing_argument(String, String)
    invalid_value(String, String)
    usage(String, String)

    + get command: String
    + get message: String
    + fn to_string() String
}
```

### Error

Thrown while the command line is read.

Each variant carries `(message, command)`. `message` is written for the person who typed the
command, and `command` names the command that was being read, so the usage line can be printed
with it (or `""` when none applies).

- `unknown_flag(message, command)`: an option the command does not have.
- `unknown_command(message, command)`: a subcommand that does not exist.
- `missing_value(message, command)`: an option that takes a value was given none.
- `missing_argument(message, command)`: a required argument or option was left out.
- `invalid_value(message, command)`: a value that is not a number where one is expected, or not one of the
  choices an option allows.
- `usage(message, command)`: the command line could not be read for another reason.

```js
// A switch: `--verbose`, or `-v`. It takes no value, and is either given or not.
+ class Flag {
    // Long names of flags or options that cannot be used together with this flag.
    + conflicts: Array[String]
    // Deprecation notice; when non-empty, shown in help text and emitted as a warning when used.
    + deprecated: String
    // An environment variable that turns the flag on when it is `1`, `true`, `yes` or `on` (case-insensitive).
    + env: String
    // Whether the commands under this one accept it too: `tool remote -v`.
    + global: bool
    // Optional help section heading under which this flag is grouped.
    + group: String
    // One line for the help text.
    + help: String
    // Whether this flag is hidden from help text, completions, and typo suggestions.
    + hidden: bool
    // Long names of other flags automatically turned on when this flag is active (unless negated).
    + implies: Array[String]
    // The long name, written as `--name`.
    + long: String
    // Whether `--no-<long>` is also accepted to explicitly turn the flag off (overriding env vars or earlier flags).
    + negatable: bool
    // Long names of flags or options that must also be provided when this flag is given.
    + requires: Array[String]
    // The single letter form, written as `-n`, or "" when it has none.
    + short: String
}
```

### Flag

A switch: `--verbose`, or `-v`. It takes no value, and is either given or not.

#### conflicts

Long names of flags or options that cannot be used together with this flag.

#### deprecated

Deprecation notice; when non-empty, shown in help text and emitted as a warning when used.

#### env

An environment variable that turns the flag on when it is `1`, `true`, `yes` or `on` (case-insensitive).

#### global

Whether the commands under this one accept it too: `tool remote -v`.

#### group

Optional help section heading under which this flag is grouped.

#### help

One line for the help text.

#### hidden

Whether this flag is hidden from help text, completions, and typo suggestions.

#### implies

Long names of other flags automatically turned on when this flag is active (unless negated).

#### long

The long name, written as `--name`.

#### negatable

Whether `--no-<long>` is also accepted to explicitly turn the flag off (overriding env vars or earlier flags).

#### requires

Long names of flags or options that must also be provided when this flag is given.

#### short

The single letter form, written as `-n`, or "" when it has none.

```js
// An option that takes a value: `--output file`, `--output=file`, or `-o file`.
+ class Option {
    // The values the option allows, or empty when anything goes.
    + choices: Array[String]
    // Lists the values a shell should offer for this option, given the words typed so far. `choices` are offered without one.
    + complete: ?fn(Array[String])(Array[String])
    // Controls file/directory fallback during shell completion.
    + complete_mode: CompleteMode
    // Long names of flags or options that cannot be used together with this option.
    + conflicts: Array[String]
    // The value used when the option is not given.
    + default: String
    // Optional separator (e.g. `","`) that splits a single value into multiple values.
    + delimiter: String
    // Deprecation notice; when non-empty, shown in help text and emitted as a warning when used.
    + deprecated: String
    // An environment variable read when the option is not given.
    + env: String
    // Whether the commands under this one accept it too: `tool remote --config file`.
    + global: bool
    // Optional help section heading under which this option is grouped.
    + group: String
    // One line for the help text.
    + help: String
    // Whether this option is hidden from help text, completions, and typo suggestions.
    + hidden: bool
    // The long name, written as `--name`.
    + long: String
    // The word for the value in the help text, such as `file` in `--output <file>`.
    + placeholder: String
    // Whether it may be given several times, collecting every value.
    + repeated: bool
    // Whether leaving it out is an error.
    + required: bool
    // Long names of flags or options that must also be provided when this option is given.
    + requires: Array[String]
    // The single letter form, written as `-n`, or "" when it has none.
    + short: String
    // Optional custom validation callback invoked during `parse()` for each value.
    + validate: ?fn(String)(!Error)
}
```

### Option

An option that takes a value: `--output file`, `--output=file`, or `-o file`.

#### choices

The values the option allows, or empty when anything goes.

#### complete

Lists the values a shell should offer for this option, given the words typed so far.
`choices` are offered without one.

#### complete_mode

Controls file/directory fallback during shell completion.

#### conflicts

Long names of flags or options that cannot be used together with this option.

#### default

The value used when the option is not given.

#### delimiter

Optional separator (e.g. `","`) that splits a single value into multiple values.

#### deprecated

Deprecation notice; when non-empty, shown in help text and emitted as a warning when used.

#### env

An environment variable read when the option is not given.

#### global

Whether the commands under this one accept it too: `tool remote --config file`.

#### group

Optional help section heading under which this option is grouped.

#### help

One line for the help text.

#### hidden

Whether this option is hidden from help text, completions, and typo suggestions.

#### long

The long name, written as `--name`.

#### placeholder

The word for the value in the help text, such as `file` in `--output <file>`.

#### repeated

Whether it may be given several times, collecting every value.

#### required

Whether leaving it out is an error.

#### requires

Long names of flags or options that must also be provided when this option is given.

#### short

The single letter form, written as `-n`, or "" when it has none.

#### validate

Optional custom validation callback invoked during `parse()` for each value.

```js
// A group of flags or options with shared constraints (mutually exclusive, required one-of, or required together).
+ class OptionGroup {
    // When true, if any member is provided then every member must be provided.
    + all_or_none: bool
    // When true, at most one member of the group may be provided.
    + exclusive: bool
    // Long names of flags or options belonging to this group.
    + members: Array[String]
    // Optional descriptive name shown in error messages (e.g. `"output format"`).
    + name: String
    // When true, at least one member of the group must be provided.
    + required: bool
}
```

### OptionGroup

A group of flags or options with shared constraints (mutually exclusive, required one-of, or required together).

#### all_or_none

When true, if any member is provided then every member must be provided.

#### exclusive

When true, at most one member of the group may be provided.

#### members

Long names of flags or options belonging to this group.

#### name

Optional descriptive name shown in error messages (e.g. `"output format"`).

#### required

When true, at least one member of the group must be provided.

```js
// Safe, zero-allocation streaming command-line tokenizer.
+ class Scanner {
    // When true, tokens like `-1` are parsed as short flags rather than negative-number positionals.
    + digit_flags: bool

    // Returns whether `--` has already been encountered.
    + fn after_double_dash() bool
    // Returns the inline value from `--name=value` if present on the current `.long` token, without consuming the next arg.
    + fn inline_value() ?String
    // Creates a new `Scanner` over `args`, starting at index `start` (default `1`, skipping `argv[0]`).
    + static fn new(args: Array[String], start: uint (1), digit_flags: bool (false)) Scanner
    // Returns the next token from the command line, or `null` when all arguments have been read.
    + fn next() ?(Token)
    // Throws `.usage` if the current `.long` token was given an inline `=value` (for boolean switches).
    + fn reject_inline_value(command_path: String ("")) void !Error
    // Returns the number of unconsumed words remaining in `args`.
    + fn remaining() uint
    // Resets this scanner to reuse it over a new argument list without allocating a new `Scanner`.
    + fn reset(args: Array[String], start: uint (1), digit_flags: bool (false)) void
    // Consumes and returns all remaining unconsumed words in `args`.
    + fn rest() Array[String]
    // Reads the value belonging to the most recently emitted `.long` or `.short` token.
    + fn value(command_path: String ("")) String !Error
}
```

### Scanner

Safe, zero-allocation streaming command-line tokenizer.

Shares the exact POSIX/UTF-8 tokenization rules of `App.parse` (`--long val`, `--long=val`,
`-s val`, `-sval`, `-s=val`, `-vq`, negative numbers, `-`, and `--`) without allocating
command trees, maps, or arrays. Ideal for minimal tools, hot-loop dispatchers, and custom parsers.

```valk
let scan = cli.Scanner.new(args)
while true {
    let tok = scan.next() ?! break
    match tok {
        .long("verbose") | .short("v") => {
            scan.reject_inline_value() !>
            verbose = true
        }
        .long("output") | .short("o") => {
            output = scan.value() !>
        }
        .positional(arg) => files.append(arg)
        .double_dash => {}
        _ => throw .unknown_flag("Unknown option", "")
    }
}
```

#### digit_flags

When true, tokens like `-1` are parsed as short flags rather than negative-number positionals.

#### after_double_dash

Returns whether `--` has already been encountered.

#### inline_value

Returns the inline value from `--name=value` if present on the current `.long` token, without consuming the next arg.

#### new

Creates a new `Scanner` over `args`, starting at index `start` (default `1`, skipping `argv[0]`).

#### next

Returns the next token from the command line, or `null` when all arguments have been read.

#### reject_inline_value

Throws `.usage` if the current `.long` token was given an inline `=value` (for boolean switches).

#### remaining

Returns the number of unconsumed words remaining in `args`.

#### reset

Resets this scanner to reuse it over a new argument list without allocating a new `Scanner`.

#### rest

Consumes and returns all remaining unconsumed words in `args`.

#### value

Reads the value belonging to the most recently emitted `.long` or `.short` token.

- For `--name=val`, returns `val`.
- For `-sval` or `-s=val`, consumes the remainder of the short cluster (stripping one leading `=`).
- Otherwise consumes and returns the next word in `args`, throwing `.missing_value` if none remains.

```js
// One token yielded by `Scanner`.
+ union Token {
    long(String)
    short(String)
    positional(String)
    double_dash
}
```

### Token

One token yielded by `Scanner`.

## Globals for 'main'

```js
// Whether help and error text is written with colours. It follows the terminal by default: off when standard output is not a terminal, such as a pipe or a file, and when `NO_COLOR` is set.
+ global colors : bool
```

### colors

Whether help and error text is written with colours. It follows the terminal by default: off
when standard output is not a terminal, such as a pipe or a file, and when `NO_COLOR` is set.

For per-app control (including parallel tests), prefer setting `app.colors`.
