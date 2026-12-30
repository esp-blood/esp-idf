# ESP-IDF integration

[esp-rs/esp-idf](https://github.com/esp-rs/esp-idf/tree/ad05da4c3ee9526c075ede17337db33d9a516bdc)
is an architecture reference. The Blood adapter links a generated
static library and matching C header into an ESP-IDF component.

[ESP-IDF 6.0.2](https://github.com/espressif/esp-idf/tree/7101770dc6db2667b3c477cc31365dd1acd6db4e)
is a separate dependency. Its [top-level license](https://github.com/espressif/esp-idf/blob/7101770dc6db2667b3c477cc31365dd1acd6db4e/LICENSE)
is Apache-2.0. Check each included component, submodule and managed
dependency under its own terms. Keep the dependency lock, final map
and applicable notices together when preparing a distribution.

## Build tools and firmware

The [Blood host compiler](https://github.com/anomalyco/blood/releases/tag/v0.0.27)
and [experimental target compiler](https://github.com/mutatrum/blood/tree/8521d2dbd97fa33a1e9e7880b8ab32edcc11819b)
are external inputs. Both carry the MIT notice of Anomaly, copyright
2026. Keep each tool's own license, third-party notices and Unicode
terms with any redistribution of that tool.

This source package excludes prebuilt tools, ROM files and firmware.
For a binary distribution, check the actual linked objects and embedded
data, including any compiler runtime, standard library and vendor code.
Keep the applicable license texts, modification notices and attribution.
