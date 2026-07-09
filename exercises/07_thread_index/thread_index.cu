#include <stdio.h>
#include <cuda_runtime.h>

#define CUDA_CHECK(call) \
    do { \
        cudaError_t err = call; \
        if(err != cudaSuccess) \
        { \
            fprintf(stderr, "cuda error: %s:%d :%s", \
                __FILE__, __LINE__, \
                cudaGetErrorString(err) \
            ); \
            exit(1); \
        } \
    } while(0)


__global__ void print_index(int n)
{
    // 计算全局索引
    int idx = blockDim.x * blockIdx.x + threadIdx.x;

    // 打印输出
    if(idx < n)
    {
        printf("Block %d, Thread %d → 全局索引 %d\n", blockIdx.x, threadIdx.x, idx);
    }

    return;
}

__global__ void init1DArray(int *A, int n)
{
    int idx = blockDim.x * blockIdx.x + threadIdx.x;
    if(idx < n)
    {
        A[idx] = idx;
    }

    return;
}

__global__ void Idx2DMatrix(int *Mat, int height, int width, size_t n)
{
    int row = blockDim.y * blockIdx.y + threadIdx.y;
    int col = blockDim.x * blockIdx.x + threadIdx.x;

    int idx = row * width + col;

    if(idx < n)
    {
        Mat[idx] = row * 10 + col;
    }
    return;
}

__global__ void IdxChallenge(float *Mat, size_t n)
{
    int idx = blockDim.x * blockIdx.x + threadIdx.x;

    int stride = blockDim.x * gridDim.x;

    // 循环处理多个元素
    for(int i=idx; i<n; i+=stride)
    {
        Mat[i] = i;
    }

    return;
}

int main()
{
    int n = 40;
    int blockSize = 8;

    int numBlock = (n + blockSize - 1) / blockSize;

    // 题目1
    print_index<<<numBlock, blockSize>>>(n);

    cudaDeviceSynchronize();

    // 题目2
    n = 1000;
    blockSize = 256;

    int A_h[n] = {0};
    int *A_d;

    printf("第二题\n");

    // 分配内存
    CUDA_CHECK(cudaMalloc(&A_d, n * sizeof(int)));
    // Host 2 Device
    CUDA_CHECK(cudaMemcpy(A_d, A_h, n*sizeof(int), cudaMemcpyHostToDevice));
    // 计算
    numBlock = (n + blockSize - 1) / blockSize;
    init1DArray<<<numBlock, blockSize>>>(A_d, n);
    // Device 2 Host
    CUDA_CHECK(cudaMemcpy(A_h, A_d,  n*sizeof(int), cudaMemcpyDeviceToHost));
    // 打印
    for(int i=0; i<10; i++)
    {
        printf("array[%d] = %d\n", i, A_h[i]);
    }

    for(int i=0; i<10; i++)
    {
        printf("array[%d] = %d\n", n-i-1, A_h[n-i-1]);
    }
    // 释放内存
    CUDA_CHECK(cudaFree(A_d));

    printf("第三题\n");

    // 定义网格和线程块的维度
    int height = 8;
    int width = 6;
    int Mat_h[8][6] = {0};
    
    dim3 blockDim(2, 2);
    dim3 gridDim(width/2, height/2);
    
    // 数据初始化
    int *Mat_d;
    size_t size = height * width * sizeof(int);
    CUDA_CHECK(cudaMalloc(&Mat_d, size));

    // 计算
    Idx2DMatrix<<<gridDim, blockDim>>>(Mat_d, height, width, height*width);

    // D2H
    CUDA_CHECK(cudaMemcpy(Mat_h, Mat_d, size, cudaMemcpyDeviceToHost));

    // 打印
    for(int i=0; i<height; i++)
    {
        for(int j=0; j<width; j++)
        {
            printf("%d \t", Mat_h[i][j]);
        }
        printf("\n");
    }

    // 释放内存
    CUDA_CHECK(cudaFree(Mat_d));

    // 第四题
    printf("第四题\n");

    size_t arrSize = 10000;
    float Mat4_h[arrSize] = {0};

    // 初始化网格大小
    dim3 grid(2);
    dim3 block(256);
    // 初始化设备内存
    float *Mat4_d;
    CUDA_CHECK(cudaMalloc(&Mat4_d, arrSize * sizeof(float)));

    // 计算赋值
    IdxChallenge<<<grid, block>>>(Mat4_d, arrSize);

    // Device 2 Host
    CUDA_CHECK(cudaMemcpy(Mat4_h, Mat4_d, arrSize, cudaMemcpyDeviceToHost));

    // 打印
    for(int i=0; i<10; i++)
    {
        printf("Mat4_h[%d] = %.3f\n", i, Mat4_h[i]);
    }

    for(int i=0; i<10; i++)
    {
        printf("Mat4_h[%d] = %.3f\n", n-i-1, Mat4_h[n-i-1]);
    }

    CUDA_CHECK(cudaFree(Mat4_d));

    return 0;
}