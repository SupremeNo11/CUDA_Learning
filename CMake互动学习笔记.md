# CMake 互动学习笔记

## 学习概览

| 课程 | 主题 | 得分 |
|------|------|------|
| 第一课 | CMake 基础结构 | 3/3 ✅ |
| 第二课 | 变量 | 3/3 ✅ |
| 第三课 | 创建库 | 2/3 ⚠️ |
| 第四课 | 链接库 | 3/3 ✅ |
| 第五课 | 包含目录 | 2/3 ⚠️ |
| 第六课 | C++ 标准设置 | 1/3 ⚠️ |
| 第七课 | 条件判断 | 1/3 ⚠️ |
| 第八课 | CUDA 项目基础 | 未完成 |

**总分**: 15/21 (71%)

---

## 第一课：CMake 基础结构

### 知识点

每个 CMake 项目都需要一个 `CMakeLists.txt` 文件，基本结构如下：

```cmake
# 1. 指定 CMake 最低版本（必须放在第一行）
cmake_minimum_required(VERSION 3.10)

# 2. 定义项目名称
project(MyProject)

# 3. 生成可执行文件
add_executable(程序名 源文件.cpp)
```

### 练习题 1

| 题号 | 问题 | 你的答案 | 正确答案 | 结果 |
|------|------|----------|----------|------|
| 1 | CMake 项目的配置文件必须叫什么名字？ | CMakeLists.txt | CMakeLists.txt | ✅ |
| 2 | `cmake_minimum_required(VERSION 3.10)` 的作用？ | 指定CMake的最低版本 | 指定运行此CMakeLists.txt所需的最低CMake版本 | ✅ |
| 3 | 创建名为 `myapp` 的可执行文件，源文件是 `main.cpp` | add_executable(myapp main.cpp) | add_executable(myapp main.cpp) | ✅ |

---

## 第二课：变量

### 知识点

```cmake
# 定义变量
set(MY_VAR "Hello")

# 使用变量（用 ${} 包裹）
message(STATUS ${MY_VAR})  # 输出: Hello
```

### 常用内置变量

```cmake
PROJECT_NAME       # 项目名称
PROJECT_SOURCE_DIR # 项目源码目录
PROJECT_BINARY_DIR # 项目构建目录
CMAKE_BUILD_TYPE   # 构建类型 (Debug/Release)
CMAKE_CXX_STANDARD # C++ 标准
```

### 练习题 2

| 题号 | 问题 | 你的答案 | 正确答案 | 结果 |
|------|------|----------|----------|------|
| 1 | 如何定义变量 `APP_NAME` 值为 "myprogram"？ | set(APP_NAME "myprogram") | set(APP_NAME "myprogram") | ✅ |
| 2 | 如何使用这个变量？ | ${APP_NAME} | ${APP_NAME} | ✅ |
| 3 | `PROJECT_SOURCE_DIR` 表示什么？ | 项目源路径 | 项目源码目录（包含 CMakeLists.txt 的目录） | ✅ |

---

## 第三课：创建库

### 知识点

```cmake
# 静态库 (.a 或 .lib)
add_library(库名 STATIC 源文件.cpp)

# 动态库 (.so 或 .dll)
add_library(库名 SHARED 源文件.cpp)

# 头文件库（不需要编译）
add_library(库名 INTERFACE)
```

### 库类型对比

| 类型 | 编译时机 | 文件格式 | 特点 |
|------|----------|----------|------|
| STATIC | 编译时 | .a / .lib | 代码复制到可执行文件，文件大，部署简单 |
| SHARED | 运行时 | .so / .dll | 独立文件，文件小，需要确保库文件存在 |
| INTERFACE | 不编译 | 无 | 仅用于传递头文件包含目录 |

### 练习题 3

| 题号 | 问题 | 你的答案 | 正确答案 | 结果 |
|------|------|----------|----------|------|
| 1 | 创建名为 `mylib` 的静态库，源文件是 `utils.cpp` | add_library(mylib STATIC utils.cpp) | add_library(mylib STATIC utils.cpp) | ✅ |
| 2 | 静态库和动态库的区别？ | 静态库会直接连接到目标文件中... | 静态库：编译时链接，代码复制到可执行文件<br>动态库：运行时加载，独立文件 | ⚠️ |
| 3 | `INTERFACE` 类型的库用途？ | 不知道 | 仅用于头文件，不编译，用于传递包含目录 | ❌ |

### INTERFACE 库示例

```cmake
# 头文件库示例
add_library(mylib INTERFACE)
target_include_directories(mylib INTERFACE ${CMAKE_CURRENT_SOURCE_DIR}/include)
```

---

## 第四课：链接库

### 知识点

```cmake
add_executable(myapp main.cpp)
add_library(mylib STATIC utils.cpp)
target_link_libraries(myapp mylib)  # 链接 mylib 到 myapp
```

