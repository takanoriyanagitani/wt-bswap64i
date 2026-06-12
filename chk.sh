#!/bin/sh

wsm=./bswap64.wasm

input0(){
  printf ''
}

input1(){
  printf '0123 4567 89ab cdef' |
    xxd -r -ps
}

input2(){
  (
    printf '0123 4567 89ab cdef'
    printf 'cafe f00d beaf face'
  ) |
    xxd -r -ps
}

input3(){
  (
    printf '0123 4567 89ab cdef'
    printf 'cafe f00d beaf face'
    printf '0dbc 01dc feed 1010'
  ) |
    xxd -r -ps
}

input5(){
  (
    printf '0123 4567 89ab cdef'
    printf 'cafe f00d beaf face'
    printf '0dbc 01dc feed 1010'
    printf '2357 9bdf 1357 9bdf'
    printf '0246 8ace 3776 1985'
  ) |
    xxd -r -ps
}

invl5(){
  (
    printf '0123 4567 89ab cdef'
    printf 'cafe f00d beaf face'
    printf '0dbc 01dc feed 1010'
    printf '2357 9bdf 1357 9bdf'
    printf '0000'
  ) |
    xxd -r -ps
}


input5 |
  wazero run "${wsm}" |
  xxd
