# 练习 1: 最简单的 CMake 项目
# 这个示例展示 CMake 的基本结构

# 1. 指定 CMake 最低版本
cmake_minimum_required(VERSION 3.10)

# 2. 定义项目名称
project(BasicExample)

# 3. 设置 C++ 标准
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# 4. 创建可执行文件
add_executable(basic_app main.cpp)

# 5. 打印配置信息
message(STATUS "========== 项目配置 ==========")
message(STATUS "项目名称: ${PROJECT_NAME}")
message(STATUS "C++ 标准: ${CMAKE_CXX_STANDARD}")
message(STATUS "源码目录: ${PROJECT_SOURCE_DIR}")
message(STATUS "构建目录: ${PROJECT_BINARY_DIR}")
message(STATUS "==============================")
