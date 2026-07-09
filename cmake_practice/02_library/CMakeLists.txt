# 练习 2: 包含库的 CMake 项目
# 这个示例展示如何创建和使用库

cmake_minimum_required(VERSION 3.10)
project(LibraryExample VERSION 1.0.0)

# 设置 C++ 标准
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# ========== 创建静态库 ==========
add_library(math_utils STATIC
    math_utils.cpp
)

# 设置库的包含目录（PUBLIC 表示依赖此库的目标也能访问）
target_include_directories(math_utils PUBLIC
    ${CMAKE_CURRENT_SOURCE_DIR}
)

# ========== 创建可执行文件 ==========
add_executable(math_app main.cpp)

# 链接库到可执行文件
target_link_libraries(math_app PRIVATE math_utils)

# ========== 设置输出目录 ==========
set_target_properties(math_app PROPERTIES
    RUNTIME_OUTPUT_DIRECTORY ${PROJECT_SOURCE_DIR}/bin
)

# ========== 打印配置信息 ==========
message(STATUS "========== 项目配置 ==========")
message(STATUS "项目名称: ${PROJECT_NAME}")
message(STATUS "项目版本: ${PROJECT_VERSION}")
message(STATUS "C++ 标准: ${CMAKE_CXX_STANDARD}")
message(STATUS "==============================")
