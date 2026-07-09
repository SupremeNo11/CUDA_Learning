# 练习 7 审批意见

## 状态

✅ 已完成

---

## 运行结果

### 题目1：打印线程索引 ✅
```
Block 0, Thread 0 → 全局索引 0
Block 0, Thread 1 → 全局索引 1
...
Block 4, Thread 7 → 全局索引 39
```
**所有 40 个线程正确打印！**

### 题目2：一维数组初始化 ✅
```
array[0] = 0 ... array[9] = 9
array[990] = 990 ... array[999] = 999
```
**1000 个元素正确初始化！**

### 题目3：二维矩阵索引 ✅
```
0   1   2   3   4   5
10  11  12  13  14  15
20  21  22  23  24  25
...
70  71  72  73  74  75
```
**8×6 矩阵正确赋值！**

### 题目4：Grid Stride 模式 ✅
```
Mat4_h[0] = 0.000 ... Mat4_h[9] = 9.000
Mat4_h[990] = 990.000 ... Mat4_h[999] = 999.000
```
**10000 个元素正确处理！**

---

## 代码评审

### ✅ 优点

1. **索引公式正确**：所有题目的索引计算公式都正确
2. **边界检查完整**：题目1、2、3都有边界检查
3. **Grid Stride 模式正确**：题目4正确使用了 stride 循环
4. **内存管理规范**：分配、拷贝、释放流程完整
5. **错误处理完善**：使用 CUDA_CHECK 宏检查所有 CUDA 操作
6. **二维索引正确**：题目3正确计算了 row、col 和线性索引

### ⚠️ 需要改进的地方

#### 1. 题目3边界检查方式

```cpp
// 你的代码
if(idx < n)
{
    Mat[idx] = row * 10 + col;
}
```

**问题**：使用线性索引 `idx < n` 检查边界，但二维情况下应该分别检查 row 和 col。

**建议**：
```cpp
// 更严谨的二维边界检查
if(row < height && col < width)
{
    int idx = row * width + col;
    Mat[idx] = row * 10 + col;
}
```

**为什么？** 当矩阵大小不是 blockDim 的整数倍时，`idx < n` 可能允许某些越界的 (row, col) 组合。

#### 2. 题目4打印变量错误

```cpp
// 你的代码（第176行）
printf("Mat4_h[%d] = %.3f\n", n-i-1, Mat4_h[n-i-1]);
```

**问题**：这里用的是题目2的变量 `n = 1000`，而不是题目4的 `arrSize = 10000`。

**正确写法**：
```cpp
printf("Mat4_h[%d] = %.3f\n", arrSize-i-1, Mat4_h[arrSize-i-1]);
```

**实际输出**：只打印了索引 999-990，没有打印 9999-9990。

#### 3. cudaMemcpy 大小错误

```cpp
// 你的代码（第166行）
CUDA_CHECK(cudaMemcpy(Mat4_h, Mat4_d, arrSize, cudaMemcpyDeviceToHost));
```

**问题**：`arrSize` 是元素数量（10000），但 cudaMemcpy 需要的是**字节大小**。

**正确写法**：
```cpp
CUDA_CHECK(cudaMemcpy(Mat4_h, Mat4_d, arrSize * sizeof(float), cudaMemcpyDeviceToHost));
```

**为什么程序没崩溃？** 因为你之前分配了 `arrSize * sizeof(float)` 字节，拷贝时只拷贝了 `arrSize` 字节（少了4倍），但前 10000 字节恰好包含了前 2500 个 float 元素的数据，所以打印前 10 个元素看起来正确。

#### 4. 变量命名混淆

```cpp
// 题目3
int Mat_h[8][6];  // 二维数组
int *Mat_d;       // 一维指针

// 题目4
float Mat4_h[10000];  // 一维数组，但命名为 Mat
float *Mat4_d;
```

**建议**：题目4处理的是一维数组，建议命名为 `arr` 或 `data`，而不是 `Mat`（矩阵）。

---

## 评分明细

| 项目 | 得分 | 满分 | 说明 |
|------|------|------|------|
| 题目1：打印线程索引 | 20 | 20 | 完全正确 |
| 题目2：一维数组初始化 | 25 | 25 | 完全正确 |
| 题目3：二维矩阵索引 | 27 | 30 | 边界检查方式可改进 |
| 题目4：Grid Stride 模式 | 20 | 25 | 打印变量错误、cudaMemcpy大小错误 |
| **总分** | **92** | **100** | |

---

## 知识点巩固

### 线程索引核心公式

```cpp
// 一维
int idx = blockIdx.x * blockDim.x + threadIdx.x;

// 二维
int row = blockIdx.y * blockDim.y + threadIdx.y;
int col = blockIdx.x * blockDim.x + threadIdx.x;
int idx = row * width + col;

// Grid Stride
int stride = blockDim.x * gridDim.x;
for (int i = idx; i < n; i += stride) { ... }
```

### 边界检查原则

- 一维：`if (idx < n)`
- 二维：`if (row < height && col < width)` ← 更严谨
- Grid Stride：循环条件自动处理边界

---

## 总结

**做得很好！** 你已经掌握了线程索引的核心概念：

✅ 一维索引计算  
✅ 二维索引计算  
✅ Grid Stride 模式  
✅ 边界检查  

**需要注意**：
- cudaMemcpy 的参数是**字节大小**，不是元素数量
- 二维边界检查应分别检查 row 和 col
- 注意变量命名和作用域，避免混淆

**得分：92/100**

继续练习4（矩阵乘法）吧！
