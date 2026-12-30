# Blood 的 ESP-IDF 适配器

<a href="README.md">English</a> · [发布说明](RELEASE_NOTES.md) · [ESP32-S3 构建指南](docs/build.md)

使用 [`esp_blood_link`](blood.cmake) 将 [Blood](https://github.com/anomalyco/blood)
静态库链接到 **ESP32-S3 的 ESP-IDF 组件**。CMake 适配器导入静态库，使该组件可以引用生成的 C 头文件。
ESP-IDF 负责启动、FreeRTOS 调度和外设驱动。

v0.1.0-alpha 源码预览版面向 [ESP-IDF 6.0.2](https://github.com/espressif/esp-idf/tree/7101770dc6db2667b3c477cc31365dd1acd6db4e)。
如需在 QEMU 中启动独立的 Blood 程序，请从 [esp-hal](https://github.com/esp-blood/esp-hal) 入手。

## 运行主机测试

在本仓库根目录运行以下命令。需要 Bash、CMake 3.22 或更高版本、C 编译器和 `ar`。

```bash
bash tests/check.sh
```

[主机测试](tests/CMakeLists.txt)模拟 ESP-IDF 的导入命令，链接示例 C 静态库并运行调用程序。
它会检查相对路径、头文件缺失和静态库缺失三种错误。测试可离线运行，无需 Blood
编译器、ESP-IDF 环境或开发板。

## 链接 ESP32-S3 组件

在搭载 Apple 芯片的 Mac 上按[构建指南](docs/build.md)准备 Xtensa 编译器和 ESP-IDF 6.0.2，
再构建 `roundtrip` 示例。在同一个终端中保留以下环境变量，路径均需使用绝对路径。

| 变量 | 目录 |
| --- | --- |
| `ESP_BLOOD_ROOT` | 独立的 esp-hal SDK 仓库根目录 |
| `ESP_BLOOD_IDF_ROOT` | 本适配器仓库的根目录，包含 `blood.cmake` |
| `ESP_BLOOD_LIB_DIR` | 包含 `libroundtrip.a` 和 `roundtrip.h` 的构建目录 |

在组件的 `CMakeLists.txt` 中，紧跟 `idf_component_register(...)` 添加以下两行。

```cmake
include("$ENV{ESP_BLOOD_IDF_ROOT}/blood.cmake")
esp_blood_link(${COMPONENT_LIB} roundtrip "$ENV{ESP_BLOOD_LIB_DIR}")
```

在 `main.c` 的 `app_main` 中调用 Blood 导出函数，让链接器保留静态库中的实现。
该函数会回调 `sdk_echo`。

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

在 ESP-IDF 项目根目录运行 `idf.py build`，检查最终的 ELF 和链接映射文件是否包含
`roundtrip_echo` 与 `sdk_echo` 两个符号。真机运行前请评估任务栈和线程局部存储的空间需求。

同一项目内每个包名只能导入一次。替换 `roundtrip` 时，请同步更新包名、生成的头文件、
导出函数和回调。头文件和静态库应来自同一次构建。适配器只检查路径和文件是否存在，无法验证 ABI 兼容性。

源码预览 · `v0.1.0-alpha` · [MIT OR Apache-2.0](LICENSE.md) · [生态入口](https://github.com/esp-blood/esp-blood)
