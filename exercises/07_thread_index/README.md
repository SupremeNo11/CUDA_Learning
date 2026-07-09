# 练习 7：线程索引计算

## 学习目标

通过本练习，你将掌握：
- CUDA 线程层次结构（Grid → Block → Thread）
- 一维索引计算公式
- 二维索引计算公式
- 边界检查的重要性
- Grid 和 Block 大小的选择

---

## 题目 1：打印线程索引（基础）

### 任务

编写一个 CUDA 程序，启动 5 个 Block，每个 Block 有 8 个线程。每个线程打印自己的：
- `blockIdx.x`
- `threadIdx.x`
- 计算得到的全局索引

### 预期输出示例

```
启动配置：5 个 Block，每个 Block 8 个线程
总共 40 个线程

Block 0, Thread 0 → 全局索引 0
Block 0, Thread 1 → 全局索引 1
...
Block 4, Thread 7 → 全局索引 39
```

### 要求

1. 使用 `printf` 在内核中打印
2. 在 `main` 函数中调用 `cudaDeviceSynchronize()` 等待所有线程完成
3. 输出顺序可能不固定（因为线程并行执行），但所有 40 个线程都应该打印

---

## 题目 2：一维数组初始化

### 任务

编写一个 CUDA 程序，初始化一个包含 1000 个元素的数组，使得 `array[i] = i`。

### 要求

1. 使用 `blockDim.x = 256`
2. 自动计算需要的 Block 数量（向上取整）
3. 在内核中进行边界检查
4. 打印前 10 个和后 10 个元素验证结果

### 提示

```cpp
// 计算 Block 数量（向上取整）
int blockSize = 256;
int numBlocks = (n + blockSize - 1) / blockSize;
```

### 预期输出

```
前 10 个元素: 0 1 2 3 4 5 6 7 8 9
后 10 个元素: 990 991 992 993 994 995 996 997 998 999
```

---

## 题目 3：二维矩阵索引

### 任务

编写一个 CUDA 程序，处理一个 8×6 的矩阵（8 行 6 列），将每个元素赋值为 `row * 10 + col`。

### 要求

1. 使用二维 Grid 和二维 Block
2. Block 大小：`dim3 blockDim(2, 2)`
3. 计算 Grid 大小
4. 打印整个矩阵验证结果

### 提示

```cpp
// 二维索引计算
int row = blockIdx.y * blockDim.y + threadIdx.y;
int col = blockIdx.x * blockDim.x + threadIdx.x;

// 线性索引
int idx = row * width + col;
```

### 预期输出

```
矩阵内容（8行 × 6列）：
  0  1  2  3  4  5
 10 11 12 13 14 15
 20 21 22 23 24 25
 30 31 32 33 34 35
 40 41 42 43 44 45
 50 51 52 53 54 55
 60 61 62 63 64 65
 70 71 72 73 74 75
```

---

## 题目 4：索引计算挑战

### 任务

编写一个 CUDA 程序，实现以下功能：

1. 创建一个包含 10000 个元素的数组
2. 使用 2 个 Block，每个 Block 256 个线程
3. 每个线程处理多个元素（循环处理）

### 要求

1. 总共只有 512 个线程，但要处理 10000 个元素
2. 每个线程需要循环处理多个元素
3. 使用 **grid stride** 模式

### 提示：Grid Stride 模式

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

### 预期输出

```
数组大小: 10000
线程总数: 512
每个线程平均处理: 19.5 个元素

验证: array[0] = 0
验证: array[5000] = 5000
验证: array[9999] = 9999
```

---

## 提交要求

完成所有 4 个题目后，将代码提交到以下文件：
- `thread_index.cu` - 包含所有题目的代码（用注释分隔）
- `CMakeLists.txt` - 构建配置

完成后告诉我"练习7完成"，我会进行审批。

---

## 参考资料

### 内置变量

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
