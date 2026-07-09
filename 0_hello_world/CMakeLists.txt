# cmake_minimum_required(VERSION 3.18)
# project(HelloWorld 
#     VERSION 1.0.0
#     LANGUAGES CXX CUDA
#     DESCRIPTION "CUDA Hello World 示例"
# )

# set(CMAKE_CXX_STANDARD 17)
# set(CMAKE_CXX_STANDARD_REQUIRED ON)
# set(CMAKE_CUDA_STANDARD 17)
# set(CMAKE_CUDA_STANDARD_REQUIRED ON)

# set(CMAKE_CUDA_ARCHITECTURES 75 86)

# if(MSVC)
#     add_compile_options(/W4)
# else()
#     add_compile_options(-Wall -Wextra)
# endif()

add_executable(hello_world hello_world.cu)

# set_target_properties(hello_world PROPERTIES
#     RUNTIME_OUTPUT_DIRECTORY ${PROJECT_SOURCE_DIR}/../bin
# )

message(STATUS "========== HelloWorld 项目配置 ==========")
message(STATUS "项目名称: ${PROJECT_NAME}")
message(STATUS "项目版本: ${PROJECT_VERSION}")
message(STATUS "C++ 标准: ${CMAKE_CXX_STANDARD}")
message(STATUS "CUDA 标准: ${CMAKE_CUDA_STANDARD}")
message(STATUS "CUDA 架构: ${CMAKE_CUDA_ARCHITECTURES}")
message(STATUS "==========================================")