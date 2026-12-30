# Blood 的 ESP-IDF 适配器

[English](README.md) · [ESP32-S3 构建指南](docs/build.md)

通过一次 CMake 调用，把 Blood 静态库链接到 ESP-IDF 组件。
[适配器](blood.cmake)导入静态库，并将生成的 C 头文件目录添加到使用它的目标。
ESP-IDF 负责启动、调度和外设驱动。这个可选集成参考了
[esp-rs](https://github.com/esp-rs/esp-idf) 的分层方式。

## 运行主机测试

在本仓库根目录运行以下命令。需要 Bash、CMake 3.22 或更高版本、C 编译器和 `ar`。

```bash
bash tests/check.sh
```

[测试](tests/CMakeLists.txt)模拟 ESP-IDF 的导入命令，链接示例静态库并运行调用程序。
它会检查相对路径、静态库缺失和头文件缺失三种错误。测试无需联网，无需 Blood
编译器、ESP-IDF 环境或硬件。

## 链接 ESP32-S3 组件

按[构建指南](docs/build.md)将 `ESP_BLOOD_IDF_ROOT` 设为本仓库根目录，
将 `ESP_BLOOD_LIB_DIR` 设为存放 `libroundtrip.a` 和 `roundtrip.h` 的绝对路径。
在组件的 `CMakeLists.txt` 中，紧跟 `idf_component_register(...)` 添加以下两行。

```cmake
include("$ENV{ESP_BLOOD_IDF_ROOT}/blood.cmake")
esp_blood_link(${COMPONENT_LIB} roundtrip "$ENV{ESP_BLOOD_LIB_DIR}")
```

从应用入口调用导出函数，让链接器保留静态库中的实现。下面是最小的 `main.c` 示例。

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

同一项目内每个包名只能导入一次。如果使用其他包，将 `roundtrip` 换成对应包名。
头文件和静态库应来自同一次构建。适配器只检查文件是否存在。

Alpha 版本面向 ESP32-S3 和 ESP-IDF 6.0.2。真机运行前请为任务栈和线程局部存储预留空间。

私有源码预览 · `v0.1.0-alpha` · [当前许可](LICENSE.md) · [生态入口](https://github.com/esp-blood/esp-blood)
