#include <stdio.h>
#include <cuda_runtime.h>

#define CUDA_CHECK(call) \
    do { \
        cudaError_t err = call; \
        if(err != cudaSuccess) { \
            fprintf(stderr, "cuda error: %s:%d :%s\n",\
                __FILE__, __LINE__, \
                cudaGetErrorString(err)); \
            exit(1); \
        } \
    }while(0);

__global__ void MatrixMul(int *A, int *B, int *C, int H, int W, int K)
{
    // H: A的行数
    // W: B的列数
    // K: A的列数 == B的行数

    int row = blockDim.y * blockIdx.y + threadIdx.y;
    int col = blockDim.x * blockIdx.x + threadIdx.x;

    if(row < H && col < W)
    {
        float sum = 0.0f;
        for(int k=0; k<K; k++)
        {
            sum += A[row * K + k] * B[k * W + col];
        }
        C[row * W + col] = sum;
    }

    return;
}

int main()
{   
    // 数据初始化
    int H = 2;
    int W = 2;
    int K = 3;

    int A_h[H][K] = {
        {1,2,3},
        {4,5,6}
    };

    int B_h[K][W] = {
        {7,8},
        {9,10},
        {11,12}
    };

    int C_h[H][W] = {0};

    int *A_d, *B_d, *C_d;

    // 内存分配
    size_t size_A = H * K * sizeof(int);
    size_t size_B = K * W * sizeof(int);
    size_t size_C = H * W * sizeof(int);

    CUDA_CHECK(cudaMalloc(&A_d, size_A));
    CUDA_CHECK(cudaMalloc(&B_d, size_B));
    CUDA_CHECK(cudaMalloc(&C_d, size_C));

    // Host to Device
    CUDA_CHECK(cudaMemcpy(A_d, A_h, size_A, cudaMemcpyHostToDevice));
    CUDA_CHECK(cudaMemcpy(B_d, B_h, size_B, cudaMemcpyHostToDevice));

    // 矩阵乘法
    dim3 block(2, 2);
    dim3 grid(1);
    MatrixMul<<<grid, block>>>(A_d, B_d, C_d, H, W, K);

    // Device To Host
    CUDA_CHECK(cudaMemcpy(C_h, C_d, size_C, cudaMemcpyDeviceToHost));

    // 打印
    for(int i = 0; i < 2; i++)
    {
        for(int j = 0; j < 2; j++)
        {
            printf("%d\t", C_h[i][j]);
        }
        printf("\n");
    }

    // 验证
    for(int i = 0; i < H; i++)
    {
        for(int j = 0; j < W; j++)
        {
            int sum = 0;
            for(int k = 0; k < K; k++)
            {
                sum += A_h[i][k] * B_h[k][j];
            }
            if(C_h[i][j] != sum)
            {
                printf("error!\n");
                break;
            }
        }
    }

    // 释放
    CUDA_CHECK(cudaFree(A_d));
    CUDA_CHECK(cudaFree(B_d));
    CUDA_CHECK(cudaFree(C_d));

    return 0;
}