### 可见性修饰符

| 修饰符 | 当前目标 | 依赖此目标的目标 | 说明 |
|--------|----------|------------------|------|
| PUBLIC | ✅ 可用 | ✅ 可用 | 链接此库的目标也能使用 |
| PRIVATE | ✅ 可用 | ❌ 不可用 | 仅当前目标使用 |
| INTERFACE | ❌ 不可用 | ✅ 可用 | 仅依赖此目标的目标使用 |

### 练习题 4

| 题号 | 问题 | 你的答案 | 正确答案 | 结果 |
|------|------|----------|----------|------|
| 1 | 将 `mylib` 链接到 `myapp` | target_link_libraries(myapp mylib) | target_link_libraries(myapp mylib) | ✅ |
| 2 | PUBLIC/PRIVATE/INTERFACE 区别？ | PUBILC连接到此库的目标也能使用... | PUBLIC: 当前目标和依赖者都能用<br>PRIVATE: 仅当前目标<br>INTERFACE: 仅依赖者 | ⚠️ 拼写错误 |
| 3 | A 用 PRIVATE 链接 B，C 依赖 A，C 能否用 B？ | 不能，PRIVATE只能A使用 | 不能，PRIVATE 不传递 | ✅ |

---

## 第五课：包含目录

### 知识点

```cmake
add_library(mylib STATIC utils.cpp)

# 设置包含目录
target_include_directories(mylib PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
```

### 练习题 5

| 题号 | 问题 | 你的答案 | 正确答案 | 结果 |
|------|------|----------|----------|------|
| 1 | 设置包含目录 | target_inlcude_directories（拼写错误） | target_include_directories | ❌ |
| 2 | 添加两个目录 | target_include_directories(mylib PUBLIC /path/to/headers1 /path/to/headers2) | target_include_directories(mylib PUBLIC /path/to/headers1 /path/to/headers2) | ✅ |
| 3 | `${CMAKE_CURRENT_SOURCE_DIR}` 表示？ | 表示当前CMAKE源路径 | 当前 CMakeLists.txt 所在目录 | ⚠️ |

### 常见拼写错误提醒

| 错误写法 | 正确写法 |
|----------|----------|
| target_inlcude_directories | target_include_directories |
| add_excutable | add_executable |
| projectt | project |

---

## 第六课：C++ 标准设置

### 知识点

```cmake
# 全局设置
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
```

```cmake
# 针对特定目标
add_executable(myapp main.cpp)
set_target_properties(myapp PROPERTIES
    CXX_STANDARD 17
    CXX_STANDARD_REQUIRED ON
)
```

### 变量说明

| 变量 | 作用 |
|------|------|
| CMAKE_CXX_STANDARD | 设置 C++ 标准版本 (11, 14, 17, 20) |
| CMAKE_CXX_STANDARD_REQUIRED | ON: 强制要求，不支持则报错<br>OFF: 不支持则降级 |
| CMAKE_CXX_EXTENSIONS | ON: 启用编译器扩展 (gnu++17)<br>OFF: 严格标准 (c++17) |

### 练习题 6

| 题号 | 问题 | 你的答案 | 正确答案 | 结果 |
|------|------|----------|----------|------|
| 1 | 设置 C++17 标准 | set(CMAKE_CXX_STANDARD 17) | set(CMAKE_CXX_STANDARD 17) | ✅ |
| 2 | `CMAKE_CXX_STANDARD_REQUIRED ON` 作用？ | 不知道 | 强制要求使用指定的标准，如果编译器不支持则报错 | ❌ |
| 3 | 不设置 `REQUIRED` 会怎样？ | 不知道 | 如果编译器不支持指定标准，会降级到较低标准，不会报错 | ❌ |

### 最佳实践

```cmake
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)  # 强制要求
set(CMAKE_CXX_EXTENSIONS OFF)        # 禁用编译器扩展
```

---

## 第七课：条件判断

### 知识点

```cmake
# 基本语法
if(条件)
    # 代码
endif()

# 带分支
if(条件)
    # 条件为真
else()
    # 条件为假
endif()
```

### 常用条件

```cmake
# 字符串比较
if(CMAKE_BUILD_TYPE STREQUAL "Debug")

# 版本比较
if(CMAKE_VERSION VERSION_LESS "3.20")

# 数字比较
if(VALUE EQUAL 10)

# 检查变量
if(ENABLE_CUDA)

# 逻辑运算
if(COND1 AND COND2)
if(COND1 OR COND2)
if(NOT COND)
```

### 练习题 7

