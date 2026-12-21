# tree-sitter-bash

[![CI][ci]](https://github.com/tree-sitter/tree-sitter-bash/actions/workflows/ci.yml)
[![discord][discord]](https://discord.gg/w7nTvsVJhm)
[![matrix][matrix]](https://matrix.to/#/#tree-sitter-chat:matrix.org)
[![crates][crates]](https://crates.io/crates/tree-sitter-bash)
[![npm][npm]](https://www.npmjs.com/package/tree-sitter-bash)
[![pypi][pypi]](https://pypi.org/project/tree-sitter-bash)

Bash grammar for [tree-sitter](https://github.com/tree-sitter/tree-sitter).

## Using This Fork

This fork adds support for **Bash 5.3 in-process (no-fork) command substitutions** (`${ ...; }` and `${| ...; }`), untracks auto-generated parser artifacts (`src/parser.c`, `src/grammar.json`, `src/node-types.json`) from git, and includes `sh-ts-indent.el` for Emacs indentation.

Because `src/parser.c` is not committed in this fork, generate it locally before compiling.

### 1. Generate and test the parser

```sh
npm ci
npx tree-sitter generate
npx tree-sitter test
```

> If `npx tree-sitter` reports a missing binary (for example, when npm skips install scripts), run `(cd node_modules/tree-sitter-cli && node install.js)` or use a globally installed `tree-sitter` CLI.

### 2. Build the shared library

Linux:

```sh
cc -fPIC -shared -Isrc src/parser.c src/scanner.c -o libtree-sitter-bash.so
```

macOS:

```sh
cc -fPIC -dynamiclib -Isrc src/parser.c src/scanner.c -o libtree-sitter-bash.dylib
```

### 3. Emacs setup (`bash-ts-mode` / `sh-mode`)

Copy the shared library built in Step 2 into Emacs's `tree-sitter` directory (typically `~/.emacs.d/tree-sitter/` or `~/.config/emacs/tree-sitter/`):

Linux:

```sh
mkdir -p ~/.emacs.d/tree-sitter
cp libtree-sitter-bash.so ~/.emacs.d/tree-sitter/
```

macOS:

```sh
mkdir -p ~/.emacs.d/tree-sitter
cp libtree-sitter-bash.dylib ~/.emacs.d/tree-sitter/
```

Emacs's built-in `sh-script.el` SMIE indenter does not recognize Bash 5.3 `${| ... }` blocks and can error or mis-indent lines inside/after them. Load `sh-ts-indent.el` in your `init.el` to use Emacs's built-in `treesit-indent` in `bash-ts-mode` and bash/sh `sh-mode` buffers (leaving other shells like `zsh` untouched):

```elisp
(load "/path/to/tree-sitter-bash/sh-ts-indent.el")
```

Or add the directory to `load-path` and `(require 'sh-ts-indent)`. You can toggle it interactively with `M-x sh-ts-indent-disable` and `M-x sh-ts-indent-enable`.

## Development

Install the dependencies:

```sh
npm install
```

Build and run the tests:

```sh
npm run build
npm run test
```

Run the build and tests in watch mode:

```sh
npm run test:watch
```

### References

- [Bash man page](http://man7.org/linux/man-pages/man1/bash.1.html#SHELL_GRAMMAR)
- [Shell command language specification](http://pubs.opengroup.org/onlinepubs/9699919799/utilities/V3_chap02.html)
- [mvdnan/sh - a shell parser in go](https://github.com/mvdan/sh)

[ci]: https://img.shields.io/github/actions/workflow/status/tree-sitter/tree-sitter-bash/ci.yml?logo=github&label=CI
[discord]: https://img.shields.io/discord/1063097320771698699?logo=discord&label=discord
[matrix]: https://img.shields.io/matrix/tree-sitter-chat%3Amatrix.org?logo=matrix&label=matrix
[npm]: https://img.shields.io/npm/v/tree-sitter-bash?logo=npm
[crates]: https://img.shields.io/crates/v/tree-sitter-bash?logo=rust
[pypi]: https://img.shields.io/pypi/v/tree-sitter-bash?logo=pypi&logoColor=ffd242
