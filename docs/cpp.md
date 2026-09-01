## C/C++ LSP Setup

### Project Root and Compilation Database

clangd needs the same compiler, include paths, preprocessor definitions,
language standard, target, and other flags used by the real build. Accurate
compile commands are therefore more important than adding include paths by hand
to Neovim.

This configuration looks upward for project markers including `.clangd`,
`.clang-tidy`, `.clang-format`, `compile_commands.json`, `compile_flags.txt`,
Autotools files, `Makefile`, Meson files, `build.ninja`, and `.git`. These markers
select the LSP workspace root; only a compilation database or compile flags tell
clangd how each translation unit is actually built.

For CMake projects, generate `build/compile_commands.json` with a Makefiles or
Ninja generator:

```shell
cmake -S . -B build -G Ninja -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
cmake --build build
```

clangd automatically searches parent directories and `build/` subdirectories.
If the build directory has another name or is outside the source tree, either
point `.clangd` at it with `CompileFlags.CompilationDatabase`, or symlink/copy
`compile_commands.json` into the project root. CMake documents that
[`CMAKE_EXPORT_COMPILE_COMMANDS`](https://cmake.org/cmake/help/latest/variable/CMAKE_EXPORT_COMPILE_COMMANDS.html)
is supported by Makefile and Ninja generators.

For Make, Autotools, or a custom build, [Bear](https://github.com/rizsotto/Bear)
can record a clean build:

```shell
make clean
bear -- make
```

For a small project whose files all use the same flags, `compile_flags.txt` is a
simpler fallback. Put one argument on each line, for example:

```text
-std=c++20
-Iinclude
-DPROJECT_FEATURE=1
-Wall
-Wextra
```

Use `-std=c17` (or the standard required by the project) for a C-only project.
Do not use one `compile_flags.txt` for a mixed C/C++ project that needs different
flags per file. clangd ignores `compile_flags.txt` when `compile_commands.json`
is present, and background project indexing is not available from
`compile_flags.txt`. See the official [clangd project setup](https://clangd.llvm.org/installation.html#project-setup)
and [compile-command design](https://clangd.llvm.org/design/compile-commands) for
details.

#### `.clangd`

`.clangd` is a YAML project configuration file. clangd searches the active
file's parent directories and merges applicable fragments; user configuration
has higher precedence than inner project configuration, which has higher
precedence than outer project configuration. Project settings normally belong
in version control.

The following example points at the usual CMake build directory and makes the
features enabled by this Neovim configuration explicit:

```yaml
CompileFlags:
  CompilationDatabase: build
  Add:
    - -std=c++17
    - -Wall
    - -Wextra
Index:
  Background: Build
  StandardLibrary: true
Diagnostics:
  ClangTidy:
    Add:
      - bugprone-*
      - performance-*
      - portability-*
    Remove:
      - modernize-use-trailing-return-type
      - cppcoreguidelines-avoid-magic-numbers
      - readability-*
    FastCheckFilter: Strict
  UnusedIncludes: Strict
  MissingIncludes: Strict
Completion:
  AllScopes: Yes
  HeaderInsertion: IWYU
  ArgumentLists: FullPlaceholders
Hover:
  ShowAKA: Yes
InlayHints:
  Enabled: true
  ParameterNames: true
  DeducedTypes: true
```

Prefer setting `-std`, `-I`, `-D`, sysroot, and target flags in the build system
so `compile_commands.json` remains the single source of truth. Use
`CompileFlags.Add` and `CompileFlags.Remove` for editor-only adjustments, and
set `CompileFlags.CompilationDatabase` only when automatic discovery is not
enough. For cross-compilers, clangd may additionally need a narrowly scoped
`--query-driver` command-line option; allowing an unrestricted compiler glob
would permit clangd to execute arbitrary matching binaries.

See the complete [clangd configuration reference](https://clangd.llvm.org/config).
Changes to `.clangd` normally take effect while editing; restart the client with
`:lsp restart clangd` if the project root or compilation database location
changed.

#### `.clang-format`

clang-format searches from the formatted file toward its parent directories for
the nearest `.clang-format` or `_clang-format`. This example matches the
two-space and 80-column defaults of the C/C++ ftplugins:

```yaml
BasedOnStyle: Google
IndentWidth: 2
TabWidth: 2
UseTab: Never
ColumnLimit: 80
DerivePointerAlignment: false
PointerAlignment: Left
SortIncludes: CaseSensitive
IncludeBlocks: Regroup
```

Start from a full predefined style when more control is needed:

```shell
clang-format -style=google -dump-config > .clang-format
```

Only keep options that the project's minimum clang-format version understands;
newer style keys can make older clients reject the entire file. The definitive
list is the [clang-format style-options reference](https://clang.llvm.org/docs/ClangFormatStyleOptions.html).
Use `// clang-format off` and `// clang-format on` sparingly around generated or
deliberately aligned code.

Formatting is automatic on save. Use `fmt` or `:lua
require('config.lsp.format').buf_format()` to format manually, and
`:LspFormatToggle` to toggle format-on-save for the current Neovim session.

#### `.clang-tidy`

Because clangd is launched with `--clang-tidy`, it reads the nearest
`.clang-tidy` file and publishes supported checks through the normal Neovim
diagnostic UI. A conservative starting point is:

```yaml
Checks: >
  -*,
  clang-analyzer-*,
  bugprone-*,
  performance-*,
  portability-*
WarningsAsErrors: ""
FormatStyle: file
```

clangd runs only checks supported by its embedded clang-tidy integration, and
the default `FastCheckFilter: Strict` omits checks not known to be fast. Inspect
the checks available in the installed toolchain with:

```shell
clang-tidy --list-checks -checks='*'
clang-tidy --dump-config
```

Settings under `Diagnostics.ClangTidy` in `.clangd` are merged with
`.clang-tidy` and take precedence. Consult the official
[clang-tidy documentation](https://clang.llvm.org/extra/clang-tidy/) before
enabling broad groups such as `modernize-*` or `readability-*` across an existing
codebase.

#### CMake Configuration

neocmake linting and deep `find_package` scanning are enabled, while neocmake
formatting is disabled in favor of Conform's `cmake-format`. A project may tune
neocmake with `.neocmake.toml`, for example:

```toml
command_case = "lower_case"
line_max_words = 80
enable_external_cmake_lint = false
```

See the [neocmake configuration documentation](https://github.com/neocmakelsp/neocmakelsp#configuration).
The `[format]` section of `.neocmake.toml` does not affect this setup because the
neocmake formatter is disabled.
