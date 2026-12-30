# ESP-IDF adapter for Blood

<a href="README.zh_CN.md">简体中文</a> · [Release notes](RELEASE_NOTES.md) · [ESP32-S3 build guide](docs/build.md)

Use [`esp_blood_link`](blood.cmake) to link a
[Blood](https://github.com/anomalyco/blood) static library into an
**ESP-IDF component for ESP32-S3**. The CMake adapter imports the archive
and makes its generated C header available to that component. ESP-IDF
handles startup, FreeRTOS scheduling and peripheral drivers.

The v0.1.0-alpha source preview targets [ESP-IDF 6.0.2](https://github.com/espressif/esp-idf/tree/7101770dc6db2667b3c477cc31365dd1acd6db4e).
If you want to boot a standalone Blood program in QEMU, start with
[esp-hal](https://github.com/esp-blood/esp-hal).

## Run the host check

From this checkout, use Bash, CMake 3.22 or later, a C compiler and `ar`.

```bash
bash tests/check.sh
```

The [host test](tests/CMakeLists.txt) simulates the ESP-IDF import command,
links a sample C archive and runs its consumer. It rejects relative paths,
missing headers and missing archives. It runs offline without a Blood
compiler, an ESP-IDF installation or a board.

## Link an ESP32-S3 component

On Apple Silicon macOS, follow the [build guide](docs/build.md) to prepare
the Xtensa compiler and ESP-IDF 6.0.2, then build the `roundtrip` example.
Keep the following absolute paths in the same shell.

| Variable | Directory |
| --- | --- |
| `ESP_BLOOD_ROOT` | The separate esp-hal SDK checkout |
| `ESP_BLOOD_IDF_ROOT` | This adapter checkout containing `blood.cmake` |
| `ESP_BLOOD_LIB_DIR` | The build directory containing `libroundtrip.a` and `roundtrip.h` |

In the component's `CMakeLists.txt`, add these lines after `idf_component_register(...)`.

```cmake
include("$ENV{ESP_BLOOD_IDF_ROOT}/blood.cmake")
esp_blood_link(${COMPONENT_LIB} roundtrip "$ENV{ESP_BLOOD_LIB_DIR}")
```

In `main.c`, call the Blood export from `app_main` so the linker includes
the archive member. The Blood function calls back into `sdk_echo`.

```c
#include <stdint.h>
#include "roundtrip.h"

int32_t sdk_echo(int32_t value)
{
    return ~value;
}

void app_main(void)
{
    (void)roundtrip_echo(41);
}
```

Run `idf.py build` from the ESP-IDF project root. Check the final ELF and
linker map for both `roundtrip_echo` and `sdk_echo`. Assess task stack and
thread-local storage requirements before running on hardware.

Import each package name once per project. When replacing `roundtrip`, use
the new package name, generated header, export and callbacks. Keep the
archive and header from the same build. The adapter checks paths and file
presence but cannot verify ABI compatibility.

Source preview · `v0.1.0-alpha` · [MIT OR Apache-2.0](LICENSE.md) · [Ecosystem](https://github.com/esp-blood/esp-blood)
