cmake_minimum_required(VERSION 3.22.1)
project(text_reader C)

# L2-065: hands the language data and the pixels to Tesseract in memory.
add_library(text_reader SHARED text_reader.c)
target_compile_options(text_reader PRIVATE -Wall -Wextra -Werror)
target_link_libraries(text_reader PRIVATE jnigraphics dl)
# 16 KiB pages for every ABI (tool/android_16kb_elf_check.py).
target_link_options(text_reader PRIVATE "-Wl,-z,max-page-size=16384")
