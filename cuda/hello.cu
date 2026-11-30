#include <__clang_cuda_runtime_wrapper.h>
#include <cuda_device_runtime_api.h>
#include <vector_types.h>

__global__ void vecAdd(float *A, float *B, float *C) {}

int main() {
  float *A, *B, *C;
  dim3 grid(16, 16);
  dim3 block(8, 8);

  vecAdd<<<grid, block>>>(A, B, C);
}
