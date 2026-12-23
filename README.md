# tree-sitter-bash

[![CI][ci]](https://github.com/amas127/tree-sitter-bash/actions/workflows/ci.yml)
[![discord][discord]](https://discord.gg/w7nTvsVJhm)
[![matrix][matrix]](https://matrix.to/#/#tree-sitter-chat:matrix.org)
[![crates][crates]](https://crates.io/crates/tree-sitter-bash)
[![npm][npm]](https://www.npmjs.com/package/tree-sitter-bash)
[![pypi][pypi]](https://pypi.org/project/tree-sitter-bash)

Bash grammar for [tree-sitter](https://github.com/tree-sitter/tree-sitter).

## Using This Fork

This fork adds support for **Bash 5.3 in-process (no-fork) command substitutions** (`${ ...; }` and `${| ...; }`), keeps auto-generated parser artifacts (`src/parser.c`, `src/grammar.json`, `src/node-types.json`, `src/tree_sitter/`) untracked on `master`, and includes `sh-ts-indent.el` for Emacs indentation.

### Option A: Install directly in Emacs (`treesit-install-language-grammar`)

GitHub Actions (`.github/workflows/ci.yml`) automatically runs the full test suite on every push to `master` and, once all tests succeed, generates the C parser sources, verifies C compilation, and force-pushes a single orphan commit to the **`generated`** branch (never modifying `master`).

Point `treesit-language-source-alist` at the `generated` branch:

```elisp
(add-to-list 'treesit-language-source-alist
             '(bash "https://github.com/amas127/tree-sitter-bash" "generated"))
```

Then run:

```text
M-x treesit-install-language-grammar RET bash RET
```

> On Emacs 31+, if you have already run `tree-sitter generate` in a local clone, you can also point `treesit-language-source-alist` directly at the local directory path (e.g. `'(bash "/path/to/tree-sitter-bash")`) and run `M-x treesit-install-language-grammar RET bash RET`.

### Option B: Generate and build locally

Because `src/parser.c` and `src/tree_sitter/` are not committed on `master`, generate them locally before compiling.

#### 1. Generate and test the parser

```sh
npm ci
npx tree-sitter generate
npx tree-sitter test
```

> If `npx tree-sitter` reports a missing binary (for example, when npm skips install scripts), run `(cd node_modules/tree-sitter-cli && node install.js)` or use a globally installed `tree-sitter` CLI (`tree-sitter generate && tree-sitter test`). All generated files under `src/` are gitignored, so running `tree-sitter generate` with any CLI version keeps the working tree clean.

#### 2. Build the shared library

Linux:

```sh
cc -fPIC -shared -Isrc src/parser.c src/scanner.c -o libtree-sitter-bash.so
```

macOS:

```sh
cc -fPIC -dynamiclib -Isrc src/parser.c src/scanner.c -o libtree-sitter-bash.dylib
```

#### 3. Install the shared library into Emacs

Copy the shared library built in Step 2 into `(expand-file-name "tree-sitter" user-emacs-directory)` (for example, via `M-x eval-expression`):

```elisp
(let* ((lib (concat "libtree-sitter-bash" module-file-suffix))
       (dir (expand-file-name "tree-sitter" user-emacs-directory)))
  (make-directory dir t)
  (copy-file (expand-file-name lib "/path/to/tree-sitter-bash")
             (expand-file-name lib dir)
             t))
```

Or load it directly from your clone without copying by adding to `init.el`:

```elisp
(add-to-list 'treesit-extra-load-path "/path/to/tree-sitter-bash")
```

### Emacs indentation (`sh-ts-indent.el`)

Whether you installed the grammar via Option A or Option B, Emacs's built-in `sh-script.el` SMIE indenter does not recognize Bash 5.3 `${| ... }` blocks and can error or mis-indent lines inside/after them. Load `sh-ts-indent.el` in your `init.el` to use Emacs's built-in `treesit-indent` in `bash-ts-mode` and bash/sh `sh-mode` buffers (leaving other shells like `zsh` untouched):

```elisp
(load "/path/to/tree-sitter-bash/sh-ts-indent.el")
```

Or add the directory to `load-path` and `(require 'sh-ts-indent)`. You can toggle it interactively with `M-x sh-ts-indent-disable` and `M-x sh-ts-indent-enable`.

## Development

Install the dependencies:

```sh
npm ci
```

Generate the parser and run the corpus tests:

```sh
npx tree-sitter generate
npx tree-sitter test
```

To hide per-test micro-benchmark outlier warnings, pass `--stat total-only`:

```sh
npx tree-sitter test --stat total-only
```

Lint `grammar.js`:

```sh
npm run lint
```

### CI workflows

- **CI & generated branch (`.github/workflows/ci.yml`)**: Generates the parser on the fly and runs corpus tests, Rust/Python/Go binding tests, and external shell corpora (`script/known-failures.txt`) on `ubuntu-latest`, with non-blocking (`continue-on-error: true`) `macos-latest` and `windows-latest` parser test jobs running in parallel. On pushes to `master`, once the Linux tests succeed, the `generate` job verifies C compilation (`src/parser.c` + `src/scanner.c`) and force-pushes a single orphan commit to the `generated` branch without waiting on macOS/Windows or touching `master`.
- **Lint & Fuzz (`.github/workflows/lint.yml`, `.github/workflows/fuzz.yml`)**: Runs ESLint on `grammar.js`, and generates + fuzzes `src/scanner.c` on `master`.

### References

- [Bash man page](http://man7.org/linux/man-pages/man1/bash.1.html#SHELL_GRAMMAR)
- [Shell command language specification](http://pubs.opengroup.org/onlinepubs/9699919799/utilities/V3_chap02.html)
- [mvdnan/sh - a shell parser in go](https://github.com/mvdan/sh)

[ci]: https://img.shields.io/github/actions/workflow/status/amas127/tree-sitter-bash/ci.yml?logo=github&label=CI
[discord]: https://img.shields.io/discord/1063097320771698699?logo=discord&label=discord
[matrix]: https://img.shields.io/matrix/tree-sitter-chat%3Amatrix.org?logo=matrix&label=matrix
[npm]: https://img.shields.io/npm/v/tree-sitter-bash?logo=npm
[crates]: https://img.shields.io/crates/v/tree-sitter-bash?logo=rust
[pypi]: https://img.shields.io/pypi/v/tree-sitter-bash?logo=pypi&logoColor=ffd242
