# ESP-IDF adapter for Blood

<a href="README.zh_CN.md">简体中文</a> · [Release notes](RELEASE_NOTES.md) · [ESP32-S3 build guide](docs/build.md)

Link a Blood static library into an ESP-IDF component with one CMake call.
The [adapter](blood.cmake) imports the archive and adds its generated C header
directory to the consuming target. ESP-IDF owns startup, the scheduler and
peripheral drivers. This optional integration follows the separation used by
[esp-rs](https://github.com/esp-rs/esp-idf).

## Run the host check

From this checkout, use Bash, CMake 3.22 or later, a C compiler and `ar`.

```bash
bash tests/check.sh
```

The [test](tests/CMakeLists.txt) simulates the ESP-IDF import command,
links a sample archive and runs its consumer. It rejects a relative path
and incomplete archive and header pairs. It needs no network, Blood
compiler, ESP-IDF installation or hardware.

## Link an ESP32-S3 component

Follow the [build guide](docs/build.md) to set `ESP_BLOOD_IDF_ROOT` to
this checkout and `ESP_BLOOD_LIB_DIR` to the absolute directory holding
`libroundtrip.a` and `roundtrip.h`. After `idf_component_register(...)`
in the component's `CMakeLists.txt`, add the following lines.

```cmake
include("$ENV{ESP_BLOOD_IDF_ROOT}/blood.cmake")
esp_blood_link(${COMPONENT_LIB} roundtrip "$ENV{ESP_BLOOD_LIB_DIR}")
```

Call the export from the entry point so the linker pulls the implementation
from the archive. A minimal `main.c` looks like this.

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

Use each package name once per project.
For a different package, replace `roundtrip` with its name. Keep the header
and archive from the same build. The adapter checks file presence only.

The alpha target is ESP32-S3 with ESP-IDF 6.0.2. Budget task stacks and
thread-local storage before running on hardware.

Private source preview · `v0.1.0-alpha` · [Current terms](LICENSE.md) · [Ecosystem](https://github.com/esp-blood/esp-blood)
