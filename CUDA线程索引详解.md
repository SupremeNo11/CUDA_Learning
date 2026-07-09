# CUDA 线程索引详解

## 一、为什么需要线程索引？

CUDA 是**大规模并行**计算模型。当你启动一个内核时，可能有成千上万个线程同时执行**同一段代码**。

**问题来了**：所有线程执行相同的代码，怎么让它们处理不同的数据？

**答案**：通过**线程索引**区分每个线程，让每个线程知道自己该处理哪个数据！

---

## 二、CUDA 的三层线程层次结构

```
┌─────────────────────────────────────────────────────────────┐
│                        Grid（网格）                          │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐          │
│  │ Block(0,0)  │  │ Block(1,0)  │  │ Block(2,0)  │   ...    │
│  │ ┌───┬───┬───┐│  │ ┌───┬───┬───┐│  │ ┌───┬───┬───┐│          │
│  │ │T0 │T1 │T2 ││  │ │T0 │T1 │T2 ││  │ │T0 │T1 │T2 ││          │
│  │ ├───┼───┼───┤│  │ ├───┼───┼───┤│  │ ├───┼───┼───┤│          │
│  │ │T3 │T4 │T5 ││  │ │T3 │T4 │T5 ││  │ │T3 │T4 │T5 ││          │
│  │ ├───┼───┼───┤│  │ ├───┼───┼───┤│  │ ├───┼───┼───┤│          │
│  │ │T6 │T7 │T8 ││  │ │T6 │T7 │T8 ││  │ │T6 │T7 │T8 ││          │
│  │ └───┴───┴───┘│  │ └───┴───┴───┘│  │ └───┴───┴───┘│          │
│  └─────────────┘  └─────────────┘  └─────────────┘          │
│                                                              │
│  ┌─────────────┐  ┌─────────────┐                           │
│  │ Block(0,1)  │  │ Block(1,1)  │   ...                     │
│  │    ...      │  │    ...      │                           │
│  └─────────────┘  └─────────────┘                           │
│         ...                                                  │
└─────────────────────────────────────────────────────────────┘
```

### 层次结构说明

| 层次 | 名称 | 说明 | 内置变量 |
|------|------|------|----------|
| 1 | Grid（网格） | 所有线程块的集合 | `gridDim` |
| 2 | Block（线程块） | 一组线程，可以协作 | `blockIdx`, `blockDim` |
| 3 | Thread（线程） | 最小执行单元 | `threadIdx` |

---

## 三、一维索引（最简单）

### 3.1 一维 Grid + 一维 Block

```
Grid: gridDim.x = 3 (3个Block)
Block: blockDim.x = 4 (每个Block有4个线程)

        Block 0        Block 1        Block 2
     ┌───┬───┬───┬───┐┌───┬───┬───┬───┐┌───┬───┬───┬───┐
     │ T0│ T1│ T2│ T3││ T0│ T1│ T2│ T3││ T0│ T1│ T2│ T3│
     └───┴───┴───┴───┘└───┴───┴───┴───┘└───┴───┴───┴───┘
全局索引:  0   1   2   3   4   5   6   7   8   9  10  11
```

### 索引计算公式

```cpp
int idx = blockIdx.x * blockDim.x + threadIdx.x;
```

### 详细推导

| Block | threadIdx.x | blockIdx.x | blockDim.x | 全局索引 idx |
|-------|-------------|------------|------------|--------------|
| Block 0 | 0 | 0 | 4 | 0 × 4 + 0 = **0** |
| Block 0 | 1 | 0 | 4 | 0 × 4 + 1 = **1** |
| Block 0 | 2 | 0 | 4 | 0 × 4 + 2 = **2** |
| Block 0 | 3 | 0 | 4 | 0 × 4 + 3 = **3** |
| Block 1 | 0 | 1 | 4 | 1 × 4 + 0 = **4** |
| Block 1 | 1 | 1 | 4 | 1 × 4 + 1 = **5** |
| ... | ... | ... | ... | ... |
| Block 2 | 3 | 2 | 4 | 2 × 4 + 3 = **11** |

### 代码示例

