cmake_minimum_required(VERSION 3.22)
project(adapter_check LANGUAGES C)

# ESP-IDF supplies this command when it configures the real component.
function(add_prebuilt_library target archive)
    add_library("${target}" STATIC IMPORTED GLOBAL)
    set_target_properties("${target}" PROPERTIES IMPORTED_LOCATION "${archive}")
endfunction()

include("${CMAKE_CURRENT_LIST_DIR}/../blood.cmake")
add_executable(consumer consumer.c)
esp_blood_link(consumer sample "${PAIR}")
get_target_property(exposed consumer INTERFACE_INCLUDE_DIRECTORIES)
if(exposed)
    message(FATAL_ERROR "The component exported a private include path")
endif()
