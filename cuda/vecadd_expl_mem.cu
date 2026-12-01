#include <__clang_cuda_builtin_vars.h>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <ctime>
#include <cuda/cmath>
#include <cuda_runtime_api.h>
#include <memory.h>
#include <stdio.h>

using namespace std;

__global__ void vecAdd(float *A, float *B, float *C, int vectorLength) {
  int workIndex = threadIdx.x + blockDim.x * blockIdx.x;
  if (workIndex < vectorLength) {
    C[workIndex] = A[workIndex] + B[workIndex];
  }
}

void initArray(float *A, int length) {
  for (int i = 0; i < length; i++) {
    A[i] = rand() / (float)RAND_MAX;
  }
}

void serialVectorAdd(float *A, float *B, float *C, int length) {
  for (int i = 0; i < length; i++) {
    C[i] = A[i] + B[i];
  }
}

bool vecApproxEqual(float *A, float *B, int length, float epsilon = 0.00001) {
  for (int i = 0; i < length; i++) {
    if (fabs(A[i] - B[i]) > epsilon) {
      printf("Index %d mismatch: %f != %f", i, A[i], B[i]);
      return false;
    }
  }
  return true;
}

void explicitMemExample(int vectorLength) {
  float *A = nullptr;
  float *B = nullptr;
  float *C = nullptr;
  float *comparisonResult = (float *)malloc(vectorLength * sizeof(float));

  float *devA = nullptr;
  float *devB = nullptr;
  float *devC = nullptr;

  cudaMallocHost(&A, vectorLength * sizeof(float));
  cudaMallocHost(&B, vectorLength * sizeof(float));
  cudaMallocHost(&C, vectorLength * sizeof(float));

  initArray(A, vectorLength);
  initArray(B, vectorLength);

  cudaMalloc(&devA, vectorLength * sizeof(float));
  cudaMalloc(&devB, vectorLength * sizeof(float));
  cudaMalloc(&devC, vectorLength * sizeof(float));

  cudaMemcpy(devA, A, vectorLength * sizeof(float), cudaMemcpyDefault);
  cudaMemcpy(devB, B, vectorLength * sizeof(float), cudaMemcpyDefault);
  cudaMemset(devC, 0, vectorLength * sizeof(float));

  int threads = 256;
  int blocks = cuda::ceil_div(vectorLength, threads);
  vecAdd<<<blocks, threads>>>(devA, devB, devC, vectorLength);
  cudaDeviceSynchronize();

  cudaMemcpy(C, devC, vectorLength * sizeof(float), cudaMemcpyDefault);

  serialVectorAdd(A, B, comparisonResult, vectorLength);

  if (vecApproxEqual(comparisonResult, C, vectorLength)) {
    printf("Explicit Memory: CPU and GPU answers match\n");
  } else {
    printf("Explicit Memory: Error - CPU and GPU answers don't match\n");
  }

  cudaFree(devA);
  cudaFree(devB);
  cudaFree(devC);

  cudaFreeHost(A);
  cudaFreeHost(B);
  cudaFreeHost(C);
  free(comparisonResult);
}

int main(int argc, char **argv) {
  int vectorLength = 1024;
  if (argc >= 2) {
    vectorLength = atoi(argv[1]);
  }

  explicitMemExample(vectorLength);

  return 0;
}
