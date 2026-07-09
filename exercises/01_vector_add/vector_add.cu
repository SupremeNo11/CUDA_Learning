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

__global__ void vector_add(float *A, float *B, float *C, size_t n)
{
    int idx = blockDim.x * blockIdx.x + threadIdx.x;

    if(idx < n)
    {
        C[idx] = A[idx] + B[idx];
    }
}


int main()
{
    int i;

    // 1. 开辟主机向量和设备向量内存和初始化
    float A_h[8] = {0};
    float B_h[8] = {0};
    float C_h[8] = {0};

    float *A_d, *B_d, *C_d;
    
    size_t size = 8 * sizeof(float);

    for(i=0;i<8;i++)
    {
        A_h[i] = i+1.0;
        B_h[i] = 10*(i+1);
    }

    CUDA_CHECK(cudaMalloc(&A_d, size));
    CUDA_CHECK(cudaMalloc(&B_d, size));
    CUDA_CHECK(cudaMalloc(&C_d, size));

    // 2. 主机向量拷贝到设备向量
    CUDA_CHECK(cudaMemset(C_d, 0, size));

    // CUDA_CHECK(cudaMemcpy(A_d, &A_h, size, cudaMemcpyHostToDevice));
    // CUDA_CHECK(cudaMemcpy(B_d, &B_h, size, cudaMemcpyHostToDevice));
    CUDA_CHECK(cudaMemcpy(A_d, A_h, size, cudaMemcpyHostToDevice));
    CUDA_CHECK(cudaMemcpy(B_d, B_h, size, cudaMemcpyHostToDevice));

    // 3. 计算
    // vector_add<<<1, 8>>>(A_d, B_d, C_d, size);
    vector_add<<<1, 8>>>(A_d, B_d, C_d, 8);

    // 4. 设备结果拷贝回到主机
    CUDA_CHECK(cudaMemcpy(&C_h, C_d, size, cudaMemcpyDeviceToHost));

    // 5. 主机打印，验证正确性
    for(i=0;i<8;i++)
    {
        printf("%.5f ", C_h[i]);
    }
    printf("\n");

    CUDA_CHECK(cudaFree(A_d));
    CUDA_CHECK(cudaFree(B_d));
    CUDA_CHECK(cudaFree(C_d));

    // return;
    return 0;
}