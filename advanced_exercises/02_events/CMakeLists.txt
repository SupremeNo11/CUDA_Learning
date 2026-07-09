cmake_minimum_required(VERSION 3.18)
project(events CUDA)

add_executable(events events.cu)
target_compile_options(events PRIVATE $<$<COMPILE_LANGUAGE:CUDA>:-arch=sm_75>)