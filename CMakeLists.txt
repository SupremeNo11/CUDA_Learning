cmake_minimum_required(VERSION 3.10)

project(CUDA_LEARNING LANGUAGES CXX CUDA)

set(CMAKE_CUDA_ARCHITECTURES native)

add_subdirectory(0_hello_world)

add_subdirectory(exercises/01_vector_add)

add_subdirectory(exercises/02_vector_mul)