# CUDA 学习项目 - AGENTS.md

## 项目概述

这是一个 CUDA 学习项目，包含 CUDA 编程示例代码。当前只有一个示例：`0_hello_world`。

## 环境要求

- **CUDA 版本**: 12.0
- **编译器**: nvcc (NVIDIA CUDA compiler)
- **构建系统**: CMake
- **C++ 编译器**: g++ (GCC 13)

## 项目结构

```
CL/
├── 0_hello_world/        # CUDA hello world 示例
│   ├── CMakeLists.txt    # 子项目 CMake 配置
│   └── hello_world.cu    # CUDA 源码
├── build/                # CMake 构建目录
└── .vscode/              # VSCode 配置
```

## 构建命令

### 配置项目（在 build 目录中）
```bash
cd build
cmake ../0_hello_world
```

### 编译
```bash
cd build
make
```

### 运行示例
```bash
cd build
./hello_world
```

### 清理构建
```bash
cd build
make clean
```

## CUDA 开发注意事项

1. **文件扩展名**: CUDA 源文件使用 `.cu` 扩展名，头文件使用 `.cuh`
2. **内核函数**: 使用 `__global__` 修饰符定义
3. **内核调用**: 使用 `<<<grid, block>>>` 语法启动内核
4. **设备重置**: 程序结束前调用 `cudaDeviceReset()` 确保正确清理

## VSCode 配置

项目已配置 CMake 源目录指向 `0_hello_world`，可直接使用 VSCode 的 CMake Tools 扩展进行构建。

## 相关资源

同级目录 `CUDA_Freshman/` 包含更多 CUDA 学习示例（27+ 个示例），可作为参考。
