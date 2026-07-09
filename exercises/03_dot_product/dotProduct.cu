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

__global__ void dotProduct(float *A, float *B, float *C, size_t n)
{
    __shared__ float sharedC[4];

    int tid = threadIdx.x;
    int idx = blockDim.x * blockIdx.x + threadIdx.x;

    if (idx < n)
    {
        sharedC[idx] = A[idx] * B[idx];
    }
    __syncthreads();

    for (int s = blockDim.x / 2; s > 0; s >>= 1)
    {
        sharedC[tid] += sharedC[tid + s];
    }

    __syncthreads();

    *C = sharedC[0];

    return;
}

int main()
{
    size_t n = 4;

    float A[4] = {1.0, 2.0, 3.0, 4.0};
    float B[4] = {5.0, 6.0, 7.0, 8.0};

    float *A_d, *B_d, *C;

    size_t size = n * sizeof(float);
    CUDA_CHECK(cudaMalloc(&A_d, size));
    CUDA_CHECK(cudaMalloc(&B_d, size));
    CUDA_CHECK(cudaMalloc(&C, sizeof(float)));

    // Copy
    CUDA_CHECK(cudaMemcpy(A_d, A, size, cudaMemcpyHostToDevice));
    CUDA_CHECK(cudaMemcpy(B_d, B, size, cudaMemcpyHostToDevice));

    // cal
    dotProduct<<<1, 4>>>(A_d, B_d, C, n);

    // d2h
    float res = 0.0;
    CUDA_CHECK(cudaMemcpy(&res, C, sizeof(float), cudaMemcpyDeviceToHost));

    // 计算正确结果
    float correct_res = 0.0;
    for(int i=0; i<4; i++)
    {
        correct_res += A[i]*B[i];
    }

    // 验证
    if(res == correct_res)
    {
        printf("res:[%.2f]，Res:[%.2f]\n", res, correct_res);
    }
    else
    {
        printf("cuda error!\n");
        printf("res:[%.2f]，Res:[%.2f]\n", res, correct_res);
    }

    CUDA_CHECK(cudaFree(A_d));
    CUDA_CHECK(cudaFree(B_d));

    return 0;
}
