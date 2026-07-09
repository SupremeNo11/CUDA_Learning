# CMake 实践练习指南

## 练习目录结构

```
cmake_practice/
├── 01_basic/              # 练习1: 最简单的 CMake 项目
│   ├── CMakeLists.txt
│   └── main.cpp
├── 02_library/            # 练习2: 包含库的项目
│   ├── CMakeLists.txt
│   ├── main.cpp
│   ├── math_utils.h
│   └── math_utils.cpp
└── 03_cuda_advanced/      # 练习3: CUDA 高级项目
    ├── CMakeLists.txt
    └── vector_add.cu
```

---

## 练习 1: 最简单的 CMake 项目

### 学习目标
- 理解 CMake 基本结构
- 学会创建可执行文件
- 掌握基本变量和消息输出

### 文件说明

**main.cpp** - 简单的 C++ 程序
```cpp
#include <iostream>

int main() {
    std::cout << "Hello from CMake Practice!" << std::endl;
    std::cout << "C++ Standard: " << __cplusplus << std::endl;
    return 0;
}
```

**CMakeLists.txt** - CMake 配置文件
```cmake
cmake_minimum_required(VERSION 3.10)
project(BasicExample)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_executable(basic_app main.cpp)

message(STATUS "========== 项目配置 ==========")
message(STATUS "项目名称: ${PROJECT_NAME}")
message(STATUS "C++ 标准: ${CMAKE_CXX_STANDARD}")
message(STATUS "==============================")
```

### 构建步骤

```bash
cd cmake_practice/01_basic
mkdir build
cd build
cmake ..
make
./basic_app
```

### 预期输出

```
Hello from CMake Practice!
C++ Standard: 201703
```

---

## 练习 2: 包含库的项目

### 学习目标
- 学会创建静态库
- 理解 target_include_directories
- 掌握 target_link_libraries
- 理解 PUBLIC/PRIVATE/INTERFACE

### 文件说明

**math_utils.h** - 数学工具库头文件
```cpp
#ifndef MATH_UTILS_H
#define MATH_UTILS_H

int factorial(int n);
int fibonacci(int n);
int gcd(int a, int b);

#endif
```

**math_utils.cpp** - 数学工具库实现
```cpp
#include "math_utils.h"

int factorial(int n) {
    if (n <= 1) return 1;
    return n * factorial(n - 1);
}

int fibonacci(int n) {
    if (n <= 1) return n;
    return fibonacci(n - 1) + fibonacci(n - 2);
}

int gcd(int a, int b) {
    while (b != 0) {
        int temp = b;
        b = a % b;
        a = temp;
    }
    return a;
}
```

**main.cpp** - 主程序
```cpp
#include <iostream>
#include "math_utils.h"

int main() {
    std::cout << "=== 数学工具库测试 ===" << std::endl;
    
    int n = 5;
    std::cout << n << "! = " << factorial(n) << std::endl;
    
    int fib_n = 10;
    std::cout << "斐波那契数列第 " << fib_n << " 项 = " << fibonacci(fib_n) << std::endl;
    
    int a = 48, b = 18;
    std::cout << "gcd(" << a << ", " << b << ") = " << gcd(a, b) << std::endl;
    
    return 0;
}
```

**CMakeLists.txt** - CMake 配置
```cmake
cmake_minimum_required(VERSION 3.10)
project(LibraryExample VERSION 1.0.0)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

add_library(math_utils STATIC math_utils.cpp)

target_include_directories(math_utils PUBLIC ${CMAKE_CURRENT_SOURCE_DIR})

add_executable(math_app main.cpp)

target_link_libraries(math_app PRIVATE math_utils)

set_target_properties(math_app PROPERTIES
    RUNTIME_OUTPUT_DIRECTORY ${PROJECT_SOURCE_DIR}/bin
)

message(STATUS "========== 项目配置 ==========")
message(STATUS "项目名称: ${PROJECT_NAME}")
message(STATUS "项目版本: ${PROJECT_VERSION}")
message(STATUS "==============================")
```

### 构建步骤

```bash
cd cmake_practice/02_library
mkdir build
cd build
cmake ..
make
../bin/math_app
```

### 预期输出

```
=== 数学工具库测试 ===
5! = 120
斐波那契数列第 10 项 = 55
gcd(48, 18) = 6
```

### 关键概念

**add_library** - 创建库
- `STATIC`: 静态库 (.a 或 .lib)
- `SHARED`: 动态库 (.so 或 .dll)
- `INTERFACE`: 头文件库

**target_include_directories** - 设置包含目录
- `PUBLIC`: 对当前目标和依赖者都可见
- `PRIVATE`: 仅对当前目标可见
- `INTERFACE`: 仅对依赖者可见

**target_link_libraries** - 链接库
- 链接顺序很重要：被依赖的库放在后面

---

## 练习 3: CUDA 高级项目

### 学习目标
- 学会启用 CUDA 支持
- 理解 CUDA 架构设置
- 掌握 CUDA 编译选项
- 学会链接 CUDA 库

### 文件说明

