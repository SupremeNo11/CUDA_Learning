#include<stdio.h>

__global__ void hello_world()
{
    printf("GPU: hello World!\n");
}

int main(int argc, char **argv)
{
    printf("CPU: hello World!\n");
    hello_world<<<1, 10>>>();
    cudaDeviceReset();
    return 0;
}

