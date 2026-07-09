# 高级练习 1：CUDA 流与异步执行

## 学习目标

掌握 CUDA 流的使用，实现异步执行和并发操作。

---

## 题目 1：使用多个流并发执行内核

### 任务

创建 4 个 CUDA 流，每个流执行不同的内核，实现并发执行。

### 要求

1. 创建 4 个流
2. 每个流分配独立的设备内存
3. 每个流启动不同的内核（可以是相同的内核函数，处理不同数据）
4. 使用 CUDA 事件计时，比较单流执行和多流执行的时间差异
5. 打印每个流的执行时间

### 预期输出

```
单流执行时间: X.XXX ms
多流并发执行时间: X.XXX ms
加速比: X.XX
```

---

## 题目 2：重叠计算与数据传输

### 任务

使用流实现计算与数据传输的重叠。

### 要求

1. 创建 2 个流
2. Stream 1：拷贝数据块 A 到设备 → 处理数据块 A → 拷贝结果回主机
3. Stream 2：拷贝数据块 B 到设备 → 处理数据块 B → 拷贝结果回主机
4. 使用 cudaMemcpyAsync 实现异步传输
5. 比较重叠执行与顺序执行的时间

### 提示

```cpp
// 重叠模式
cudaMemcpyAsync(d_A, h_A, size, cudaMemcpyHostToDevice, stream1);
kernel<<<grid, block, 0, stream1>>>(d_A);

cudaMemcpyAsync(d_B, h_B, size, cudaMemcpyHostToDevice, stream2);
kernel<<<grid, block, 0, stream2>>>(d_B);

cudaMemcpyAsync(h_resultA, d_A, size, cudaMemcpyDeviceToHost, stream1);
cudaMemcpyAsync(h_resultB, d_B, size, cudaMemcpyDeviceToHost, stream2);
```

---

## 题目 3：流间依赖

### 任务

实现流间依赖，确保操作顺序正确。

### 要求

1. 创建 3 个流
2. Stream 1：准备数据
3. Stream 2：等待 Stream 1 完成后处理数据
4. Stream 3：等待 Stream 2 完成后拷贝结果
5. 使用 cudaEventRecord 和 cudaStreamWaitEvent 实现依赖

### 提示

```cpp
// Stream 1
kernel1<<<..., stream1>>>(data);
cudaEventRecord(event1, stream1);

// Stream 2 等待 Stream 1
cudaStreamWaitEvent(stream2, event1);
kernel2<<<..., stream2>>>(data);
cudaEventRecord(event2, stream2);

// Stream 3 等待 Stream 2
cudaStreamWaitEvent(stream3, event2);
cudaMemcpyAsync(..., stream3);
```

---

## 提交要求

完成所有题目后，将代码提交到 `streams.cu` 文件。

完成后告诉我"高级练习1完成"。