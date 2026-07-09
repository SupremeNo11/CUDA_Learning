# CUDA 高级编程教程

基于 NVIDIA 官方 CUDA Programming Guide v13.2

---

## 目录

### 第一部分：异步执行与流（Streams & Events）

1. [CUDA 流基础](#第一课-cuda-流基础)
2. [CUDA 事件与计时](#第二课-cuda-事件与计时)
3. [流同步与依赖](#第三课-流同步与依赖)
4. [CUDA Graphs 入门](#第四课-cuda-graphs-入门)

### 第二部分：性能优化

5. [内存访问优化](#第五课-内存访问优化)
6. [共享内存优化](#第六课-共享内存优化)
7. [Warp 级编程](#第七课-warp-级编程)
8. [Occupancy 优化](#第八课-occupancy-优化)

### 第三部分：高级内核编程

9. [线程作用域与原子操作](#第九课-线程作用域与原子操作)
10. [异步屏障（Asynchronous Barriers）](#第十课-异步屏障)
11. [协作组（Cooperative Groups）](#第十一课-协作组)
12. [动态并行](#第十二课-动态并行)

### 第四部分：统一内存与多 GPU

13. [统一内存（Unified Memory）](#第十三课-统一内存)
14. [多 GPU 编程](#第十四课-多-gpu-编程)
15. [流有序内存分配器](#第十五课-流有序内存分配器)

---

## 第一课：CUDA 流基础

### 1.1 什么是异步执行？

CUDA 允许以下操作并发执行：
- 主机（CPU）计算
- 设备（GPU）计算
- 主机到设备的内存传输
- 设备到主机的内存传输
- 设备内的内存传输
- 多设备间的内存传输

```
┌─────────────────────────────────────────────────────────────┐
│                        时间线                                 │
├─────────────────────────────────────────────────────────────┤
│ CPU:  ──[启动内核1]──[启动内核2]──[做其他工作]──[同步]──      │
│                          ↓         ↓                         │
│ GPU:  ──────────[执行内核1]──[执行内核2]─────────────         │
│                                                             │
│ 数据传输: ────────[H2D传输]───────────────────               │
└─────────────────────────────────────────────────────────────┘
```

### 1.2 CUDA 流的概念

**CUDA 流（Stream）** 是一个操作队列，按照先进先出（FIFO）顺序执行：

```
Stream 1: [内核A] → [内存拷贝B] → [内核C] → ...
Stream 2: [内核D] → [内存拷贝E] → ...
Stream 3: [内核F] → ...

不同流之间的操作可以并发执行！
```

### 1.3 创建和使用流

```cpp
#include <cuda_runtime.h>

int main()
{
    // 创建流
    cudaStream_t stream1, stream2;
    cudaStreamCreate(&stream1);
    cudaStreamCreate(&stream2);
    
    // 分配内存
    float *d_data1, *d_data2;
    cudaMalloc(&d_data1, 1024 * sizeof(float));
    cudaMalloc(&d_data2, 1024 * sizeof(float));
    
    // 在不同流中启动内核
    // 第四个参数是流
    kernel1<<<grid, block, 0, stream1>>>(d_data1);
    kernel2<<<grid, block, 0, stream2>>>(d_data2);
    
    // 异步内存拷贝
    float *h_data = (float*)malloc(1024 * sizeof(float));
    cudaMemcpyAsync(d_data1, h_data, 1024 * sizeof(float), 
                    cudaMemcpyHostToDevice, stream1);
    
    // 同步流
    cudaStreamSynchronize(stream1);
    cudaStreamSynchronize(stream2);
    
    // 销毁流
    cudaStreamDestroy(stream1);
    cudaStreamDestroy(stream2);
    
    cudaFree(d_data1);
    cudaFree(d_data2);
    free(h_data);
    
    return 0;
}
```

### 1.4 默认流 vs 显式流

```cpp
// 默认流（NULL stream / stream 0）
kernel<<<grid, block>>>(...);  // 使用默认流

// 显式流
cudaStream_t stream;
cudaStreamCreate(&stream);
kernel<<<grid, block, 0, stream>>>(...);  // 使用显式流
```

**重要**：默认流会阻塞其他流！建议使用显式流以获得并发。

### 1.5 阻塞流 vs 非阻塞流

```cpp
// 阻塞流（默认）- 会与默认流同步
cudaStream_t blockingStream;
cudaStreamCreate(&blockingStream);

// 非阻塞流 - 不会与默认流同步
cudaStream_t nonBlockingStream;
cudaStreamCreateWithFlags(&nonBlockingStream, cudaStreamNonBlocking);
```

### 1.6 流优先级

```cpp
int minPriority, maxPriority;
cudaDeviceGetStreamPriorityRange(&minPriority, &maxPriority);

// 创建高优先级流
cudaStream_t highPriorityStream;
cudaStreamCreateWithPriority(&highPriorityStream, 
                              cudaStreamNonBlocking, 
                              maxPriority);  // 数值越大优先级越高
```

---

## 第二课：CUDA 事件与计时

### 2.1 事件的概念

**CUDA 事件（Event）** 是流中的标记点，用于：
- 精确计时
- 流间同步
- 检查操作完成状态

```
Stream: [内核A] → [事件1] → [内核B] → [事件2] → ...
                      ↑                    ↑
                  记录时间戳          记录时间戳
```

### 2.2 创建和使用事件

```cpp
cudaEvent_t start, stop;
cudaEventCreate(&start);
cudaEventCreate(&stop);

cudaStream_t stream;
cudaStreamCreate(&stream);

// 记录开始事件
cudaEventRecord(start, stream);

// 启动内核
kernel<<<grid, block, 0, stream>>>(...);

// 记录结束事件
cudaEventRecord(stop, stream);

// 等待事件完成
cudaEventSynchronize(stop);

// 计算耗时
float elapsedTime;
cudaEventElapsedTime(&elapsedTime, start, stop);
printf("内核执行时间: %.3f ms\n", elapsedTime);

// 清理
cudaEventDestroy(start);
cudaEventDestroy(stop);
cudaStreamDestroy(stream);
```

### 2.3 事件同步

```cpp
cudaEvent_t event;
cudaEventCreate(&event);

cudaStream_t stream1, stream2;
cudaStreamCreate(&stream1);
cudaStreamCreate(&stream2);

// 在 stream1 中记录事件
kernel1<<<grid, block, 0, stream1>>>(...);
cudaEventRecord(event, stream1);

// stream2 等待事件完成
cudaStreamWaitEvent(stream2, event);
kernel2<<<grid, block, 0, stream2>>>(...);  // 在 kernel1 完成后执行
```

### 2.4 非阻塞检查事件状态

```cpp
cudaEvent_t event;
cudaEventCreate(&event);
cudaEventRecord(event, stream);

// 非阻塞检查
cudaError_t status = cudaEventQuery(event);
if (status == cudaSuccess) {
    printf("事件已完成\n");
} else if (status == cudaErrorNotReady) {
    printf("事件未完成\n");
}
```

---

## 第三课：流同步与依赖

### 3.1 同步方式总结

| 函数 | 作用 | 阻塞？ |
|------|------|--------|
| `cudaDeviceSynchronize()` | 等待所有流完成 | 是 |
| `cudaStreamSynchronize(stream)` | 等待指定流完成 | 是 |
| `cudaEventSynchronize(event)` | 等待事件完成 | 是 |
| `cudaStreamQuery(stream)` | 检查流是否完成 | 否 |
| `cudaEventQuery(event)` | 检查事件是否完成 | 否 |
| `cudaStreamWaitEvent(stream, event)` | 流等待事件 | 否（流级） |

### 3.2 流间依赖

```cpp
cudaStream_t stream1, stream2, stream3;
cudaStreamCreate(&stream1);
cudaStreamCreate(&stream2);
cudaStreamCreate(&stream3);

cudaEvent_t event1, event2;
cudaEventCreate(&event1);
cudaEventCreate(&event2);

// Stream 1: 数据准备
cudaMemcpyAsync(d_data, h_data, size, cudaMemcpyHostToDevice, stream1);
kernel1<<<grid, block, 0, stream1>>>(d_data);
cudaEventRecord(event1, stream1);

// Stream 2: 等待 stream1 完成后处理
cudaStreamWaitEvent(stream2, event1);
kernel2<<<grid, block, 0, stream2>>>(d_data);
cudaEventRecord(event2, stream2);

// Stream 3: 等待 stream2 完成后拷贝结果
cudaStreamWaitEvent(stream3, event2);
cudaMemcpyAsync(h_result, d_data, size, cudaMemcpyDeviceToHost, stream3);

// 等待最终结果
cudaStreamSynchronize(stream3);
```

### 3.3 回调函数

```cpp
void CUDART_CB myCallback(cudaStream_t stream, cudaError_t status, void *userData)
{
    printf("回调触发: %s\n", (char*)userData);
}

int main()
{
    cudaStream_t stream;
    cudaStreamCreate(&stream);
    
    kernel<<<grid, block, 0, stream>>>(...);
    
    // 添加回调
    char* message = "内核完成！";
    cudaStreamAddCallback(stream, myCallback, message, 0);
    
    cudaStreamSynchronize(stream);
    cudaStreamDestroy(stream);
    
    return 0;
}
```

---

## 第四课：CUDA Graphs 入门

### 4.1 为什么需要 CUDA Graphs？

传统方式的问题：
```cpp
// 每次循环都要：
// 1. CPU 调用 API
// 2. 驱动验证参数
// 3. 提交到 GPU
for (int i = 0; i < 10000; i++) {
    cudaMemcpyAsync(..., stream);
    kernel<<<..., stream>>>(...);
    cudaMemcpyAsync(..., stream);
}
// CPU 开销大！
```

CUDA Graphs 解决方案：
```cpp
// 1. 定义图（只做一次）
// 2. 实例化图（只做一次）
// 3. 执行图（重复执行，CPU 开销最小）
for (int i = 0; i < 10000; i++) {
    cudaGraphLaunch(graphExec, stream);
}
```

### 4.2 使用流捕获创建图

```cpp
cudaGraph_t graph;
cudaGraphExec_t graphExec;
cudaStream_t stream;

cudaStreamCreate(&stream);

// 开始捕获
cudaStreamBeginCapture(stream, cudaStreamCaptureModeGlobal);

// 定义工作流
cudaMemcpyAsync(d_in, h_in, size, cudaMemcpyHostToDevice, stream);
kernel<<<grid, block, 0, stream>>>(d_in, d_out);
cudaMemcpyAsync(h_out, d_out, size, cudaMemcpyDeviceToHost, stream);

// 结束捕获
cudaStreamEndCapture(stream, &graph);

// 实例化图
cudaGraphInstantiate(&graphExec, graph, NULL, NULL, 0);

// 执行图（可重复执行）
for (int i = 0; i < 100; i++) {
    cudaGraphLaunch(graphExec, stream);
}
cudaStreamSynchronize(stream);

// 清理
cudaGraphExecDestroy(graphExec);
cudaGraphDestroy(graph);
cudaStreamDestroy(stream);
```

### 4.3 图的优势

| 特性 | 传统方式 | CUDA Graphs |
|------|----------|-------------|
| CPU 开销 | 高（每次调用） | 低（一次设置） |
| 延迟 | 较高 | 最小化 |
| 适用场景 | 动态工作流 | 固定工作流重复执行 |
| 灵活性 | 高 | 较低 |

---

## 第五课：内存访问优化

### 5.1 全局内存访问模式

**合并访问（Coalesced Access）**：相邻线程访问相邻内存地址

```cpp
// ✅ 合并访问 - 高效
// 线程 0 访问 addr[0], 线程 1 访问 addr[1], ...
int idx = blockIdx.x * blockDim.x + threadIdx.x;
data[idx] = value;

// ❌ 跨步访问 - 低效
// 线程 0 访问 addr[0], 线程 1 访问 addr[2], ...
data[idx * 2] = value;

// ❌ 随机访问 - 最低效
data[random_index] = value;
```

### 5.2 内存事务

```
GPU 内存读取以 32/128 字节为单位：

情况1：合并访问
线程 0-31 访问地址 0-127
→ 1 次内存事务，128 字节全部利用

情况2：跨步访问
线程 0-31 访问地址 0, 4, 8, 12, ...
→ 多次内存事务，带宽浪费

情况3：随机访问
线程访问不连续地址
→ 最多次内存事务，性能最差
```

### 5.3 共享内存缓存

```cpp
// 使用共享内存优化矩阵乘法
#define TILE_SIZE 16

__global__ void matrixMulShared(float *A, float *B, float *C, int N)
{
    __shared__ float sA[TILE_SIZE][TILE_SIZE];
    __shared__ float sB[TILE_SIZE][TILE_SIZE];
    
    int row = blockIdx.y * TILE_SIZE + threadIdx.y;
    int col = blockIdx.x * TILE_SIZE + threadIdx.x;
    int tx = threadIdx.x, ty = threadIdx.y;
    
    float sum = 0.0f;
    
    // 分块处理
    for (int t = 0; t < N / TILE_SIZE; t++) {
        // 加载到共享内存（合并访问）
        sA[ty][tx] = A[row * N + t * TILE_SIZE + tx];
        sB[ty][tx] = B[(t * TILE_SIZE + ty) * N + col];
        __syncthreads();
        
        // 从共享内存计算
        for (int k = 0; k < TILE_SIZE; k++) {
            sum += sA[ty][k] * sB[k][tx];
        }
        __syncthreads();
    }
    
    C[row * N + col] = sum;
}
```

---

## 第六课：共享内存优化

### 6.1 共享内存特点

| 特性 | 共享内存 | 全局内存 |
|------|----------|----------|
| 位置 | 片上（SM 内） | DRAM |
| 延迟 | ~1-2 周期 | ~400-600 周期 |
| 带宽 | 极高 | 较低 |
| 容量 | 48KB-164KB | GB 级别 |
| 可见性 | 同一 Block | 全局 |

### 6.2 Bank 冲突

共享内存分为 32 个 bank，每个 bank 宽度为 4 字节：

```
Bank:  0   1   2   3  ...  31
       ↓   ↓   ↓   ↓       ↓
地址: [0] [1] [2] [3] ... [31]
      [32][33][34][35] ... [63]
      ...

同一 warp 访问同一 bank 的不同地址 → Bank 冲突！
```

```cpp
// ❌ Bank 冲突
__shared__ float data[256];
// 线程 i 访问 data[i * 32] → 所有线程访问 bank 0

// ✅ 无冲突
__shared__ float data[256];
// 线程 i 访问 data[i] → 每个线程访问不同 bank
```

### 6.3 避免 Bank 冲突

```cpp
// 方法1：填充
#define BANK_OFFSET 1
__shared__ float data[256 + BANK_OFFSET];  // 添加填充
// 线程 i 访问 data[i * 33] → 分散到不同 bank

// 方法2：交错访问模式
// 重新组织数据布局
```

---

## 第七课：Warp 级编程

### 7.1 Warp 概念

- **Warp**：32 个线程的执行单元
- 同一 Warp 的线程执行相同指令（SIMT）
- Warp 分歧会导致性能下降

### 7.2 Warp 级原语

```cpp
#include <cuda_runtime.h>

__global__ void warpOperations(int *data)
{
    int laneId = threadIdx.x & 31;  // 0-31
    int value = data[threadIdx.x];
    
    // Warp 级洗牌操作（不需要共享内存）
    
    // 1. 广播：从 lane 0 获取值
    int broadcast = __shfl_sync(0xffffffff, value, 0);
    
    // 2. 归约求和
    for (int offset = 16; offset > 0; offset /= 2) {
        value += __shfl_down_sync(0xffffffff, value, offset);
    }
    // 现在 lane 0 包含整个 warp 的和
    
    // 3. 前缀和
    int prefixSum = value;
    for (int offset = 1; offset < 32; offset *= 2) {
        int n = __shfl_up_sync(0xffffffff, prefixSum, offset);
        if (laneId >= offset) prefixSum += n;
    }
    
    // 4. Warp 级投票
    int allPositive = __all_sync(0xffffffff, value > 0);
    int anyPositive = __any_sync(0xffffffff, value > 0);
    unsigned ballot = __ballot_sync(0xffffffff, value > 0);
}
```

### 7.3 Warp 同步

```cpp
__global__ void warpSync()
{
    // 显式同步 warp
    __syncwarp();
    
    // 带掩码的同步
    unsigned mask = 0xffffffff;  // 所有 32 个线程
    __syncwarp(mask);
}
```

---

## 第八课：Occupancy 优化

### 8.1 什么是 Occupancy？

**Occupancy** = 活跃 Warp 数 / 最大 Warp 数

高 Occupancy 不一定意味着高性能，但低 Occupancy 通常会限制性能。

### 8.2 影响 Occupancy 的因素

```cpp
// 每个 Block 使用的资源
- 寄存器数量
- 共享内存大小
- 线程数量

// 硬件限制（因 GPU 而异）
- 每个 SM 最大 Warp 数
- 每个 SM 最大 Block 数
- 每个 SM 最大线程数
- 每个 SM 最大寄存器数
- 每个 SM 最大共享内存
```

### 8.3 计算 Occupancy

```cpp
cudaDeviceProp prop;
cudaGetDeviceProperties(&prop, 0);

int blockSize = 256;
int numThreadsPerBlock = blockSize;
int numBlocksPerSM;
int numRegistersPerThread = 32;  // 估计值
int sharedMemPerBlock = 0;       // 字节

cudaOccupancyMaxActiveBlocksPerMultiprocessor(
    &numBlocksPerSM, kernel, blockSize, sharedMemPerBlock);

int occupancy = (numBlocksPerSM * numThreadsPerBlock) / 
                (prop.maxThreadsPerMultiProcessor);

printf("Occupancy: %d%%\n", occupancy * 100);
```

### 8.4 优化策略

1. **选择合适的 Block 大小**：通常是 128、256 或 512
2. **减少寄存器使用**：避免过多局部变量
3. **合理使用共享内存**：不要超过限制
4. **使用 CUDA Occupancy Calculator**：可视化工具

---

## 第九课：线程作用域与原子操作

### 9.1 线程作用域

```cpp
// CUDA 线程作用域层次
cuda::thread_scope_thread  // 单个线程
cuda::thread_scope_block   // 同一 Block 内
cuda::thread_scope_device  // 同一设备内
cuda::thread_scope_system  // 整个系统（CPU + GPU）
```

### 9.2 作用域原子操作

```cpp
#include <cuda/atomic>

__global__ void scopedAtomics()
{
    // Block 作用域原子操作
    __shared__ cuda::atomic<int, cuda::thread_scope_block> counter;
    
    if (threadIdx.x == 0) {
        counter.store(0, cuda::memory_order_relaxed);
    }
    __syncthreads();
    
    // 原子递增
    int old = counter.fetch_add(1, cuda::memory_order_relaxed);
}
```

### 9.3 内存顺序

```cpp
// 内存顺序选项
cuda::memory_order_relaxed   // 仅保证原子性
cuda::memory_order_acquire   // 读操作，防止后续操作重排到前面
cuda::memory_order_release   // 写操作，防止前面操作重排到后面
cuda::memory_order_acq_rel   // 读写操作
cuda::memory_order_seq_cst   // 顺序一致性（最强）
```

---

## 第十课：异步屏障

### 10.1 传统同步 vs 异步屏障

```cpp
// 传统同步
__syncthreads();  // 所有线程阻塞等待

// 异步屏障
cuda::barrier<cuda::thread_scope_block> bar;
auto token = bar.arrive();  // 到达（不阻塞）
// ... 做其他工作 ...
bar.wait(std::move(token)); // 等待（阻塞）
```

### 10.2 使用异步屏障

```cpp
#include <cuda/barrier>

__global__ void asyncBarrier(float *data, int n)
{
    __shared__ cuda::barrier<cuda::thread_scope_block> bar;
    
    if (threadIdx.x == 0) {
        init(&bar, blockDim.x);  // 初始化屏障
    }
    __syncthreads();
    
    for (int i = 0; i < n; i++) {
        // 阶段1：计算
        data[threadIdx.x] = compute(data[threadIdx.x]);
        
        // 到达屏障
        auto token = bar.arrive();
        
        // 可以在这里做不依赖其他线程的工作
        
        // 等待所有线程到达
        bar.wait(std::move(token));
        
        // 阶段2：使用其他线程的结果
    }
}
```

---

## 第十一课：协作组

### 11.1 协作组概述

```cpp
#include <cooperative_groups.h>
namespace cg = cooperative_groups;

__global__ void cooperativeGroups()
{
    // 获取当前线程组
    cg::thread_block block = cg::this_thread_block();
    cg::thread_block_tile<32> warp = cg::tiled_partition<32>(block);
    cg::thread_block_tile<8> warp8 = cg::tiled_partition<8>(block);
    
    // 同步
    block.sync();   // Block 级同步
    warp.sync();    // Warp 级同步
    
    // 获取信息
    int block_size = block.size();
    int thread_rank = block.thread_rank();
}
```

### 11.2 Warp 级操作

```cpp
__global__ void warpReduce(float *data, int n)
{
    cg::thread_block block = cg::this_thread_block();
    cg::thread_block_tile<32> warp = cg::tiled_partition<32>(block);
    
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    float value = (idx < n) ? data[idx] : 0.0f;
    
    // Warp 级归约
    value = cg::reduce(warp, value, cg::plus<float>());
    
    if (warp.thread_rank() == 0) {
        data[blockIdx.x] = value;
    }
}
```

---

## 第十二课：动态并行

### 12.1 概述

**动态并行** 允许内核在 GPU 上启动新内核，无需返回 CPU。

```cpp
__global__ void parentKernel(int *data, int n)
{
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    
    if (idx == 0) {
        // 从 GPU 启动子内核
        childKernel<<<n, 1>>>(data);
        
        // 等待子内核完成
        cudaDeviceSynchronize();
    }
}

__global__ void childKernel(int *data)
{
    int idx = blockIdx.x * threadIdx.x;
    data[idx] *= 2;
}
```

### 12.2 注意事项

- 需要编译选项：`-rdc=true`
- 有额外的内存和启动开销
- 适用于递归算法和动态工作负载

---

## 第十三课：统一内存

### 13.1 概述

**统一内存（Unified Memory）** 创建一个 CPU 和 GPU 共享的内存池：

```cpp
// 传统方式
float *h_data = (float*)malloc(size);
float *d_data;
cudaMalloc(&d_data, size);
cudaMemcpy(d_data, h_data, size, cudaMemcpyHostToDevice);
// ... 使用 d_data ...
cudaMemcpy(h_data, d_data, size, cudaMemcpyDeviceToHost);

// 统一内存方式
float *data;
cudaMallocManaged(&data, size);
// CPU 和 GPU 都可以直接访问 data
```

### 13.2 自动迁移

```cpp
float *data;
cudaMallocManaged(&data, N * sizeof(float));

// CPU 初始化
for (int i = 0; i < N; i++) {
    data[i] = i;  // CPU 访问，数据在 CPU 内存
}

// GPU 处理
kernel<<<grid, block>>>(data);  // 数据自动迁移到 GPU
cudaDeviceSynchronize();

// CPU 使用结果
printf("%f\n", data[0]);  // 数据自动迁移回 CPU
```

### 13.3 性能提示

```cpp
// 提示数据将主要由 GPU 使用
cudaMemAdvise(data, size, cudaMemAdviseSetPreferredLocation, 0);

// 预取数据到 GPU
cudaMemPrefetchAsync(data, size, 0);

// 预取数据到 CPU
cudaMemPrefetchAsync(data, size, cudaCpuDeviceId);
```

---

## 第十四课：多 GPU 编程

### 14.1 设备选择

```cpp
int deviceCount;
cudaGetDeviceCount(&deviceCount);

for (int i = 0; i < deviceCount; i++) {
    cudaDeviceProp prop;
    cudaGetDeviceProperties(&prop, i);
    printf("Device %d: %s\n", i, prop.name);
}

// 选择设备
cudaSetDevice(0);
```

### 14.2 多 GPU 并行

```cpp
// 在不同 GPU 上执行不同任务
cudaSetDevice(0);
kernel<<<grid, block>>>(d_data0);

cudaSetDevice(1);
kernel<<<grid, block>>>(d_data1);

// 等待所有设备完成
cudaSetDevice(0);
cudaDeviceSynchronize();
cudaSetDevice(1);
cudaDeviceSynchronize();
```

### 14.3 P2P 通信

```cpp
int canAccess;
cudaDeviceCanAccessPeer(&canAccess, 0, 1);

if (canAccess) {
    cudaSetDevice(0);
    cudaDeviceEnablePeerAccess(1, 0);
    
    // GPU 0 可以直接访问 GPU 1 的内存
    cudaMemcpy(d_data0, d_data1, size, cudaMemcpyDeviceToDevice);
}
```

---

## 第十五课：流有序内存分配器

### 15.1 传统分配的问题

```cpp
// 传统方式：cudaMalloc 是同步的
cudaMalloc(&ptr, size);  // 阻塞 CPU
kernel<<<..., stream>>>(ptr);
cudaFree(ptr);  // 阻塞 CPU
```

### 15.2 流有序分配

```cpp
cudaStream_t stream;
cudaStreamCreate(&stream);

// 异步分配
void *ptr;
cudaMallocAsync(&ptr, size, stream);

// 使用内存
kernel<<<grid, block, 0, stream>>>(ptr);

// 异步释放
cudaFreeAsync(ptr, stream);

// 同步
cudaStreamSynchronize(stream);
```

### 15.3 内存池

```cpp
cudaMemPool_t pool;
cudaMemPoolCreate(&pool, &props);

// 使用内存池分配
cudaMallocFromPoolAsync(&ptr, size, pool, stream);

// 释放回内存池（可重用）
cudaFreeAsync(ptr, stream);
```

---

## 学习建议

### 推荐学习顺序

1. **第一部分（流与事件）**：这是异步编程的基础
2. **第二部分（性能优化）**：掌握优化技巧
3. **第三部分（高级内核）**：深入 GPU 编程
4. **第四部分（统一内存与多GPU）**：高级应用

### 练习建议

每学完一课，建议：
1. 编写示例代码验证理解
2. 使用 nvprof 或 Nsight Systems 分析性能
3. 尝试优化现有代码

### 参考资源

- [NVIDIA CUDA Programming Guide](https://docs.nvidia.com/cuda/cuda-programming-guide/index.html)
- [CUDA Best Practices Guide](https://docs.nvidia.com/cuda/cuda-c-best-practices-guide/index.html)
- [NVIDIA Developer Blog](https://developer.nvidia.com/blog/)