| 题号 | 问题 | 你的答案 | 正确答案 | 结果 |
|------|------|----------|----------|------|
| 1 | Debug 模式添加 `-g` 选项 | if(CMAKE_BUILD_TYPE STREQUAL "Debug") | if(CMAKE_BUILD_TYPE STREQUAL "Debug")<br>    add_compile_options(-g)<br>endif() | ⚠️ 不完整 |
| 2 | STREQUAL 和 EQUAL 区别？ | 不知道 | STREQUAL: 字符串比较<br>EQUAL: 数字比较 | ❌ |
| 3 | 判断变量 `MY_VAR` 是否存在且为真 | if(MY_VAR) | if(MY_VAR) 或 if(DEFINED MY_VAR) | ✅ |

### 比较运算符对比

| 运算符 | 用途 | 示例 |
|--------|------|------|
| STREQUAL | 字符串比较 | if(VAR STREQUAL "Debug") |
| EQUAL | 数字比较 | if(NUM EQUAL 10) |
| VERSION_LESS | 版本比较 | if(V1 VERSION_LESS "3.20") |
| VERSION_GREATER | 版本比较 | if(V1 VERSION_GREATER "3.10") |
| LESS | 数字小于 | if(NUM LESS 10) |
| GREATER | 数字大于 | if(NUM GREATER 10) |

---

## 第八课：CUDA 项目基础

### 知识点

```cmake
# 方法1: 直接启用 CUDA
project(MyProject LANGUAGES CXX CUDA)

# 方法2: 动态启用
project(MyProject LANGUAGES CXX)
enable_language(CUDA)
```

```cmake
# 添加 CUDA 源文件
add_executable(myapp main.cpp kernel.cu)
```

### CUDA 相关设置

```cmake
# CUDA 标准
set(CMAKE_CUDA_STANDARD 17)
set(CMAKE_CUDA_STANDARD_REQUIRED ON)

# CUDA 架构 (SM 版本)
set(CMAKE_CUDA_ARCHITECTURES 75 86 89)

# SM 版本对应 GPU
# 75: Turing (RTX 20xx, GTX 16xx)
# 80: Ampere (RTX 30xx, A100)
# 86: Ampere (RTX 30xx mobile)
# 89: Ada Lovelace (RTX 40xx)
```

### 练习题 8（未完成）

| 题号 | 问题 | 你的答案 | 正确答案 | 结果 |
|------|------|----------|----------|------|
| 1 | 创建 CUDA 可执行文件 | - | add_executable(cuda_app main.cpp kernel.cu) | - |
| 2 | `LANGUAGES CUDA` 作用？ | - | 启用 CUDA 语言支持 | - |
| 3 | CUDA 源文件扩展名？ | - | .cu | - |

---

## 学习总结

### 掌握的知识点 ✅

- [x] CMake 基础结构（cmake_minimum_required, project, add_executable）
- [x] 变量定义和使用（set, ${}）
- [x] 创建库（add_library STATIC/SHARED）
- [x] 链接库（target_link_libraries）
- [x] 可见性修饰符（PUBLIC/PRIVATE/INTERFACE）
- [x] 包含目录（target_include_directories）
- [x] C++ 标准设置（CMAKE_CXX_STANDARD）
- [x] 条件判断基本语法（if/else/endif）

### 需要加强的知识点 ⚠️

- [ ] INTERFACE 库的用途
- [ ] CMAKE_CXX_STANDARD_REQUIRED 的作用
- [ ] STREQUAL vs EQUAL 的区别
- [ ] 条件判断的完整写法

### 常见错误提醒

1. **拼写错误**：
   - `target_inlcude_directories` → `target_include_directories`
   - `PUBILC` → `PUBLIC`

2. **概念混淆**：
   - 静态库 vs 动态库的链接时机
   - PRIVATE 不传递依赖

3. **遗漏知识点**：
   - CMAKE_CXX_STANDARD_REQUIRED 的必要性
   - INTERFACE 库用于头文件库

---

## 下一步学习建议

1. **巩固基础**：复习第三、六、七课的知识点
2. **动手实践**：使用 `cmake_practice/` 目录下的练习项目
3. **阅读文档**：参考 `CMake学习指南.md` 深入学习
4. **实际应用**：改进你的 CUDA 项目 CMake 配置

---

## 附录：常用命令速查表

```cmake
# 项目定义
cmake_minimum_required(VERSION 3.10)
project(MyProject LANGUAGES CXX CUDA)

# 标准
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# 可执行文件
add_executable(myapp main.cpp)

# 库
add_library(mylib STATIC lib.cpp)
add_library(mylib SHARED lib.cpp)
add_library(mylib INTERFACE)

# 链接
target_link_libraries(myapp PRIVATE mylib)

# 包含目录
target_include_directories(mylib PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)

# 条件判断
if(CMAKE_BUILD_TYPE STREQUAL "Debug")
    add_compile_options(-g)
endif()

# CUDA
set(CMAKE_CUDA_STANDARD 17)
set(CMAKE_CUDA_ARCHITECTURES 75 86)
```

---

学习日期：2026-05-07
