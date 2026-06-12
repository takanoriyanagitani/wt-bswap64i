(module

  (import "wasi_snapshot_preview1" "proc_exit" (func $proc_exit (param i32)))

  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))

  (global $STDIN i32 (i32.const 0))
  (global $STDOUT i32 (i32.const 1))
  (global $STDERR i32 (i32.const 2))

  (global $READ_BUF_SIZE i32 (i32.const 32768))

  (global $FD_READ_IOVEC_PTR i32 (i32.const 0x0001_0000))
  (global $FD_READ_IOBUF_PTR i32 (i32.const 0x0002_0000))
  (global $FD_READ_BREAD_PTR i32 (i32.const 0x0003_0000))

  (global $FD_WRIT_IOVEC_PTR i32 (i32.const 0x0004_0000))
  (global $FD_WRIT_IOBUF_PTR i32 (i32.const 0x0005_0000))
  (global $FD_WRIT_BWRIT_PTR i32 (i32.const 0x0006_0000))

  (memory (export "memory") 7)

  (func $fd2buf
    (param $fd i32)
    (param $iovec_ptr i32)
    (param $iobuf_ptr i32)
    (param $bread_ptr i32)

    (param $len i32)

    (result i32)

    ;; result:
    ;;   - 0 on EOF
    ;;   - <0 on error
    ;;   - >0 when some data read

    ;; setup the iovec
    local.get $iovec_ptr
    local.get $iobuf_ptr
    i32.store
    local.get $iovec_ptr
    local.get $len
    i32.store offset=4

    local.get $fd
    local.get $iovec_ptr
    i32.const 1 ;; single buffer
    local.get $bread_ptr
    call $fd_read
    i32.const 0
    i32.ne
    if
      i32.const 1
      call $proc_exit
      i32.const -1
      return
    end

    local.get $bread_ptr
    i32.load
  )

  (func $fd2buf_read_full_or_eof
    (param $fd i32)
    (param $iovec_ptr i32)
    (param $iobuf_ptr i32)
    (param $bread_ptr i32)

    (param $len i32)

    (result i32)

    (local $bytes_read_cur i32)
    (local $bytes_read_tot i32)

    (local $bytes2read i32)

    (local $ptr2 i32)

    i32.const 0
    local.tee $bytes_read_cur
    local.set $bytes_read_tot

    loop
      ;; compute the bytes to read
      local.get $len
      local.get $bytes_read_tot
      i32.sub
      local.tee $bytes2read
      i32.const 0
      i32.eq
      ;; fully read -> return len
      if
        local.get $len
        return
      end

      ;; compute the ptr
      local.get $iobuf_ptr
      local.get $bytes_read_tot
      i32.add
      local.set $ptr2

      ;; read
      local.get $fd
      local.get $iovec_ptr
      local.get $ptr2
      local.get $bread_ptr
      local.get $bytes2read
      call $fd2buf
      local.tee $bytes_read_cur
      i32.const 0
      i32.eq
      ;; return on EOF
      if
        local.get $bytes_read_tot
        return
      end

      ;; update the tot
      local.get $bytes_read_tot
      local.get $bytes_read_cur
      i32.add
      local.set $bytes_read_tot

      br 0
    end

    unreachable
  )

  (func $stdin2buf (result i32)
    ;; result:
    ;;   - 0: on no data
    ;;   - >0: number of i64
    ;;   - <0: error

    (local $ret i32)

    global.get $STDIN
    global.get $FD_READ_IOVEC_PTR
    global.get $FD_READ_IOBUF_PTR
    global.get $FD_READ_BREAD_PTR
    global.get $READ_BUF_SIZE
    call $fd2buf_read_full_or_eof
    local.tee $ret
    i32.const 0
    i32.eq
    if
      i32.const 0
      return
    end

    local.get $ret
    i32.const 0
    i32.lt_s
    if
      i32.const -1
      return
    end

    local.get $ret
    i32.const 3
    i32.shr_u
  )

  (func $rdr2wtr_copy (param $cnt i32) (result i32)
    global.get $FD_WRIT_IOBUF_PTR
    global.get $FD_READ_IOBUF_PTR
    local.get $cnt
    i32.const 3
    i32.shl
    memory.copy
    local.get $cnt
  )


  (func $bswap_simd (param $cnt i32) (result i32)
    (local $ptr i32)
    (local $eptr i32)
    (local $optr i32)

    (local $original v128)
    (local $tmp v128)

    ;; compute the end ptr
    global.get $FD_READ_IOBUF_PTR
    local.get $cnt ;; num of i64
    i32.const 3
    i32.shl
    i32.add
    local.set $eptr

    global.get $FD_READ_IOBUF_PTR
    local.set $ptr

    global.get $FD_WRIT_IOBUF_PTR
    local.set $optr

    loop
      local.get $eptr
      local.get $ptr
      i32.le_u
      if
        local.get $cnt
        return
      end

      ;; swap
      local.get $ptr
      v128.load
      local.tee $original
      local.get $original
      ;;            [0][1][2][3][4][5][6][7] [8][9][a][b][c][d][e][f]
      i8x16.shuffle 7 6 5 4 3 2 1 0 15 14 13 12 11 10 9 8
      local.set $tmp

      ;; save
      local.get $optr
      local.get $tmp
      v128.store

      local.get $ptr
      i32.const 16
      i32.add
      local.set $ptr

      local.get $optr
      i32.const 16
      i32.add
      local.set $optr

      br 0
    end

    unreachable
  )

  (func $bswap64v128 (param $v v128) (result v128)
    local.get $v
    local.get $v
    i8x16.shuffle 7 6 5 4 3 2 1 0 15 14 13 12 11 10 9 8
  )

  (func $bswap_simd_unroll4x (param $cnt i32) (result i32)
    (local $ptr i32)
    (local $eptr i32)
    (local $optr i32)

    (local $tmp0 v128)
    (local $tmp1 v128)
    (local $tmp2 v128)
    (local $tmp3 v128)

    ;; compute the end ptr
    global.get $FD_READ_IOBUF_PTR
    local.get $cnt ;; num of i64
    i32.const 3
    i32.shl
    i32.add
    local.set $eptr

    global.get $FD_READ_IOBUF_PTR
    local.set $ptr

    global.get $FD_WRIT_IOBUF_PTR
    local.set $optr

    loop
      local.get $eptr
      local.get $ptr
      i32.le_u
      if
        local.get $cnt
        return
      end

      ;; swap
      ;;;; v0
      local.get $ptr
      v128.load offset=0
      call $bswap64v128
      local.set $tmp0
      ;;;; v1
      local.get $ptr
      v128.load offset=16
      call $bswap64v128
      local.set $tmp1
      ;;;; v2
      local.get $ptr
      v128.load offset=32
      call $bswap64v128
      local.set $tmp2
      ;;;; v3
      local.get $ptr
      v128.load offset=48
      call $bswap64v128
      local.set $tmp3

      ;; save
      ;;;; v0
      local.get $optr
      local.get $tmp0
      v128.store offset=0
      ;;;; v1
      local.get $optr
      local.get $tmp1
      v128.store offset=16
      ;;;; v2
      local.get $optr
      local.get $tmp2
      v128.store offset=32
      ;;;; v3
      local.get $optr
      local.get $tmp3
      v128.store offset=48

      local.get $ptr
      i32.const 64
      i32.add
      local.set $ptr

      local.get $optr
      i32.const 64
      i32.add
      local.set $optr

      br 0
    end

    unreachable
  )

  (func $bswap_rot (param $cnt i32) (result i32)
    (local $ptr i32)
    (local $eptr i32)
    (local $optr i32)

    (local $original i64)
    (local $tmp i64)

    ;; compute the end ptr
    global.get $FD_READ_IOBUF_PTR
    local.get $cnt
    i32.const 3
    i32.shl
    i32.add
    local.set $eptr

    global.get $FD_READ_IOBUF_PTR
    local.set $ptr

    global.get $FD_WRIT_IOBUF_PTR
    local.set $optr

    loop
      local.get $eptr
      local.get $ptr
      i32.le_u
      if
        local.get $cnt
        return
      end

      ;; swap
      local.get $ptr
      i64.load
      local.tee $original ;; 0xPpQq RrSs XxYy ZzWw (original)
                          ;; 0xWwZz YyXx SsRr QqPp (goal)
      i64.const 0x00ff_00ff_00ff_00ff
      i64.and             ;; 0x00Qq 00Ss 00Yy 00Ww
      i64.const 8
      i64.shl             ;; 0xQq00 Ss00 Yy00 Ww00
      local.get $original
      i64.const 0xff00_ff00_ff00_ff00
      i64.and             ;; 0xPp00 Rr00 Xx00 Zz00
      i64.const 8
      i64.shr_u           ;; 0x00Pp 00Rr 00Xx 00Zz
      i64.or              ;; 0xQqPp SsRr YyXx WwZz
      local.tee $tmp      ;; 0xQqPp SsRr YyXx WwZz
      i64.const 16
      i64.rotl            ;; 0xSsRr YyXx WwZz QqPp
      i64.const 0x0000_ffff_0000_ffff
      i64.and             ;; 0x0000 YyXx 0000 QpPp
      local.get $tmp      ;; 0xQqPp SsRr YyXx WwZz
      i64.const 16
      i64.rotr            ;; 0xWwZz QqPp SsRr YyXx
      i64.const 0xffff_0000_ffff_0000
      i64.and             ;; 0xWwZz 0000 SsRr 0000
      i64.or              ;; 0xWwZz YyXx SsRr QpPp
      local.set $tmp

      ;; save
      local.get $optr
      local.get $tmp
      i64.store

      local.get $ptr
      i32.const 8
      i32.add
      local.set $ptr

      local.get $optr
      i32.const 8
      i32.add
      local.set $optr

      br 0
    end

    unreachable
  )

  (func $buf2stdout (param $cnt i32) (result i32)
    (local $bcnt i32)

    ;; compute the byte count
    local.get $cnt
    i32.const 3
    i32.shl
    local.set $bcnt

    ;; setup the iovec
    global.get $FD_WRIT_IOVEC_PTR
    global.get $FD_WRIT_IOBUF_PTR
    i32.store
    global.get $FD_WRIT_IOVEC_PTR
    local.get $bcnt
    i32.store offset=4

    global.get $STDOUT
    global.get $FD_WRIT_IOVEC_PTR
    i32.const 1 ;; single buffer
    global.get $FD_WRIT_BWRIT_PTR
    call $fd_write
    i32.const 0
    i32.ne
    if
      i32.const 1
      call $proc_exit
      i32.const 0
      return
    end

    global.get $FD_WRIT_BWRIT_PTR
    i32.load
    local.get $bcnt
    i32.ne
    if
      i32.const 1
      call $proc_exit
      i32.const 0
      return
    end

    local.get $cnt
  )

  (func $main (export "_start")
    loop
      call $stdin2buf
      ;;call $bswap_rot
      ;;call $bswap_simd
      call $bswap_simd_unroll4x
      call $buf2stdout
      i32.const 0
      i32.eq
      if
        return
      end

      br 0
    end

    unreachable
  )

)
