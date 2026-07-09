# CUDA 互动学习笔记

## 学习概览

| 课程 | 主题 | 得分 |
|------|------|------|
| 第一课 | CUDA 基础概念 | 2.5/3 |
| 第二课 | 线程层级结构 | 2/3 |
| 第三课 | 内核函数 | 2/3 |
| 第四课 | 内存管理 | 1/3 |
| 第五课 | 线程索引计算 | 3/3 ✅ |
| 第六课 | 并行计算模式 | 0.5/3 |
| 第七课 | 同步与共享内存 | 3/3 ✅ |
| 第八课 | 性能优化 | 3/3 ✅ |

**总分：17/24 (71%)**

---

## 第一课：CUDA 基础概念

### 知识点

#### 什么是 CUDA？

**CUDA** = Compute Unified Device Architecture（统一计算设备架构）

- NVIDIA 开发的并行计算平台和编程模型
- 让程序员可以使用 C/C++ 直接编程 GPU
- 实现 CPU（主机）和 GPU（设备）的协同工作

#### CPU vs GPU 对比

| 特性 | CPU | GPU |
|------|-----|-----|
| 核心数 | 少（4-64） | 多（数千） |
| 时钟频率 | 高（3-5 GHz） | 低（1-2 GHz） |
| 缓存 | 大 | 小 |
| 适用场景 | 串行、逻辑控制 | 并行、数值计算 |

### 练习题 1

| 题号 | 问题 | 你的答案 | 正确答案 | 结果 |
|------|------|----------|----------|------|
| 1 | CUDA 的全称？ | comupute unified device Arhitecture | Compute Unified Device Architecture | ⚠️ 拼写错误 |
| 2 | CPU/GPU 适合的任务？ | CPU适合逻辑控制，串行计算任务；GPU适合密集型并行计算任务... | CPU：串行、逻辑控制<br>GPU：并行、数值计算 | ✅ |
| 3 | CUDA 程序执行流程？ | CPU和GPU上开辟内存空间，数据从CPU拷贝到GPU... | 分配内存 → 数据传输 → 启动内核 → 结果回传 → 释放内存 | ✅ |

### 拼写纠正

| 错误 | 正确 |
|------|------|
| comupute | Compute |
| Arhitecture | Architecture |

---

## 第二课：线程层级结构

### 知识点

#### 三级线程层级

```
Grid（网格）→ Block（线程块）→ Thread（线程）
```

| 层级 | 说明 | 数量限制 |
|------|------|----------|
| Grid | 网格，一个内核启动的所有线程 | 最多 2^31-1 个 Block |
| Block | 线程块，一组可协作的线程 | 最多 1024 个 Thread |
| Thread | 线程，最小执行单元 | 执行一个内核函数实例 |

### 练习题 2

| 题号 | 问题 | 你的答案 | 正确答案 | 结果 |
|------|------|----------|----------|------|
| 1 | 三级线程层级？ | Grid、Block、Thread | Grid → Block → Thread | ✅ |
| 2 | Block 最多多少 Thread？ | 1024个 | 1024 个 | ✅ |
| 3 | 1000x1000 图像，16x16 Block，需要多少 Block？ | 没理解 | (1000/16) × (1000/16) = 63×63 = 3969 | ❌ |

### 第3题详解

```
横向 Block 数：1000 ÷ 16 = 62.5 → 向上取整 = 63
纵向 Block 数：1000 ÷ 16 = 62.5 → 向上取整 = 63
总共：63 × 63 = 3969 个 Block
```

```cpp
dim3 block(16, 16);
dim3 grid((width + 15) / 16, (height + 15) / 16);
```

---

## 第三课：内核函数

### 知识点

#### 函数修饰符

| 修饰符 | 执行位置 | 调用位置 |
|--------|----------|----------|
| `__global__` | GPU | CPU 或 GPU |
| `__device__` | GPU | GPU |
| `__host__` | CPU | CPU |

#### 内核函数限制

| 限制 | 说明 |
|------|------|
| 不能有返回值 | 必须是 `void` |
| 不能递归 | 内核函数不能调用自己 |
| 不能使用静态变量 | `static` 变量不允许 |
| 不能使用可变参数 | 如 `printf(...)` 形式 |

### 练习题 3

