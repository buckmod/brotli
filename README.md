# Brotli for Buckmod

Use [Brotli v1.2.1](https://github.com/google/brotli/tree/v1.2.1) in a Linux Buck2
project. Buck2 verifies the upstream source archive by SHA-256 and builds
the target with the consuming project's toolchain.

## Use the library

From a [Buck2 C++ Starter](https://github.com/buckmod/buck2-cpp-starter)
workspace with this checkout in `vendor/brotli`, run

```sh
./buckmod add buckmod/brotli --path vendor/brotli --yes
./buck2 mod check
./buck2 mod inspect brotli --targets
```

The Registry package ID for this revision is `buckmod/brotli@1.2.1.1`.
Include `<brotli/decode.h>` and add the dependency in your BUCK file.

```python
cxx_binary(
    name = "example",
    srcs = ["main.c"],
    deps = ["brotli//:brotlienc", "brotli//:brotlidec"],
)
```

Depend on `brotli//:brotlienc` for `<brotli/encode.h>` or
`brotli//:brotlidec` for `<brotli/decode.h>`. Each codec brings in
`brotli//:brotlicommon`. When packaging shared libraries, keep the
common library beside the codecs so their relative RUNPATH resolves it.
The upstream command-line tool is available as `brotli//:brotli`.

## Verify the port

Run from this repository with DotSlash, Python 3, binutils and the
selected compiler installed. Clang uses libc++ and GCC uses libstdc++.

```sh
./buck2 mod check
for compiler in clang gcc; do
    ./buck2 test //tests: -c cxx.compiler="$compiler" -j 6
    tests/consumer.sh "$compiler"
done
```

Install CMake and xz for the upstream test runner. Buck2 builds the
CLI and downloads the matching testdata.txz release asset for tests.
The runner invokes the upstream CMake scripts for compatibility vectors
and round trips at qualities 1, 6, 9 and 11. The consumer checks that
both codecs and their common library come from the Buck2 build.

[The consumer test](tests/consumer.c) runs in a separate workspace that
imports this package via a local dependency. It tests static and shared linkage and
checks the dynamic loader's library paths.
