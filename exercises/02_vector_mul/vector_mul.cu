#include <stdio.h>
#include <cuda_runtime.h>

#define CUDA_CHECK(call) \
    do { \
        cudaError_t err = call; \
        if (err != cudaSuccess) { \
            fprintf(stderr, "CUDA 错误 at %s:%d: %s\n", \
                    __FILE__, __LINE__, cudaGetErrorString(err)); \
            exit(1); \
        } \
    } while(0)
    
    

__global__ void vectorMul(float *A, float *k, float *C, size_t n)
{
    int idx = blockDim.x * blockIdx.x + threadIdx.x;

    if (idx < n)
    {
        C[idx] = A[idx] * (*k);
    }
    return;
}

int main()
{
    int i;
    float tmp = 0.0;
    
    float A_h[8] = {1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0};
    float K_h = 5;
    float C_h[8] = {0};

    float *A_d, *K_d, *C_d;
    
    CUDA_CHECK(cudaMalloc(&A_d, 8 * sizeof(float)));
    CUDA_CHECK(cudaMalloc(&K_d, sizeof(float)));
    CUDA_CHECK(cudaMalloc(&C_d, 8 * sizeof(float)));

    CUDA_CHECK(cudaMemcpy(A_d, A_h, 8 * sizeof(float), cudaMemcpyHostToDevice));
    CUDA_CHECK(cudaMemcpy(K_d, &K_h, sizeof(float), cudaMemcpyHostToDevice));
    
    // 计算
    vectorMul<<<1, 8>>>(A_d, K_d, C_d, 8);

    // D2H
    CUDA_CHECK(cudaMemcpy(C_h, C_d, 8 * sizeof(float), cudaMemcpyDeviceToHost));

    // 计算、打印和比较
    for (i = 0; i < 8; i++)
    {
        tmp = A_h[i] * K_h;
        if (tmp == C_h[i])
        {
            printf("tmp:[%0.2f], C_h[%d]:[%0.2f]\n", tmp, i, C_h[i]);
        }
        else
        {
            printf("Error!");
            printf("tmp:[%0.2f], C_h[%d]:[%0.2f]\n", tmp, i, C_h[i]);
            break;
        }        
    }

    // 释放内存
    CUDA_CHECK(cudaFree(A_d));
    CUDA_CHECK(cudaFree(K_d));
    CUDA_CHECK(cudaFree(C_d));

    return 0;
}