| 题号 | 问题 | 你的答案 | 正确答案 | 结果 |
|------|------|----------|----------|------|
| 1 | 三个修饰符区别？ | __global__内核函数，在GPU上使用... | __global__: GPU执行，CPU/GPU调用<br>__device__: GPU执行，仅GPU调用<br>__host__: CPU执行，仅CPU调用 | ✅ |
| 2 | 启动内核语法？ | addKernel<<<5,128>>>(d_a,d_b,d_c,n); | addKernel<<<5, 128>>>(d_a, d_b, d_c, n); | ✅ |
| 3 | 内核函数限制？ | 只能在GPU上执行，能被GPU和CPU调用 | 不能有返回值、不能递归、不能使用静态变量 | ❌ |

---

## 第四课：内存管理

### 知识点

#### 基本内存操作

```cpp
// 分配设备内存
cudaMalloc(void **ptr, size_t size);

// 拷贝数据
cudaMemcpy(void *dst, void *src, size_t size, cudaMemcpyKind kind);

// 释放设备内存
cudaFree(void *ptr);
```

#### cudaMemcpyKind 类型

| 类型 | 方向 |
|------|------|
| cudaMemcpyHostToDevice | 主机 → 设备 |
| cudaMemcpyDeviceToHost | 设备 → 主机 |

### 练习题 4

| 题号 | 问题 | 你的答案 | 正确答案 | 结果 |
|------|------|----------|----------|------|
| 1 | 分配 1000 个 float 设备内存？ | cudaMalloc(&d_data, size_t 1000); | cudaMalloc(&d_data, 1000 * sizeof(float)); | ⚠️ |
| 2 | cudaMemcpy 四个参数？ | void *dst, void *src, size_t size, cudaMemcpyKind kind | 目标地址、源地址、数据大小、传输方向 | ✅ |
| 3 | 设备拷贝到主机？ | cudaMemcpy(&h_data,&d_data，100*sizeof(100)) | cudaMemcpy(h_data, d_data, 100*sizeof(int), cudaMemcpyDeviceToHost); | ❌ |

### 常见错误

```cpp
// ❌ 错误写法
cudaMemcpy(&h_data, &d_data, 100*sizeof(100))

// ✅ 正确写法
cudaMemcpy(h_data, d_data, 100 * sizeof(int), cudaMemcpyDeviceToHost);
```

| 错误 | 正确 |
|------|------|
| `&h_data` | `h_data` |
| `&d_data` | `d_data` |
| `sizeof(100)` | `sizeof(int)` |
| 缺少第4参数 | `cudaMemcpyDeviceToHost` |

---

## 第五课：线程索引计算

### 知识点

#### 内置变量

| 变量 | 说明 |
|------|------|
| blockIdx | 当前 Block 在 Grid 中的索引 |
| threadIdx | 当前 Thread 在 Block 中的索引 |
| blockDim | Block 的维度 |
| gridDim | Grid 的维度 |

#### 一维索引计算

```cpp
int idx = blockIdx.x * blockDim.x + threadIdx.x;
```

### 练习题 5

| 题号 | 问题 | 你的答案 | 正确答案 | 结果 |
|------|------|----------|----------|------|
| 1 | 一维索引公式？ | idx=blockIdx.x * blockDim.x + threadIdx.x | int idx = blockIdx.x * blockDim.x + threadIdx.x; | ✅ |
| 2 | blockIdx=3, blockDim=128, threadIdx=50，全局索引？ | 3*128+50 = 434 | 3 × 128 + 50 = 434 | ✅ |
| 3 | 为什么需要边界检查？ | 防止内存访问越界 | 数据大小可能不是 blockSize 的整数倍 | ✅ |

**满分！** 🎉

---

## 第六课：并行计算模式

### 知识点

#### 向量加法

```cpp
__global__ void vectorAdd(float *a, float *b, float *c, int n) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx < n) {
        c[idx] = a[idx] + b[idx];
    }
}
```

#### 矩阵乘法（二维索引）

```cpp
__global__ void matrixMul(float *A, float *B, float *C, int width) {
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    
    if (row < width && col < width) {
        float sum = 0.0f;
        for (int k = 0; k < width; k++) {
            sum += A[row * width + k] * B[k * width + col];
        }
        C[row * width + col] = sum;
    }
}
```

