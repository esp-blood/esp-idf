# esp-idf v0.1.0-alpha

**Private draft · Source only · ESP32-S3**

The [CMake adapter](blood.cmake) imports a Blood archive and generated
header into an ESP-IDF component. This path targets ESP-IDF 6.0.2 and
ESP32-S3. Native CPU0 startup remains independent of this repository.

## Migration and verification

Replace includes of `esp-idf/blood.cmake` in the former SDK with
`$ENV{ESP_BLOOD_IDF_ROOT}/blood.cmake` in the [component](README.md#link-an-esp32-s3-component).
Use the [environment guide](docs/build.md) for the versioned Python snapshot.
Run `bash tests/check.sh` to link a sample consumer and check rejection of
relative paths, missing archives and missing headers. CI runs this host test.
Check your target ELF, callback ABI, task stack and thread-local storage
separately. The host test uses a simulated component import.

## Distribution

See [current terms](LICENSE.md) and [third-party notices](THIRD_PARTY.md).
The proposed dual license for original work is `MIT OR Apache-2.0`.
This draft grants no permission to publish.
