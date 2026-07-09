# 练习 4：矩阵加法

## 题目描述

实现 CUDA 矩阵加法程序：

**输入**：
- 矩阵 A (3×3)：
  ```
  [1, 2, 3]
  [4, 5, 6]
  [7, 8, 9]
  ```
- 矩阵 B (3×3)：
  ```
  [10, 20, 30]
  [40, 50, 60]
  [70, 80, 90]
  ```

**输出**：
- 矩阵 C = A + B：
  ```
  [11, 22, 33]
  [44, 55, 66]
  [77, 88, 99]
  ```

## 要求

1. 创建内核函数 `matrixAdd`
2. 使用二维 Block 和 Grid
3. 每个线程处理一个矩阵元素
4. 打印矩阵结果并验证正确性

## 提示

```cpp
__global__ void matrixAdd(float *a, float *b, float *c, int width, int height) {
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    
    if (row < height && col < width) {
        int idx = row * width + col;
        c[idx] = a[idx] + b[idx];
    }
}
```

## 文件结构

```
04_matrix_add/
├── README.md
├── REVIEW.md
├── matrix_add.cu
├── CMakeLists.txt
└── requirements.txt
```

## 评分标准

| 项目 | 分值 |
|------|------|
| 二维索引计算 | 30分 |
| 内存管理正确性 | 25分 |
| 边界检查 | 15分 |
| 结果验证 | 15分 |
| 代码风格 | 15分 |
