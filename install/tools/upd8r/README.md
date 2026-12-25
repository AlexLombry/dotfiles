# Upd8R
Script Based on Keep Your macOs Stuff Updated (KYMSU)

> Updates Homebrew packages and apps, Mac App Store, macOS, mise, SDKMAN, Rust, Go tools, Bun, uv, npm and Composer.

## Requirements

- [Homebrew](https://brew.sh)

## Usage

Only update all the things
`$ upd8r`

With cleanup after updates
`$ upd8r cleanup`

## Plugins system

Every executable file in `plugins.d/` runs in alphabetical order. Failures are listed at the end.

`upd8r` is linked into `~/.local/bin` by the `bin` stow package (`just stow`).

It refuses to run with less than 10 GB free (override with `UPD8R_MIN_FREE_GB`).

## License

Upd8r is licensed under the MIT License - see the [LICENSE](LICENSE) file
for details.
