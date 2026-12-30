# esp-idf v0.1.0-alpha

**Source only · ESP32-S3**

Link a [Blood static library](README.md#link-an-esp32-s3-component) into an
ESP-IDF 6.0.2 component for ESP32-S3. The [CMake adapter](blood.cmake)
imports the archive and adds the generated header directory to the consuming
component. ESP-IDF manages startup, FreeRTOS and peripheral drivers.
Standalone CPU0 programs use [esp-hal](https://github.com/esp-blood/esp-hal)
without this adapter.

## Migration and verification

If your project used the former SDK's `esp-idf/blood.cmake`, set
`ESP_BLOOD_IDF_ROOT` to this checkout and include
`$ENV{ESP_BLOOD_IDF_ROOT}/blood.cmake`. Keep `ESP_BLOOD_ROOT` pointed at
esp-hal. Reconfigure the application after changing paths.

- Run [the host check](README.md#run-the-host-check) with `bash tests/check.sh`. It links and runs a C consumer with a simulated ESP-IDF import. It also rejects relative paths, missing archives and missing headers.
- For a target build, follow the [Apple Silicon guide](docs/build.md) and compare your Python environment with the [version snapshot](docs/idf-python-macos-arm64.txt). Verify the export and callback symbols in the final ELF and linker map.

The host check does not verify a firmware link or runtime behavior. Confirm
the callback ABI, task stack and thread-local storage for your application.

## License

Original source is available under [MIT OR Apache-2.0](LICENSE.md).
See [third-party notices](THIRD_PARTY.md) for separate terms.