**vector_add.cu** - CUDA 向量加法程序
```cpp
#include <stdio.h>

__global__ void vector_add(float *a, float *b, float *c, int n) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx < n) {
        c[idx] = a[idx] + b[idx];
    }
}

void print_vector(float *vec, int n, const char *name) {
    printf("%s: [", name);
    for (int i = 0; i < n && i < 10; i++) {
        printf("%.1f", vec[i]);
        if (i < n - 1 && i < 9) printf(", ");
    }
    if (n > 10) printf(", ...");
    printf("]\n");
}

int main() {
    int n = 1000;
    size_t size = n * sizeof(float);
    
    float *h_a = (float*)malloc(size);
    float *h_b = (float*)malloc(size);
    float *h_c = (float*)malloc(size);
    
    for (int i = 0; i < n; i++) {
        h_a[i] = (float)i;
        h_b[i] = (float)(i * 2);
    }
    
    float *d_a, *d_b, *d_c;
    cudaMalloc(&d_a, size);
    cudaMalloc(&d_b, size);
    cudaMalloc(&d_c, size);
    
    cudaMemcpy(d_a, h_a, size, cudaMemcpyHostToDevice);
    cudaMemcpy(d_b, h_b, size, cudaMemcpyHostToDevice);
    
    int threads = 256;
    int blocks = (n + threads - 1) / threads;
    
    vector_add<<<blocks, threads>>>(d_a, d_b, d_c, n);
    
    cudaMemcpy(h_c, d_c, size, cudaMemcpyDeviceToHost);
    
    print_vector(h_a, n, "向量 A");
    print_vector(h_b, n, "向量 B");
    print_vector(h_c, n, "向量 C (A+B)");
    
    cudaFree(d_a);
    cudaFree(d_b);
    cudaFree(d_c);
    free(h_a);
    free(h_b);
    free(h_c);
    
    printf("\nCUDA 向量加法完成！\n");
    return 0;
}
```

**CMakeLists.txt** - CUDA 项目配置
```cmake
cmake_minimum_required(VERSION 3.18)
project(CUDAAdvanced LANGUAGES CXX CUDA)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CUDA_STANDARD 17)
set(CMAKE_CUDA_STANDARD_REQUIRED ON)

set(CMAKE_CUDA_ARCHITECTURES 75 86 89)

if(CMAKE_BUILD_TYPE STREQUAL "Debug")
    set(CMAKE_CUDA_FLAGS "${CMAKE_CUDA_FLAGS} -G -g")
else()
    set(CMAKE_CUDA_FLAGS "${CMAKE_CUDA_FLAGS} -O3")
endif()

add_executable(vector_add vector_add.cu)

target_link_libraries(vector_add CUDA::cudart)

set_target_properties(vector_add PROPERTIES
    RUNTIME_OUTPUT_DIRECTORY ${PROJECT_SOURCE_DIR}/bin
)

message(STATUS "========== CUDA 项目配置 ==========")
message(STATUS "项目名称: ${PROJECT_NAME}")
message(STATUS "C++ 标准: ${CMAKE_CXX_STANDARD}")
message(STATUS "CUDA 标准: ${CMAKE_CUDA_STANDARD}")
message(STATUS "CUDA 架构: ${CMAKE_CUDA_ARCHITECTURES}")
message(STATUS "构建类型: ${CMAKE_BUILD_TYPE}")
message(STATUS "===================================")
```

### 构建步骤

```bash
cd cmake_practice/03_cuda_advanced
mkdir build
cd build
cmake ..
make
../bin/vector_add
```

### 预期输出

```
向量 A: [0.0, 1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, ...]
向量 B: [0.0, 2.0, 4.0, 6.0, 8.0, 10.0, 12.0, 14.0, 16.0, 18.0, ...]
向量 C (A+B): [0.0, 3.0, 6.0, 9.0, 12.0, 15.0, 18.0, 21.0, 24.0, 27.0, ...]

CUDA 向量加法完成！
```

### 关键概念

**启用 CUDA**
```cmake
project(MyProject LANGUAGES CXX CUDA)
```

**CUDA 架构**
- SM 75: Turing (RTX 20xx, GTX 16xx)
- SM 80: Ampere (RTX 30xx, A100)
- SM 86: Ampere (RTX 30xx mobile)
- SM 89: Ada Lovelace (RTX 40xx)

**CUDA 编译选项**
- `-G`: 生成调试信息
- `-g`: 包含调试符号
- `-O3`: 最高优化级别

---

## 常见问题排查

### 问题 1: CMake 找不到 CUDA

**错误信息**:
```
CMake Error: Could not find CUDA
```

**解决方案**:
```bash
export CUDA_HOME=/usr/local/cuda
export PATH=$CUDA_HOME/bin:$PATH
export LD_LIBRARY_PATH=$CUDA_HOME/lib64:$LD_LIBRARY_PATH
```

### 问题 2: CUDA 架构不匹配

**错误信息**:
```
error: no kernel image is available for execution on the device
```

**解决方案**:
检查你的 GPU 架构并设置正确的 CMAKE_CUDA_ARCHITECTURES:
```bash
nvidia-smi --query-gpu=compute_cap --format=csv
```

### 问题 3: 链接错误

**错误信息**:
```
undefined reference to `factorial(int)'
```

**解决方案**:
确保正确链接库:
```cmake
target_link_libraries(your_target PRIVATE your_library)
```

---

## 进阶练习建议

### 练习 4: 多目录项目
创建包含多个子目录的项目，学习 add_subdirectory()

### 练习 5: 外部库集成
集成 OpenCV、Boost 等第三方库

### 练习 6: 自定义 CMake 模块
编写自定义 CMake 模块查找库

### 练习 7: 测试集成
使用 CTest 添加单元测试

---

## 学习检查清单

- [ ] 理解 CMake 构建流程（配置 → 构建）
- [ ] 掌握基本命令（project、add_executable、add_library）
- [ ] 理解变量和缓存
- [ ] 学会创建和链接库
- [ ] 掌握 CUDA 项目配置
- [ ] 理解现代 CMake 的 target_* 命令
- [ ] 学会调试 CMake 项目

---

## 下一步

1. 完成所有练习
2. 改进你的 CUDA 项目 CMake 配置
3. 阅读 CMake 官方文档
4. 查看开源项目的 CMakeLists.txt

祝你学习顺利！🚀
