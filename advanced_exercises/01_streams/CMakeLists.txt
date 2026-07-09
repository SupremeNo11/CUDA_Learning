cmake_minimum_required(VERSION 3.18)
project(streams CUDA)

add_executable(streams streams.cu)
target_compile_options(streams PRIVATE $<$<COMPILE_LANGUAGE:CUDA>:-arch=sm_75>)