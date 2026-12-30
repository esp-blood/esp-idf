# The archive and its generated header must come from the same blood build.
function(esp_blood_link component package directory)
    set(archive "${directory}/lib${package}.a")
    if(NOT IS_ABSOLUTE "${directory}" OR NOT EXISTS "${archive}" OR
       NOT EXISTS "${directory}/${package}.h")
        message(FATAL_ERROR "Expected ${archive} and ${directory}/${package}.h from blood build")
    endif()
    add_prebuilt_library(esp_blood_${package} "${archive}")
    target_include_directories(${component} PRIVATE "${directory}")
    target_link_libraries(${component} PRIVATE esp_blood_${package})
endfunction()
