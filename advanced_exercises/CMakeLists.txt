cmake_minimum_required(VERSION 3.18)
project(cuda_advanced_exercises CUDA)

set(CUDA_SEPARABLE_COMPILATION ON)
set(CMAKE_CUDA_STANDARD 14)
set(CMAKE_CUDA_STANDARD_REQUIRED ON)

# 练习 1：流
add_subdirectory(01_streams)

# 练习 2：事件
add_subdirectory(02_events)

# 练习 3：内存优化
add_subdirectory(03_memory_opt)

# 练习 4：共享内存
add_subdirectory(04_shared_mem)

# 练习 5：Warp 级编程
add_subdirectory(05_warp)

# 练习 6：统一内存
add_subdirectory(06_unified_memory)
