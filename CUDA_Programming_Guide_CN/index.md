# CUDA 编程指南

**版本**: v13.2

**版权**: © 2007-2026, NVIDIA Corporation & affiliates. All rights reserved.

---

## 目录

- [CUDA 编程指南](#cuda-编程指南)
  - [1. CUDA 简介](01_introduction/part1.md)
    - [1.1. 简介](01_introduction/1.1_introduction.md)
    - [1.2. 编程模型](01_introduction/1.2_programming_model.md)
    - [1.3. CUDA 平台](01_introduction/1.3_cuda_platform.md)
  - [2. 使用 CUDA 编程 GPU](02_basics/part2.md)
    - [2.1. CUDA C++ 简介](02_basics/2.1_intro_to_cuda_cpp.md)
    - [2.2. CUDA Python 简介](02_basics/2.2_intro_to_cuda_python.md)
    - [2.3. 编写 CUDA SIMT 内核](02_basics/2.3_writing_simt_kernels.md)
    - [2.4. 编写 Tile 内核](02_basics/2.4_writing_tile_kernels.md)
    - [2.5. 异步执行](02_basics/2.5_asynchronous_execution.md)
    - [2.6. 统一内存和系统内存](02_basics/2.6_unified_and_system_memory.md)
    - [2.7. NVCC：NVIDIA CUDA 编译器](02_basics/2.7_nvcc.md)
  - [3. 高级 CUDA](03_advanced/part3.md)
    - [3.1. 高级 CUDA API 和特性](03_advanced/3.1_advanced_host_programming.md)
    - [3.2. 高级内核编程](03_advanced/3.2_advanced_kernel_programming.md)
    - [3.3. CUDA 驱动 API](03_advanced/3.3_driver_api.md)
    - [3.4. 多 GPU 系统编程](03_advanced/3.4_multi_gpu_systems.md)
    - [3.5. CUDA 特性概览](03_advanced/3.5_feature_survey.md)
  - [4. CUDA 特性](04_special_topics/part4.md)
    - [4.1. 统一内存](04_special_topics/4.1_unified_memory.md)
    - [4.2. CUDA 图](04_special_topics/4.2_cuda_graphs.md)
    - [4.3. 流有序内存分配器](04_special_topics/4.3_stream_ordered_memory_allocation.md)
    - [4.4. 协作组](04_special_topics/4.4_cooperative_groups.md)
    - [4.5. 程序化依赖启动和同步](04_special_topics/4.5_programmatic_dependent_launch.md)
    - [4.6. Green Contexts](04_special_topics/4.6_green_contexts.md)
    - [4.7. 懒加载](04_special_topics/4.7_lazy_loading.md)
    - [4.8. 错误日志管理](04_special_topics/4.8_error_log_management.md)
    - [4.9. 异步屏障](04_special_topics/4.9_async_barriers.md)
    - [4.10. 管道](04_special_topics/4.10_pipelines.md)
    - [4.11. 异步数据拷贝](04_special_topics/4.11_async_copies.md)
    - [4.12. 使用集群启动控制的工作窃取](04_special_topics/4.12_cluster_launch_control.md)
    - [4.13. L2 缓存控制](04_special_topics/4.13_l2_cache_control.md)
    - [4.14. 内存同步域](04_special_topics/4.14_memory_sync_domains.md)
    - [4.15. 进程间通信](04_special_topics/4.15_inter_process_communication.md)
    - [4.16. 虚拟内存管理](04_special_topics/4.16_virtual_memory_management.md)
    - [4.17. 扩展 GPU 内存](04_special_topics/4.17_extended_gpu_memory.md)
    - [4.18. CUDA 动态并行](04_special_topics/4.18_dynamic_parallelism.md)
    - [4.19. CUDA 与 API 的互操作性](04_special_topics/4.19_graphics_interop.md)
    - [4.20. 驱动入口点访问](04_special_topics/4.20_driver_entry_point_access.md)
  - [5. 技术附录](05_appendices/part5.md)
    - [5.1. 计算能力](05_appendices/5.1_compute_capabilities.md)
    - [5.2. CUDA 环境变量](05_appendices/5.2_environment_variables.md)
    - [5.3. C++ 语言支持](05_appendices/5.3_cpp_language_support.md)
    - [5.4. C/C++ 语言扩展](05_appendices/5.4_cpp_language_extensions.md)
    - [5.5. 浮点计算](05_appendices/5.5_mathematical_functions.md)
    - [5.6. 设备可调用 API 和内联函数](05_appendices/5.6_device_callable_apis.md)
    - [5.7. CUDA C++ 内存模型](05_appendices/5.7_cuda_cpp_memory_model.md)
    - [5.8. CUDA C++ 执行模型](05_appendices/5.8_cuda_cpp_execution_model.md)
  - [6. 声明](notices.md)

---

## 关于本指南

**CUDA 和 CUDA 编程指南**

CUDA 是 NVIDIA 开发的并行计算平台和编程模型，通过利用 GPU 的强大能力，实现计算性能的大幅提升。它允许开发者加速计算密集型应用程序，广泛应用于深度学习、科学计算和高性能计算（HPC）等领域。

本 CUDA 编程指南是关于 CUDA 编程模型以及如何使用 CUDA 平台在 GPU 上编写代码的官方、全面的资源。本指南涵盖了从 CUDA 编程模型和 CUDA 平台到语言扩展的详细内容，以及如何利用特定硬件和软件特性。本指南为新手开发者提供了学习 CUDA 的途径，同时也为开发者构建 CUDA 应用程序提供了必要的参考资源。

**本指南的组织结构**

即使对于主要使用库、框架或领域特定语言（DSL）的开发者，了解 CUDA 编程模型以及 GPU 如何执行代码也是有价值的，这有助于理解抽象层背后发生的事情。本指南从 CUDA 编程模型章节开始，该章节不涉及任何特定编程语言，适用于任何想要了解 GPU 和 GPU 代码执行概念的人，即使他们不是开发者。

本指南分为五个主要部分：

- **第一部分：简介和编程模型抽象**
  - 语言无关的 CUDA 编程模型概述以及 CUDA 平台的简要介绍。
  - 本部分适用于任何想要了解 GPU 和 GPU 代码执行概念的人，即使他们不是开发者。

- **第二部分：使用 CUDA 编程 GPU**
  - 使用 CUDA C++ 编程 GPU 的基础知识。
  - 本部分适用于任何想要开始 GPU 编程的人。
  - 本部分是教学性质的，而非完整的，教授 CUDA 编程中最重要和最常见的部分，包括一些常见的性能考虑。

- **第三部分：高级 CUDA**
  - 介绍 CUDA 的一些更高级的特性，这些特性可以实现细粒度控制并提供更多最大化性能的机会，包括在单个应用程序中使用多个 GPU。
  - 本部分最后是对第四部分涵盖特性的概览，简要介绍每个特性的目的和功能，按开发者何时以及为何可能发现每个特性有用进行排序。

- **第四部分：CUDA 特性**
  - 本部分包含对特定 CUDA 特性的完整介绍，如 CUDA 图、动态并行、与图形 API 的互操作性以及统一内存。
  - 本部分应在需要了解特定 CUDA 特性的完整情况时查阅。在可能的情况下，本部分涵盖的特性已在前面部分进行了介绍和说明。

- **第五部分：技术附录**
  - 技术附录提供了 CUDA 的 C++ 高级语言支持、硬件特定规格和其他技术规格的参考文档。
  - 本部分作为元素语法、语义和技术行为的特定描述的技术参考。

第一至三部分为 CUDA 新手开发者提供了引导式学习体验，但也为任何经验水平的 CUDA 开发者提供了有用的见解和更新信息。

第四和五部分提供了关于特定特性和详细主题的大量信息，旨在为开发者在编写 CUDA 应用程序时需要了解更多细节时提供精心组织、有序的参考。