#### 二维转一维索引

```cpp
int idx = row * width + col;
```

### 练习题 6

| 题号 | 问题 | 你的答案 | 正确答案 | 结果 |
|------|------|----------|----------|------|
| 1 | 向量加法每个线程做什么？ | 做加法工作 | 每个线程处理一个元素：c[idx] = a[idx] + b[idx] | ⚠️ |
| 2 | row 和 col 如何计算？ | 单独计算 | row = blockIdx.y * blockDim.y + threadIdx.y<br>col = blockIdx.x * blockDim.x + threadIdx.x | ❌ |
| 3 | 5×5 矩阵，元素(2,3)的一维索引？ | 2*3+3=9 | row * width + col = 2 * 5 + 3 = 13 | ❌ |

### 矩阵索引图解

```
列:  0   1   2   3   4
行0: [0] [1] [2] [3] [4]
行1: [5] [6] [7] [8] [9]
行2: [10][11][12][13][14]  ← (2,3) = 索引13
行3: [15][16][17][18][19]
行4: [20][21][22][23][24]

公式：idx = row * width + col = 2 * 5 + 3 = 13
```

---

## 第七课：同步与共享内存

### 知识点

#### 共享内存

```cpp
__shared__ float sharedData[256];  // Block 内所有线程共享
```

| 特性 | 说明 |
|------|------|
| 速度 | 比全局内存快约 **100 倍** |
| 大小 | 每个 Block 最多 48KB |
| 可见性 | 仅 Block 内线程可见 |

#### 同步函数

```cpp
__syncthreads();  // Block 内所有线程同步
```

### 练习题 7

| 题号 | 问题 | 你的答案 | 正确答案 | 结果 |
|------|------|----------|----------|------|
| 1 | 共享内存关键字？ | __shared__ | __shared__ | ✅ |
| 2 | 共享内存比全局内存快多少？ | 大约100倍 | 约 100 倍 | ✅ |
| 3 | __syncthreads() 作用？ | 将一个block内的所有线程同步 | Block 内所有线程同步 | ✅ |

**满分！** 🎉

---

## 第八课：性能优化

### 知识点

#### 内存合并

相邻线程访问相邻内存地址时，GPU 可以合并为一次内存访问。

```cpp
// ✅ 好的访问模式
int idx = blockIdx.x * blockDim.x + threadIdx.x;
data[idx] = value;

// ❌ 坏的访问模式
int idx = threadIdx.x * 100;
data[idx] = value;
```

#### Warp 和分支分歧

- **Warp**：GPU 执行的基本单位，包含 **32 个线程**
- **分支分歧**：同一个 Warp 内的线程执行不同分支时，会串行执行

### 练习题 8

| 题号 | 问题 | 你的答案 | 正确答案 | 结果 |
|------|------|----------|----------|------|
| 1 | 什么是内存合并？ | 相邻线程访问相邻内存时可以合并为一次访问 | 相邻线程访问相邻内存地址时，GPU 合并为一次访问 | ✅ |
| 2 | Warp 大小？ | 32 | 32 个线程 | ✅ |
| 3 | 为什么分支分歧影响性能？ | 分支分歧会导致一个Warp里面的线程串行执行，降低效率 | Warp 内线程执行不同分支时会串行执行 | ✅ |

**满分！** 🎉

---

## 学习总结

### 掌握的知识点 ✅

- [x] CUDA 基础概念
- [x] 线程层级结构（Grid-Block-Thread）
- [x] 内核函数修饰符
- [x] 线程索引计算
- [x] 共享内存和同步
- [x] 性能优化基础

### 需要加强的知识点 ⚠️

- [ ] 内存管理函数参数使用
- [ ] 矩阵二维转一维索引计算
- [ ] 内核函数限制条件

### 常见错误提醒

1. **拼写错误**：Compute、Architecture
2. **cudaMemcpy 参数**：不要加 `&`，需要第4个参数
3. **矩阵索引**：`idx = row * width + col`，不是 `row * col + col`

---

## 下一步建议

1. **复习第四课**：内存管理函数
2. **复习第六课**：矩阵索引计算
3. **动手实践**：运行 CUDA_Freshman 目录下的示例
4. **阅读文档**：CUDA C Programming Guide

---

学习日期：2026-05-07
