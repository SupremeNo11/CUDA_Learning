# 练习 5：矩阵乘法

## 题目描述

实现 CUDA 矩阵乘法程序：

**输入**：
- 矩阵 A (2×3)：
  ```
  [1, 2, 3]
  [4, 5, 6]
  ```
- 矩阵 B (3×2)：
  ```
  [7, 8]
  [9, 10]
  [11, 12]
  ```

**输出**：
- 矩阵 C = A × B (2×2)：
  ```
  [58, 64]
  [139, 154]
  ```

**计算过程**：
```
C[0][0] = 1×7 + 2×9 + 3×11 = 7 + 18 + 33 = 58
C[0][1] = 1×8 + 2×10 + 3×12 = 8 + 20 + 36 = 64
C[1][0] = 4×7 + 5×9 + 6×11 = 28 + 45 + 66 = 139
C[1][1] = 4×8 + 5×10 + 6×12 = 32 + 50 + 72 = 154
```

## 要求

1. 创建内核函数 `matrixMul`
2. 使用二维 Block 和 Grid
3. 每个线程计算结果矩阵的一个元素
4. 打印矩阵结果并验证正确性

## 提示

```cpp
__global__ void matrixMul(float *a, float *b, float *c, 
                          int M, int N, int K) {
    // M: A的行数
    // N: B的列数  
    // K: A的列数 = B的行数
    
    int row = blockIdx.y * blockDim.y + threadIdx.y;
    int col = blockIdx.x * blockDim.x + threadIdx.x;
    
    if (row < M && col < N) {
        float sum = 0.0f;
        for (int k = 0; k < K; k++) {
            sum += a[row * K + k] * b[k * N + col];
        }
        c[row * N + col] = sum;
    }
}
```

## 文件结构

```
05_matrix_mul/
├── README.md
├── REVIEW.md
├── matrix_mul.cu
├── CMakeLists.txt
└── requirements.txt
```

## 评分标准

| 项目 | 分值 |
|------|------|
| 矩阵乘法算法正确性 | 35分 |
| 二维索引计算 | 25分 |
| 内存管理正确性 | 15分 |
| 边界检查 | 10分 |
| 结果验证 | 15分 |
