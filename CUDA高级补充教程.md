# CUDA 高级补充教程

## 目录

1. [第二十五课：CUDA Graphs](#第二十五课cuda-graphs)
2. [第二十六课：Cooperative Groups](#第二十六课cooperative-groups)
3. [第二十七课：Thread Block Clusters](#第二十七课thread-block-clusters)
4. [第二十八课：异步数据拷贝](#第二十八课异步数据拷贝)
5. [第二十九课：Warp Matrix Functions (Tensor Core)](#第二十九课warp-matrix-functions)
6. [第三十课：异步屏障](#第三十课异步屏障)

---

## 第二十五课：CUDA Graphs

### 知识点

#### 什么是 CUDA Graphs？

CUDA Graphs 是一种将一系列 CUDA 操作定义为图结构的技术，可以**一次性提交整个工作流**，减少 CPU 开销。

```
传统执行模式：
CPU → 启动内核A → 等待 → 启动内核B → 等待 → 启动内核C
     （每次启动都有 CPU 开销）

CUDA Graphs 模式：
CPU → 定义图 → 一次性提交整个图 → GPU 执行
     （只需一次 CPU 开销）
```

#### 为什么使用 CUDA Graphs？

| 优势 | 说明 |
|------|------|
| 减少 CPU 开销 | 避免重复的 API 调用 |
| 降低延迟 | 整个工作流一次性提交 |
| 适合重复执行 | 图定义一次，多次执行 |
| 支持复杂依赖 | 清晰的依赖关系 |

#### 创建 CUDA Graph 的两种方式

##### 方式1：显式 API 创建

```cpp
cudaGraph_t graph;
cudaGraphExec_t graphExec;

// 创建图
cudaGraphCreate(&graph, 0);

// 添加节点
cudaGraphNode_t kernelNode, memcpyNode;

// 添加内核节点
void* kernelArgs[] = {&d_data, &n};
cudaKernelNodeParams kernelParams = {};
kernelParams.func = (void*)myKernel;
kernelParams.gridDim = dim3(gridSize);
kernelParams.blockDim = dim3(blockSize);
kernelParams.kernelParams = kernelArgs;

cudaGraphAddKernelNode(&kernelNode, graph, NULL, 0, &kernelParams);

// 添加内存拷贝节点
cudaMemcpy3DParms memcpyParams = {};
memcpyParams.srcArray = NULL;
memcpyParams.srcPos = make_cudaPos(0, 0, 0);
memcpyParams.srcPtr = make_cudaPitchedPtr(h_data, size, n, 1);
memcpyParams.dstArray = NULL;
memcpyParams.dstPos = make_cudaPos(0, 0, 0);
memcpyParams.dstPtr = make_cudaPitchedPtr(d_data, size, n, 1);
memcpyParams.extent = make_cudaExtent(size, 1, 1);
memcpyParams.kind = cudaMemcpyHostToDevice;

cudaGraphAddMemcpyNode(&memcpyNode, graph, NULL, 0, &memcpyParams);

// 实例化并执行
cudaGraphInstantiate(&graphExec, graph, NULL, NULL, 0);
cudaGraphLaunch(graphExec, stream);

// 清理
cudaGraphExecDestroy(graphExec);
cudaGraphDestroy(graph);
```

##### 方式2：流捕获（推荐）

```cpp
cudaGraph_t graph;
cudaGraphExec_t graphExec;

// 开始捕获
cudaStreamBeginCapture(stream, cudaStreamCaptureModeGlobal);

// 在流中执行操作（会被捕获）
cudaMemcpyAsync(d_data, h_data, size, cudaMemcpyHostToDevice, stream);
myKernel<<<grid, block, 0, stream>>>(d_data, n);
cudaMemcpyAsync(h_result, d_data, size, cudaMemcpyDeviceToHost, stream);

// 结束捕获
cudaStreamEndCapture(stream, &graph);

// 实例化图
cudaGraphInstantiate(&graphExec, graph, NULL, NULL, 0);

// 执行图（可多次执行）
for (int i = 0; i < 100; i++) {
    cudaGraphLaunch(graphExec, stream);
}

// 清理
cudaGraphExecDestroy(graphExec);
cudaGraphDestroy(graph);
```

#### 完整示例

```cpp
#include <stdio.h>

__global__ void vectorAdd(float *a, float *b, float *c, int n) {
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx < n) {
        c[idx] = a[idx] + b[idx];
    }
}

int main() {
    int n = 1000000;
    size_t size = n * sizeof(float);
    
    // 分配内存
    float *h_a, *h_b, *h_c;
    cudaMallocHost(&h_a, size);
    cudaMallocHost(&h_b, size);
    cudaMallocHost(&h_c, size);
    
    float *d_a, *d_b, *d_c;
    cudaMalloc(&d_a, size);
    cudaMalloc(&d_b, size);
    cudaMalloc(&d_c, size);
    
    // 初始化数据
    for (int i = 0; i < n; i++) {
        h_a[i] = (float)i;
        h_b[i] = (float)(i * 2);
    }
    
    // 创建流
    cudaStream_t stream;
    cudaStreamCreate(&stream);
    
    // 创建 CUDA Graph
    cudaGraph_t graph;
    cudaGraphExec_t graphExec;
    
    // 开始捕获
    cudaStreamBeginCapture(stream, cudaStreamCaptureModeGlobal);
    
    // 执行操作（被捕获）
    cudaMemcpyAsync(d_a, h_a, size, cudaMemcpyHostToDevice, stream);
    cudaMemcpyAsync(d_b, h_b, size, cudaMemcpyHostToDevice, stream);
    
    int blockSize = 256;
    int gridSize = (n + blockSize - 1) / blockSize;
    vectorAdd<<<gridSize, blockSize, 0, stream>>>(d_a, d_b, d_c, n);
    
    cudaMemcpyAsync(h_c, d_c, size, cudaMemcpyDeviceToHost, stream);
    
    // 结束捕获
    cudaStreamEndCapture(stream, &graph);
    
    // 实例化
    cudaGraphInstantiate(&graphExec, graph, NULL, NULL, 0);
    
    // 多次执行图
    cudaEvent_t start, stop;
    cudaEventCreate(&start);
    cudaEventCreate(&stop);
    
    cudaEventRecord(start, stream);
    for (int i = 0; i < 100; i++) {
        cudaGraphLaunch(graphExec, stream);
    }
    cudaEventRecord(stop, stream);
    cudaEventSynchronize(stop);
    
    float ms;
    cudaEventElapsedTime(&ms, start, stop);
    printf("100 次图执行时间: %.3f ms\n", ms);
    
    // 清理
    cudaGraphExecDestroy(graphExec);
    cudaGraphDestroy(graph);
    cudaEventDestroy(start);
    cudaEventDestroy(stop);
    cudaStreamDestroy(stream);
    cudaFree(d_a);
    cudaFree(d_b);
    cudaFree(d_c);
    cudaFreeHost(h_a);
    cudaFreeHost(h_b);
    cudaFreeHost(h_c);
    
    return 0;
}
```

#### 节点类型

| 节点类型 | 说明 |
|----------|------|
| Kernel Node | 内核执行 |
| Memcpy Node | 内存拷贝 |
| Memset Node | 内存填充 |
| Host Node | CPU 函数调用 |
| Graph Node | 嵌套子图 |
| Empty Node | 空节点 |

#### 更新图参数

```cpp
// 更新内核参数
cudaKernelNodeParams newParams = {};
newParams.func = (void*)myKernel;
newParams.gridDim = dim3(newGridSize);
newParams.blockDim = dim3(blockSize);
newParams.kernelParams = newKernelArgs;

cudaGraphExecKernelNodeSetParams(graphExec, kernelNode, &newParams);

// 重新执行更新后的图
cudaGraphLaunch(graphExec, stream);
```

---

## 第二十六课：Cooperative Groups

### 知识点

#### 什么是 Cooperative Groups？

Cooperative Groups 是 CUDA 提供的一种**灵活的线程协作机制**，允许程序员定义不同粒度的线程组。

```
传统模型：
- 只能使用 Block 内所有线程
- 只能通过 __syncthreads() 同步

Cooperative Groups：
- 可以定义任意大小的线程组
- 提供丰富的同步和集合操作
- 支持 Warp 级、Block 级、Grid 级同步
```

#### 头文件

```cpp
#include <cooperative_groups.h>
namespace cg = cooperative_groups;
```

#### 基本使用

```cpp
#include <cooperative_groups.h>
namespace cg = cooperative_groups;

__global__ void kernel(int *data, int n) {
    // 获取当前线程块组
    cg::thread_block block = cg::this_thread_block();
    
    int idx = block.thread_rank();  // 线程在组内的排名
    
    // 使用组进行同步
    cg::sync(block);
    
    // 使用组进行归约
    if (idx < n) {
        // ...
    }
}
```

#### 组类型

| 组类型 | 说明 | 获取方式 |
|--------|------|----------|
| thread_block | 整个 Block | `cg::this_thread_block()` |
| thread_block_tile<N> | Block 的一部分 | `cg::tiled_partition<N>(block)` |
| coalesced_group | 活跃线程组 | `cg::coalesced_threads()` |
| grid_group | 整个 Grid | `cg::this_grid()` |
| cluster_group | 线程块集群 | `cg::this_cluster()` |

#### Warp 级分片

```cpp
__global__ void kernel(float *data, int n) {
    cg::thread_block block = cg::this_thread_block();
    
    // 将 Block 分成大小为 32 的 tile（即 Warp）
    cg::thread_block_tile<32> warp = cg::tiled_partition<32>(block);
    
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    int laneId = warp.thread_rank();  // lane ID (0-31)
    
    if (idx < n) {
        float val = data[idx];
        
        // Warp 级归约
        val = cg::reduce(warp, val, cg::plus<float>());
        
        if (laneId == 0) {
            printf("Warp %d sum: %f\n", blockIdx.x, val);
        }
    }
}
```

#### Grid 级同步

```cpp
__global__ void gridSyncKernel(int *data, int n) {
    // 获取 Grid 组
    cg::grid_group grid = cg::this_grid();
    
    int idx = grid.thread_rank();
    
    if (idx < n) {
        data[idx] = idx;
    }
    
    // Grid 级同步（所有 Block 同步）
    cg::sync(grid);
    
    // 现在可以安全访问其他 Block 写入的数据
    if (idx < n) {
        data[idx] = data[(idx + 1) % n];
    }
}

int main() {
    int n = 1000000;
    
    // Grid 同步需要特殊启动方式
    int blockSize = 256;
    int gridSize = (n + blockSize - 1) / blockSize;
    
    void* args[] = {&d_data, &n};
    cudaLaunchCooperativeKernel((void*)gridSyncKernel, 
                                 gridSize, blockSize, 
                                 args, 0, stream);
    
    return 0;
}
```

#### 集合操作

```cpp
__global__ void collectiveOps(float *data, int n) {
    cg::thread_block block = cg::this_thread_block();
    cg::thread_block_tile<32> warp = cg::tiled_partition<32>(block);
    
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    
    if (idx < n) {
        float val = data[idx];
        
        // 归约
        float sum = cg::reduce(warp, val, cg::plus<float>());
        float maxVal = cg::reduce(warp, val, cg::greater<float>());
        
        // 扫描（前缀和）
        float prefixSum = cg::inclusive_scan(warp, val, cg::plus<float>());
        
        // 广播
        float broadcast = cg::shfl(warp, val, 0);  // 从 lane 0 广播
    }
}
```

#### Coalesced Group

```cpp
__global__ void coalescedExample(int *data, int n) {
    // coalesced_group 包含所有活跃线程
    cg::coalesced_group active = cg::coalesced_threads();
    
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    
    // 只有满足条件的线程参与
    if (idx < n && data[idx] > 0) {
        // active 组只包含满足条件的线程
        int rank = active.thread_rank();
        int size = active.size();  // 活跃线程数量
        
        // 在活跃线程中进行操作
        float val = data[idx];
        val = cg::reduce(active, val, cg::plus<float>());
    }
}
```

---

## 第二十七课：Thread Block Clusters

### 知识点

#### 什么是 Thread Block Clusters？

Thread Block Clusters 是 **Hopper 架构 (H100)** 引入的新特性，允许**多个 Block 组成集群**，共享分布式共享内存。

```
传统模型：
Block 0 ─── 独立执行
Block 1 ─── 独立执行
Block 2 ─── 独立执行

Cluster 模型：
┌─────────────────────────────┐
│         Cluster              │
│  ┌─────┐ ┌─────┐ ┌─────┐    │
│  │Blk 0│ │Blk 1│ │Blk 2│    │  ← Block 之间可以共享内存
│  └─────┘ └─────┘ └─────┘    │
└─────────────────────────────┘
```

#### Cluster 的优势

| 特性 | 说明 |
|------|------|
| 分布式共享内存 | Block 之间可以直接访问对方的共享内存 |
| 更大的协作范围 | 多个 Block 可以协作 |
| 减少全局内存访问 | 通过共享内存交换数据 |
| 需要 Hopper+ 架构 | H100, H200 等 |

#### 启用 Cluster

```cpp
#include <cooperative_groups.h>
namespace cg = cooperative_groups;

__cluster_dims__(2, 1, 1)  // 2x1x1 = 2 个 Block 组成一个 Cluster
__global__ void clusterKernel(int *data, int n) {
    // 获取 Cluster 组
    cg::cluster_group cluster = cg::this_cluster();
    
    int blockRank = cluster.block_rank();  // Block 在 Cluster 中的排名
    int clusterSize = cluster.num_blocks();  // Cluster 中的 Block 数量
    
    // ...
}
```

#### 分布式共享内存访问

```cpp
__cluster_dims__(2, 1, 1)
__global__ void dsmemKernel(int *data, int n) {
    cg::cluster_group cluster = cg::this_cluster();
    
    // 声明分布式共享内存
    __shared__ int sharedData[256];
    
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    int localIdx = threadIdx.x;
    
    // 写入本地共享内存
    if (localIdx < 256) {
        sharedData[localIdx] = idx;
    }
    
    // 同步整个 Cluster
    cg::sync(cluster);
    
    // 访问其他 Block 的共享内存
    int otherBlockRank = (cluster.block_rank() + 1) % cluster.num_blocks();
    int* otherSharedData = cluster.map_shared_rank(sharedData, otherBlockRank);
    
    // 读取其他 Block 的共享内存
    int val = otherSharedData[localIdx];
}
```

#### 启动 Cluster 内核

```cpp
int main() {
    dim3 clusterDim(2, 1, 1);  // Cluster 大小
    dim3 gridDim(8, 1, 1);     // Grid 大小（4 个 Cluster）
    dim3 blockDim(128, 1, 1);  // Block 大小
    
    // 使用扩展启动语法
    void* args[] = {&d_data, &n};
    cudaLaunchKernelEx(&config, clusterKernel, args);
    
    return 0;
}
```

---

## 第二十八课：异步数据拷贝

### 知识点

#### 什么是异步数据拷贝？

异步数据拷贝允许**全局内存到共享内存的异步传输**，计算和数据传输可以重叠。

```
传统方式：
1. 从全局内存加载到共享内存
2. 同步
3. 计算
（串行执行）

异步方式：
1. 启动异步拷贝
2. 计算上一批数据
3. 等待拷贝完成
（计算和传输重叠）
```

#### memcpy_async 基本使用

```cpp
#include <cuda/barrier>

__global__ void asyncCopyKernel(float *globalData, float *output, int n) {
    __shared__ float sharedData[256];
    
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    int localIdx = threadIdx.x;
    
    // 创建屏障
    __shared__ cuda::barrier<cuda::thread_scope::thread_scope_block> barrier;
    
    if (threadIdx.x == 0) {
        init(&barrier, blockDim.x);  // 初始化屏障
    }
    __syncthreads();
    
    // 异步拷贝：从全局内存到共享内存
    cuda::memcpy_async(sharedData, globalData + blockIdx.x * blockDim.x, 
                        sizeof(float) * blockDim.x, barrier);
    
    // 等待拷贝完成
    barrier.arrive_and_wait();
    
    // 现在可以使用共享内存中的数据
    if (idx < n) {
        output[idx] = sharedData[localIdx] * 2;
    }
}
```

#### 使用 Pipeline 实现多阶段

```cpp
#include <cuda/pipeline>

__global__ void pipelineKernel(float *globalData, float *output, int n, int stages) {
    // 双缓冲共享内存
    __shared__ float buffer[2][256];
    
    cuda::pipeline pipe = cuda::make_pipeline();
    
    int blockSize = blockDim.x;
    int totalBlocks = (n + blockSize - 1) / blockSize;
    
    for (int blockIdx = 0; blockIdx < totalBlocks + stages; blockIdx++) {
        // 提交异步拷贝
        pipe.producer_acquire();
        int bufferIdx = blockIdx % 2;
        cuda::memcpy_async(buffer[bufferIdx], 
                           globalData + blockIdx * blockSize,
                           sizeof(float) * blockSize, pipe);
        pipe.producer_commit();
        
        // 等待数据就绪并计算
        pipe.consumer_wait();
        // ... 计算操作 ...
        pipe.consumer_release();
    }
}
```

#### 性能优势

| 场景 | 传统方式 | 异步方式 |
|------|----------|----------|
| 数据加载 | 等待加载完成 | 与计算重叠 |
| 内存带宽 | 受限于加载时间 | 更高利用率 |
| 延迟隐藏 | 无法隐藏 | 有效隐藏 |

---

## 第二十九课：Warp Matrix Functions

### 知识点

#### 什么是 Tensor Core？

Tensor Core 是 NVIDIA GPU 上的**专用矩阵计算单元**，可以高效执行矩阵乘法累加操作。

```
Tensor Core 操作：
D = A × B + C

其中：
- A: 16×16 矩阵
- B: 16×16 矩阵
- C: 16×16 矩阵
- D: 16×16 矩阵
```

#### WMMA API

```cpp
#include <mma.h>
using namespace nvcuda::wmma;

__global__ void matrixMulTensorCore(half *A, half *B, float *C, int M, int N, int K) {
    // 定义矩阵片段
    fragment<matrix_a, 16, 16, 16, half, row_major> a_frag;
    fragment<matrix_b, 16, 16, 16, half, col_major> b_frag;
    fragment<accumulator, 16, 16, 16, float> c_frag;
    
    // 初始化累加器
    fill_fragment(c_frag, 0.0f);
    
    // 矩阵乘法
    int warpM = (blockIdx.x * blockDim.x + threadIdx.x) / 32;
    int warpN = (blockIdx.y * blockDim.y + threadIdx.y) / 32;
    
    for (int k = 0; k < K; k += 16) {
        // 加载矩阵片段
        load_matrix_sync(a_frag, A + warpM * 16 * K + k, K);
        load_matrix_sync(b_frag, B + k * N + warpN * 16, N);
        
        // 执行矩阵乘法累加
        mma_sync(c_frag, a_frag, b_frag, c_frag);
    }
    
    // 存储结果
    store_matrix_sync(C + warpM * 16 * N + warpN * 16, c_frag, N, mem_row_major);
}
```

#### 矩阵大小和类型

| 操作 | 矩阵大小 | 数据类型 |
|------|----------|----------|
| mma | 16×16×16 | half, float |
| mma | 8×8×4 | double |
| mma | 16×8×8 | int8 |

#### 使用 Tensor Core 的矩阵乘法

```cpp
#include <mma.h>
using namespace nvcuda::wmma;

#define WMMA_M 16
#define WMMA_N 16
#define WMMA_K 16

__global__ void tensorCoreGemm(half *A, half *B, float *C, 
                                int M, int N, int K) {
    int warpM = (blockIdx.x * blockDim.x + threadIdx.x) / warpSize;
    int warpN = (blockIdx.y * blockDim.y + threadIdx.y) / warpSize;
    
    if (warpM * WMMA_M >= M || warpN * WMMA_N >= N) return;
    
    fragment<matrix_a, WMMA_M, WMMA_N, WMMA_K, half, row_major> a_frag;
    fragment<matrix_b, WMMA_M, WMMA_N, WMMA_K, half, col_major> b_frag;
    fragment<accumulator, WMMA_M, WMMA_N, WMMA_K, float> acc_frag;
    
    fill_fragment(acc_frag, 0.0f);
    
    for (int k = 0; k < K; k += WMMA_K) {
        load_matrix_sync(a_frag, A + warpM * WMMA_M * K + k, K);
        load_matrix_sync(b_frag, B + k * N + warpN * WMMA_N, N);
        mma_sync(acc_frag, a_frag, b_frag, acc_frag);
    }
    
    store_matrix_sync(C + warpM * WMMA_M * N + warpN * WMMA_N, 
                       acc_frag, N, mem_row_major);
}
```

#### 性能优势

| 指标 | 传统 CUDA Core | Tensor Core |
|------|----------------|-------------|
| 矩阵乘法性能 | 基准 | 8-16x 提升 |
| 能效 | 基准 | 更高 |
| 适用场景 | 通用计算 | 深度学习、矩阵运算 |

---

## 第三十课：异步屏障

### 知识点

#### 什么是异步屏障？

异步屏障是 CUDA 11 引入的新型同步机制，支持**更灵活的同步模式**。

```cpp
#include <cuda/barrier>

__global__ void barrierExample(float *data, int n) {
    __shared__ cuda::barrier<cuda::thread_scope::thread_scope_block> barrier;
    
    // 初始化屏障（只需一个线程）
    if (threadIdx.x == 0) {
        init(&barrier, blockDim.x);
    }
    __syncthreads();
    
    // 到达屏障
    barrier.arrive_and_wait();
    
    // 所有线程到达后继续执行
}
```

#### 屏障阶段

```
屏障的四个阶段：
1. Arrival（到达）：线程到达屏障
2. Countdown（倒计时）：等待所有线程到达
3. Completion（完成）：所有线程已到达
4. Reset（重置）：屏障重置，准备下一轮
```

#### 到达和等待分离

```cpp
__global__ void splitBarrier(float *data, int n) {
    __shared__ cuda::barrier<cuda::thread_scope::thread_scope_block> barrier;
    
    if (threadIdx.x == 0) {
        init(&barrier, blockDim.x);
    }
    __syncthreads();
    
    // 到达屏障（不等待）
    auto token = barrier.arrive();
    
    // 可以执行其他工作
    // ...
    
    // 等待屏障完成
    barrier.wait(std::move(token));
}
```

#### 用于异步拷贝

```cpp
__global__ void asyncWithBarrier(float *globalData, float *output, int n) {
    __shared__ float sharedData[256];
    __shared__ cuda::barrier<cuda::thread_scope::thread_scope_block> barrier;
    
    if (threadIdx.x == 0) {
        init(&barrier, blockDim.x);
    }
    __syncthreads();
    
    // 异步拷贝
    cuda::memcpy_async(sharedData, globalData + blockIdx.x * blockDim.x,
                        sizeof(float) * blockDim.x, barrier);
    
    // 等待拷贝完成
    barrier.arrive_and_wait();
    
    // 使用数据
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx < n) {
        output[idx] = sharedData[threadIdx.x] * 2;
    }
}
```

#### 内存屏障

```cpp
__global__ void memoryBarrier(float *data, int n) {
    __shared__ cuda::barrier<cuda::thread_scope::thread_scope_block> barrier;
    
    if (threadIdx.x == 0) {
        init(&barrier, blockDim.x);
    }
    __syncthreads();
    
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    
    // 写入数据
    if (idx < n) {
        data[idx] = idx;
    }
    
    // 内存屏障：确保写入对其他线程可见
    barrier.arrive_and_wait();
    
    // 现在可以安全读取其他线程写入的数据
}
```

---

## 总结

### 新特性对比

| 特性 | 引入版本 | 架构要求 | 主要用途 |
|------|----------|----------|----------|
| CUDA Graphs | CUDA 10 | 所有 | 减少启动开销 |
| Cooperative Groups | CUDA 9 | 所有 | 灵活线程协作 |
| Thread Block Clusters | CUDA 11 | Hopper+ | 跨 Block 共享内存 |
| memcpy_async | CUDA 11 | 所有 | 异步数据传输 |
| Tensor Core (WMMA) | CUDA 9 | Volta+ | 矩阵加速 |
| 异步屏障 | CUDA 11 | 所有 | 新型同步 |

### 学习建议

1. **CUDA Graphs**：适合重复执行的工作流
2. **Cooperative Groups**：替代传统同步方式
3. **Tensor Core**：深度学习和矩阵运算必学
4. **异步拷贝**：优化数据传输性能

---

学习日期：2026-05-07
