cmake_minimum_required(VERSION 3.18)
project(thread_index CUDA)

set(CUDA_SEPARABLE_COMPILATION ON)
set(CMAKE_CUDA_STANDARD 14)
set(CMAKE_CUDA_STANDARD_REQUIRED ON)

add_executable(thread_index thread_index.cu)

# target_compile_options(thread_index PRIVATE
#     $<$<COMPILE_LANGUAGE:CUDA>:-arch=sm_75>
# )
