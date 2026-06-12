# Simple Benchmark

## simd, opt, unroll 4x, scaling_governor=performance

| runtime   | input  | user | sys | real | rate      | ratio  |
|:---------:|:------:|:----:|:---:|:----:|:---------:|:------:|
| wazero    | 16 GiB | 15.4 | 6.7 | 22.2 | 738 MiB/s |  946%  |
| iwasm     |  1 GiB | 12.6 | 0.5 | 13.2 |  78 MiB/s | (100%) |

## simd, opt, unroll 4x

| runtime   | input  | user | sys | real | rate      | ratio  |
|:---------:|:------:|:----:|:---:|:----:|:---------:|:------:|
| wazero    | 16 GiB | 17.9 | 7.7 | 25.7 | 638 MiB/s |  997%  |
| iwasm     |  1 GiB | 15.4 | 0.5 | 16.0 |  64 MiB/s | (100%) |

## simd, no-opt, unroll 4x

| runtime   | input  | user | sys | real | rate      | ratio  |
|:---------:|:------:|:----:|:---:|:----:|:---------:|:------:|
| wazero    | 16 GiB | 17.8 | 7.4 | 25.4 | 645 MiB/s |  800%  |
| iwasm     |  1 GiB | 12.3 | 0.4 | 12.7 |  81 MiB/s | (100%) |

## simd, no-opt

| runtime   | input  | user | sys | real | rate      | ratio  |
|:---------:|:------:|:----:|:---:|:----:|:---------:|:------:|
| wazero    | 16 GiB | 18.2 | 7.6 | 26.1 | 628 MiB/s |  778%  |
| iwasm     |  1 GiB | 12.3 | 0.4 | 12.7 |  81 MiB/s | (100%) |

## simd, opt

| runtime   | input  | user | sys | real | rate      | ratio  |
|:---------:|:------:|:----:|:---:|:----:|:---------:|:------:|
| wazero    | 16 GiB | 18.5 | 7.8 | 26.5 | 618 MiB/s |  787%  |
| iwasm     |  1 GiB | 12.5 | 0.4 | 13.0 |  79 MiB/s | (100%) |

## rot, no-opt

| runtime   | input  | user | sys | real | rate      | ratio  |
|:---------:|:------:|:----:|:---:|:----:|:---------:|:------:|
| wazero    | 16 GiB | 18.7 | 7.8 | 26.5 | 618 MiB/s |  781%  |
| iwasm     |  1 GiB | 12.3 | 0.4 | 12.9 |  79 MiB/s | (100%) |

## rot, opt

| runtime   | input  | user | sys | real | rate      | ratio  |
|:---------:|:------:|:----:|:---:|:----:|:---------:|:------:|
| wazero    | 16 GiB | 18.4 | 7.5 | 26.1 | 628 MiB/s |  795%  |
| iwasm     |  1 GiB | 12.6 | 0.3 | 13.0 |  79 MiB/s | (100%) |

## Environment Info

OS: alpine 3.23.4
CPU: Core i5-3427U 1.8 GHz, scaling_governor: schedutil(default)
RAM: 8 GiB(2x 4 GiB), SODIMM DDR 3 1600 MT/s(0.6ns)