```cpp
__global__ void printIndex(int n)
{
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    
    if (idx < n)  // 边界检查
    {
        printf("blockIdx.x=%d, threadIdx.x=%d, 全局索引=%d\n",
               blockIdx.x, threadIdx.x, idx);
    }
}

// 启动：3个Block，每个Block 4个线程
printIndex<<<3, 4>>>(12);
```

**输出**：
```
blockIdx.x=0, threadIdx.x=0, 全局索引=0
blockIdx.x=0, threadIdx.x=1, 全局索引=1
blockIdx.x=0, threadIdx.x=2, 全局索引=2
blockIdx.x=0, threadIdx.x=3, 全局索引=3
blockIdx.x=1, threadIdx.x=0, 全局索引=4
...
blockIdx.x=2, threadIdx.x=3, 全局索引=11
```

---

## 四、二维索引（处理图像/矩阵）

### 4.1 二维 Grid + 二维 Block

```
Grid: gridDim = (3, 2)  → 3列 × 2行 = 6个Block
Block: blockDim = (2, 2) → 2列 × 2行 = 4个线程/Block

                    Grid
    ┌─────────┬─────────┬─────────┐
    │Block(0,0)│Block(1,0)│Block(2,0)│  ← blockIdx.y = 0
    ├─────────┼─────────┼─────────┤
    │Block(0,1)│Block(1,1)│Block(2,1)│  ← blockIdx.y = 1
    └─────────┴─────────┴─────────┘
         ↑         ↑         ↑
    blockIdx.x=0  1         2

每个Block内部：
    ┌───┬───┐
    │T0 │T1 │  ← threadIdx.y = 0
    ├───┼───┤
    │T2 │T3 │  ← threadIdx.y = 1
    └───┴───┘
      ↑   ↑
   threadIdx.x=0  1
```

### 二维索引计算公式

```cpp
// 行索引
int row = blockIdx.y * blockDim.y + threadIdx.y;

// 列索引
int col = blockIdx.x * blockDim.x + threadIdx.x;

// 一维数组中的线性索引（假设每行 width 个元素）
int idx = row * width + col;
```

### 图解：从二维到一维的映射

```
矩阵（4行 × 6列）：

     col: 0   1   2   3   4   5
row ┌───┬───┬───┬───┬───┬───┐
 0  │ 0 │ 1 │ 2 │ 3 │ 4 │ 5 │  ← row=0: idx = 0×6 + col
    ├───┼───┼───┼───┼───┼───┤
 1  │ 6 │ 7 │ 8 │ 9 │10 │11 │  ← row=1: idx = 1×6 + col
    ├───┼───┼───┼───┼───┼───┤
 2  │12 │13 │14 │15 │16 │17 │  ← row=2: idx = 2×6 + col
    ├───┼───┼───┼───┼───┼───┤
 3  │18 │19 │20 │21 │22 │23 │  ← row=3: idx = 3×6 + col
    └───┴───┴───┴───┴───┴───┘

公式：idx = row × width + col
```

### 代码示例：处理矩阵

```cpp
__global__ void matrixKernel(float *mat, int width, int height)
{
    // 计算当前线程处理的行列
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    
    // 边界检查
    if (col < width && row < height)
    {
        int idx = row * width + col;
        mat[idx] = row * 100 + col;  // 示例：赋值为 row*100 + col
    }
}

// 启动：处理 6×4 矩阵
dim3 blockDim(2, 2);  // 每个 Block 2×2 线程
dim3 gridDim(3, 2);   // 3×2 个 Block
matrixKernel<<<gridDim, blockDim>>>(mat, 6, 4);
```

---

## 五、三维索引（处理体积数据）

```cpp
int x = blockIdx.x * blockDim.x + threadIdx.x;
int y = blockIdx.y * blockDim.y + threadIdx.y;
int z = blockIdx.z * blockDim.z + threadIdx.z;

// 线性索引
int idx = z * (width * height) + y * width + x;
```

---

## 六、常见问题与陷阱

### 6.1 边界检查是必须的！

```cpp
// ❌ 错误：没有边界检查
int idx = blockIdx.x * blockDim.x + threadIdx.x;
array[idx] = 0;  // 可能越界！

// ✅ 正确：有边界检查
int idx = blockIdx.x * blockDim.x + threadIdx.x;
if (idx < n)  // 必须！
{
    array[idx] = 0;
}
```

