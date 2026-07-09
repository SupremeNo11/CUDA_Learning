# 练习 6：数组求和（归约）

## 题目描述

实现 CUDA 数组求和程序（使用并行归约）：

**输入**：
- 数组：[1, 2, 3, 4, 5, 6, 7, 8]

**输出**：
- 求和结果：36

## 要求

1. 创建内核函数 `reduceSum`
2. 使用共享内存进行归约
3. 使用并行归约算法（每次减半）
4. 使用 1 个 Block，8 个线程
5. 打印计算结果并验证正确性

## 提示

```cpp
__global__ void reduceSum(int *input, int *output, int n) {
    __shared__ int sdata[8];
    
    int tid = threadIdx.x;
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    
    // 1. 加载数据到共享内存
    sdata[tid] = (idx < n) ? input[idx] : 0;
    __syncthreads();
    
    // 2. 归约（每次减半）
    for (int s = blockDim.x / 2; s > 0; s >>= 1) {
        if (tid < s) {
            sdata[tid] += sdata[tid + s];
        }
        __syncthreads();
    }
    
    // 3. 线程0写入结果
    if (tid == 0) {
        *output = sdata[0];
    }
}
```

## 归约过程图解

```
初始: [1, 2, 3, 4, 5, 6, 7, 8]

s=4: [1+5, 2+6, 3+7, 4+8, 5, 6, 7, 8]
    = [6, 8, 10, 12, 5, 6, 7, 8]

s=2: [6+10, 8+12, 10, 12, 5, 6, 7, 8]
    = [16, 20, 10, 12, 5, 6, 7, 8]

s=1: [16+20, 20, 10, 12, 5, 6, 7, 8]
    = [36, 20, 10, 12, 5, 6, 7, 8]

结果: sdata[0] = 36
```

## 文件结构

```
06_reduce_sum/
├── README.md
├── REVIEW.md
├── reduce_sum.cu
├── CMakeLists.txt
└── requirements.txt
```

## 评分标准

| 项目 | 分值 |
|------|------|
| 归约算法正确性 | 35分 |
| 共享内存使用 | 25分 |
| 同步正确性 | 20分 |
| 结果验证 | 10分 |
| 代码风格 | 10分 |
