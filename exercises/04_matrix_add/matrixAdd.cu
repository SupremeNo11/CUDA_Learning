#include <stdio.h>
#include <cuda_runtime.h>

#define CUDA_CHECK(call) \
    do { \
        cudaError_t err = call; \
        if(err != cudaSuccess) { \
            fprintf(stderr, "cuda error： %s:%d: %s", \
                __FILE__, __LINE__,  cudaGetErrorString(err) \
            ); \
            exit(1); \
        } \
    } while(0)


__global__ void matrixAdd(float *A, float *B, float *C, int width, int height)
{
    /* code */
    int row = blockDim.y * blockIdx.y + threadIdx.y;
    int col = blockDim.x * blockIdx.x + threadIdx.x;

    if(row < height && col < width)
    {
        int idx = row * width + col;
        C[idx] = A[idx] + B[idx];
    }

    return;
}

int main()
{
    int width = 3;
    int height = 3;

    float A_h[3][3] = {
        {1,2,3},
        {4,5,6},
        {7,8,9}
    };

    float B_h[3][3] = {
        {10,20,30},
        {40,50,60},
        {70,80,90}
    };

    float C_h[3][3] = {0};

    float *A_d, *B_d, *C_d;

    size_t size = width * height * sizeof(float);
    // 分配内存
    CUDA_CHECK(cudaMalloc(&A_d, size));
    CUDA_CHECK(cudaMalloc(&B_d, size));
    CUDA_CHECK(cudaMalloc(&C_d, size));

    // Host to Device
    CUDA_CHECK(cudaMemcpy(A_d, A_h, size, cudaMemcpyHostToDevice));
    CUDA_CHECK(cudaMemcpy(B_d, B_h, size, cudaMemcpyHostToDevice));

    // 核函数调用
    dim3 block(3, 3);
    dim3 grid(1);
    matrixAdd<<<grid, block>>>(A_d, B_d, C_d, width, height);

    // 拷贝到主机
    CUDA_CHECK(cudaMemcpy(C_h, C_d, size, cudaMemcpyDeviceToHost));

    // 计算正确的矩阵
    float Mat[3][3] = {0};
    for(int i=0; i<3; i++)
    {
        for(int j=0;j<3;j++)
        {
            Mat[i][j] = A_h[i][j] + B_h[i][j];
        }
    }

    // 打印矩阵
    for(int i=0; i<3; i++)
    {
        for(int j=0;j<3;j++)
        {
            printf("%.3f \t", C_h[i][j]);
        }
        printf("\n");
    }

    // 验证矩阵
    for(int i=0; i<3; i++)
    {
        for(int j=0;j<3;j++)
        {
            if(fabs(C_h[i][j] - Mat[i][j]) > 0.00001f)
            {
                printf("Error!!!!\n");
                break;
            }
        }
        printf("\n");
    }

    // 释放cuda内存
    CUDA_CHECK(cudaFree(A_d));
    CUDA_CHECK(cudaFree(B_d));
    CUDA_CHECK(cudaFree(C_d));

    return 0;
}