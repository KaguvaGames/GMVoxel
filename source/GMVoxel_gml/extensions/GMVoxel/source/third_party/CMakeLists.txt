cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party: miniz 3.0.2 (MIT), unmodified, in miniz/ (its download and checksum are in VERSION.txt).
#  - Only its deflate and inflate are used: no archives, no stdio.
#  - An OBJECT library whose objects go straight into our library (EXT_MAIN_TARGET): static libraries (iOS) do not absorb
#    the static libraries they link. Its names get a prefix, so another extension's miniz can't clash on iOS.
# =============================================================================

enable_language(C)
add_library(ext_third_party INTERFACE)

set(MZ_ROOT "${CMAKE_CURRENT_LIST_DIR}/miniz")
add_library(tp_miniz OBJECT "${CMAKE_CURRENT_LIST_DIR}/gmvoxel_miniz.c")
set_target_properties(tp_miniz PROPERTIES POSITION_INDEPENDENT_CODE ON C_VISIBILITY_PRESET hidden C_STANDARD 99)
target_include_directories(tp_miniz PRIVATE "${CMAKE_CURRENT_LIST_DIR}" "${MZ_ROOT}")
if(MSVC)
  target_compile_options(tp_miniz PRIVATE /W0 /O2)
else()
  target_compile_options(tp_miniz PRIVATE -w -O2)
endif()

if(NOT EXT_MAIN_TARGET)
  set(EXT_MAIN_TARGET "${PROJECT_NAME}")
endif()
target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:tp_miniz>)
# SYSTEM: our strict build must not see warnings from the headers
target_include_directories(ext_third_party SYSTEM INTERFACE "${CMAKE_CURRENT_LIST_DIR}" "${MZ_ROOT}")
if(UNIX AND NOT APPLE AND NOT ANDROID)
  target_link_libraries(ext_third_party INTERFACE m pthread dl)
endif()
