# Link a Blood archive with ESP-IDF on Apple Silicon

Use Bash on macOS arm64. The reference environment used Python 3.12.11,
CMake 4.0.2, Ninja 1.12.1, Apple Clang 17 and Git. Reserve several GB for
the SDK and toolchains. The setup needs network access once.

## Prepare the native compiler

In a clean Bash shell, start at the root of this adapter and point
`ESP_BLOOD_ROOT` at the separate native SDK checkout. Follow the native
SDK's `docs/build.md` through the Espressif LLVM installation. Keep the
same absolute `ESP_BLOOD_CACHE` throughout. Prepare the compiler before
activating ESP-IDF.

```bash
set -eo pipefail
export ESP_BLOOD_IDF_ROOT="$PWD"
export ESP_BLOOD_ROOT=/absolute/path/to/native-sdk
export ESP_BLOOD_CACHE="${ESP_BLOOD_CACHE:-$HOME/Library/Caches/esp-blood-dev}"
"$ESP_BLOOD_ROOT/tools/bootstrap-compiler.sh"
```

The compiler uses the pinned community fork and Blood 0.0.25 seed.
Keep the Blood 0.0.27 host tool separate. The reference target used
Espressif LLVM `esp-20.1.1_20250829` and Xtensa GCC 15.2.0.

## Install ESP-IDF 6.0.2 once

Put the real Python 3.12 binary directory on `PATH`. Use an empty
`idf` directory created by these commands. If an installation already
exists there, skip to activation. Reinstall after moving the cache
because the environment contains absolute paths.

```bash
(
  set -eo pipefail
  python3 -c 'import sys; assert sys.version_info[:2] == (3, 12)'
  mkdir "$ESP_BLOOD_CACHE/idf"
  cd "$ESP_BLOOD_CACHE/idf"
  export IDF_TOOLS_PATH="$PWD/tools"
  curl -fL --retry 3 https://github.com/espressif/esp-idf/releases/download/v6.0.2/esp-idf-v6.0.2.zip -o esp-idf-v6.0.2.zip
  echo '2e4f32942e2eb0860b1adbab466e89568776519754c9a5df44dca0a9ef6bfaec  esp-idf-v6.0.2.zip' | shasum -a 256 -c -
  /usr/bin/tar -xf esp-idf-v6.0.2.zip
  test "$(git -C esp-idf-v6.0.2 rev-parse HEAD)" = 7101770dc6db2667b3c477cc31365dd1acd6db4e
  bash esp-idf-v6.0.2/install.sh esp32s3
  cat > env.sh <<'ENV'
base="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export IDF_TOOLS_PATH="$base/tools"
export IDF_COMPONENT_CACHE_PATH="$base/components-cache"
export IDF_PYTHON_ENV_PATH="$IDF_TOOLS_PATH/python_env/idf6.0_py3.12_env"
export PATH="$IDF_PYTHON_ENV_PATH/bin:$PATH"
. "$base/esp-idf-v6.0.2/export.sh" || return 1
unset base
ENV
)
```

## Activate and check the environment

Run this block in each new shell after setting the paths above.
The [Python snapshot](idf-python-macos-arm64.txt) records 57 resolved
packages. ESP-IDF's installer uses version ranges. Inspect any difference
before treating the installation as equivalent to the reference.

```bash
source "$ESP_BLOOD_CACHE/idf/env.sh"
test "$(idf.py --version)" = 'ESP-IDF v6.0.2'
test "$(xtensa-esp-elf-gcc -dumpfullversion)" = 15.2.0
python -m pip freeze | diff -u "$ESP_BLOOD_IDF_ROOT/docs/idf-python-macos-arm64.txt" -
```

## Build the ABI example

Use the native SDK's `tests/abi` fixture and its build driver. The first
command inspects the Xtensa archive and callback symbols. The second
build leaves a matching archive and header for your component.

```bash
"$ESP_BLOOD_ROOT/tests/check-sdk.sh" esp32s3
export ESP_BLOOD_LIB_DIR="$(mktemp -d)"
"$ESP_BLOOD_ROOT/tools/build-library.sh" esp32s3 roundtrip "$ESP_BLOOD_ROOT/tests/abi" "$ESP_BLOOD_LIB_DIR"
```

Add the [component calls](../README.md#link-an-esp32-s3-component) to
an ESP-IDF project targeting ESP32-S3 and use the accompanying `main.c`. A live call to `roundtrip_echo`
retains the archive member and its callback in the final ELF.
Run `idf.py build` from the project root in the same shell. Reconfigure
the application after changing any path. Inspect the final ELF and linker
map for `roundtrip_echo` and `sdk_echo`. Build success leaves runtime
behavior and task stack margins unverified.
