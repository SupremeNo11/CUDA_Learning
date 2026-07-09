#include <stdio.h>
#include <cuda_runtime.h>

#define CUDA_CHECK(call) \
    do { \
        cudaError_t err = call; \
        if(err != cudaSuccess) { \
            fprintf(stderr, "cuda Error: %s:%d: %s\n", \
                __FILE__, __LINE__, cudaGetErrorString(err)); \
            exit(1); \
        } \
    } while(0);

__global__ void reduceSum(int *A, int *B, size_t n)
{
    __shared__ int Mat[8];
    
    int tid = threadIdx.x;
    int idx = blockIdx.x * blockDim.x + threadIdx.x;

    // 数组写进共享内存
    Mat[tid] = (idx < n) ? A[idx] : 0;
    __syncthreads();

    // 归约
    for(int s = blockDim.x / 2; s > 0; s >>= 1) {
        if(tid < s) {
            Mat[tid] += Mat[tid + s];
        }
        __syncthreads();
    }

    // 线程0写进结果
    if(tid == 0) {
        *B = Mat[0];
    }
}

int main()
{
    int ArrSize = 8;
    int A_h[ArrSize] = {1,2,3,4,5,6,7,8};

    int *A_d, *B_d;

    // 分配内存
    CUDA_CHECK(cudaMalloc(&A_d, ArrSize * sizeof(int)));
    CUDA_CHECK(cudaMalloc(&B_d, sizeof(int)));

    // Host to Device
    CUDA_CHECK(cudaMemcpy(A_d, A_h, ArrSize * sizeof(int), cudaMemcpyHostToDevice));

    // 归约计算
    reduceSum<<<1, ArrSize>>>(A_d, B_d, ArrSize);

    // Device To Host
    int B_h;
    CUDA_CHECK(cudaMemcpy(&B_h, B_d, sizeof(int), cudaMemcpyDeviceToHost));

    // 验证
    int sum = 0;
    for(int i = 0; i < ArrSize; i++) {
        sum += A_h[i];
    }

    printf("B_h:%d\n", B_h);

    if(B_h != sum) {
        printf("error!\t sum: %d\n", sum);
    }

    // clear
    CUDA_CHECK(cudaFree(A_d));
    CUDA_CHECK(cudaFree(B_d));
}