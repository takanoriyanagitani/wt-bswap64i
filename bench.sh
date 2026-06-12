#!/bin/bash

wsm=./bswap64.wasm
wsm=./opt.wasm

input1gb(){
  dd \
    if=/dev/zero \
    bs=1048576 \
    count=1024 \
    status=none
}

input16gb(){
  dd \
    if=/dev/zero \
    bs=1048576 \
    count=16384 \
    status=none
}

stat(){
  dd \
    of=/dev/null \
    bs=1048576 \
    status=progress
}

bench_wazero(){
  input16gb |
    \time -v wazero run "${wsm}" |
    stat
}

bench_iwasm(){
  input1gb |
    \time -v iwasm "${wsm}" |
    stat
}

bench_wazero
#bench_iwasm