**为什么需要边界检查？**

假设处理 100 个元素，启动 128 个线程：
```
数据: [0][1][2]...[98][99]  ← 只有 100 个有效位置
线程:  T0 T1 T2 ... T98 T99 T100 T101 ... T127
                                    ↑
                              这些线程会越界！
```

### 6.2 Block 大小的选择

**常见选择**：32, 64, 128, 256, 512

**为什么是 32 的倍数？**
- GPU 的执行单位是 **warp**（32 个线程）
- Block 大小是 32 的倍数，可以充分利用硬件

```cpp
// ✅ 好的选择
kernel<<<grid, 128>>>(...);  // 128 = 4 warps
kernel<<<grid, 256>>>(...);  // 256 = 8 warps

// ⚠️ 不推荐
kernel<<<grid, 100>>>(...);  // 不是 32 的倍数，浪费 warp
```

### 6.3 Grid 大小的计算

```cpp
// 计算需要多少个 Block
int blockSize = 256;
int numBlocks = (n + blockSize - 1) / blockSize;  // 向上取整

kernel<<<numBlocks, blockSize>>>(array, n);
```

**为什么 `(n + blockSize - 1) / blockSize`？**

```
n = 1000, blockSize = 256

普通除法：1000 / 256 = 3  ← 只能处理 768 个元素！
向上取整：(1000 + 256 - 1) / 256 = 1255 / 256 = 4  ← 能处理 1024 个元素

然后通过边界检查处理多余的 24 个线程
```

---

## 七、完整示例：打印所有线程信息

```cpp
#include <stdio.h>

__global__ void printThreadInfo()
{
    // 一维索引
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    
    printf("Block %d, Thread %d → 全局索引 %d\n",
           blockIdx.x, threadIdx.x, idx);
}

int main()
{
    printf("启动配置：3 个 Block，每个 Block 4 个线程\n\n");
    
    printThreadInfo<<<3, 4>>>();
    cudaDeviceSynchronize();
    
    return 0;
}
```

---

## 八、总结公式表

| 维度 | 索引计算公式 |
|------|-------------|
| 一维 | `idx = blockIdx.x * blockDim.x + threadIdx.x` |
| 二维-行 | `row = blockIdx.y * blockDim.y + threadIdx.y` |
| 二维-列 | `col = blockIdx.x * blockDim.x + threadIdx.x` |
| 二维-线性 | `idx = row * width + col` |
| 三维-x | `x = blockIdx.x * blockDim.x + threadIdx.x` |
| 三维-y | `y = blockIdx.y * blockDim.y + threadIdx.y` |
| 三维-z | `z = blockIdx.z * blockDim.z + threadIdx.z` |
| 三维-线性 | `idx = z * width * height + y * width + x` |

---

## 九、Grid Stride 模式

当线程数少于元素数时，每个线程需要处理多个元素：

```cpp
__global__ void kernel(float *array, int n)
{
    // 计算起始索引
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    
    // 计算步长（整个 Grid 的线程总数）
    int stride = blockDim.x * gridDim.x;
    
    // 循环处理多个元素
    for (int i = idx; i < n; i += stride)
    {
        array[i] = i;
    }
}
```

**优点**：
- 线程数可以少于元素数
- 自动处理边界，不需要额外的条件判断
- 更好的内存访问模式

---

## 十、内置变量速查表

| 变量 | 类型 | 说明 |
|------|------|------|
| `gridDim` | dim3 | Grid 的维度（Block 数量） |
| `blockIdx` | uint3 | 当前 Block 在 Grid 中的索引 |
| `blockDim` | dim3 | Block 的维度（线程数量） |
| `threadIdx` | uint3 | 当前线程在 Block 中的索引 |

### dim3 结构

```cpp
dim3 grid(3, 2, 1);  // 3列 × 2行 × 1层
// grid.x = 3
// grid.y = 2
// grid.z = 1

dim3 block(16, 16, 1);  // 16×16 线程
// blockDim.x = 16
// blockDim.y = 16
// blockDim.z = 1
```
