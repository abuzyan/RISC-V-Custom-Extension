  0x0000: 00000493    addi x9, x0, 0          # dmem base = 0
  0x0004: 00000437    lui x8, 0x00000
  0x0008: 00040413    addi x8, x8, 0
  0x000c: 0004050b    pcnt x10, x8            # 0x00000000
  0x0010: 00a4a023    sw x10, 0(x9)
  0x0014: 0004150b    clz  x10, x8
  0x0018: 00a4a223    sw x10, 4(x9)
  0x001c: 0004250b    ctz  x10, x8
  0x0020: 00a4a423    sw x10, 8(x9)
  0x0024: 00000437    lui x8, 0x00000
  0x0028: 00140413    addi x8, x8, 1
  0x002c: 0004050b    pcnt x10, x8            # 0x00000001
  0x0030: 00a4a623    sw x10, 12(x9)
  0x0034: 0004150b    clz  x10, x8
  0x0038: 00a4a823    sw x10, 16(x9)
  0x003c: 0004250b    ctz  x10, x8
  0x0040: 00a4aa23    sw x10, 20(x9)
  0x0044: 00000437    lui x8, 0x00000
  0x0048: 00f40413    addi x8, x8, 15
  0x004c: 0004050b    pcnt x10, x8            # 0x0000000f
  0x0050: 00a4ac23    sw x10, 24(x9)
  0x0054: 0004150b    clz  x10, x8
  0x0058: 00a4ae23    sw x10, 28(x9)
  0x005c: 0004250b    ctz  x10, x8
  0x0060: 02a4a023    sw x10, 32(x9)
  0x0064: 00000437    lui x8, 0x00000
  0x0068: 02840413    addi x8, x8, 40
  0x006c: 0004050b    pcnt x10, x8            # 0x00000028
  0x0070: 02a4a223    sw x10, 36(x9)
  0x0074: 0004150b    clz  x10, x8
  0x0078: 02a4a423    sw x10, 40(x9)
  0x007c: 0004250b    ctz  x10, x8
  0x0080: 02a4a623    sw x10, 44(x9)
  0x0084: 00000437    lui x8, 0x00000
  0x0088: 0ff40413    addi x8, x8, 255
  0x008c: 0004050b    pcnt x10, x8            # 0x000000ff
  0x0090: 02a4a823    sw x10, 48(x9)
  0x0094: 0004150b    clz  x10, x8
  0x0098: 02a4aa23    sw x10, 52(x9)
  0x009c: 0004250b    ctz  x10, x8
  0x00a0: 02a4ac23    sw x10, 56(x9)
  0x00a4: 80000437    lui x8, 0x80000
  0x00a8: 00040413    addi x8, x8, 0
  0x00ac: 0004050b    pcnt x10, x8            # 0x80000000
  0x00b0: 02a4ae23    sw x10, 60(x9)
  0x00b4: 0004150b    clz  x10, x8
  0x00b8: 04a4a023    sw x10, 64(x9)
  0x00bc: 0004250b    ctz  x10, x8
  0x00c0: 04a4a223    sw x10, 68(x9)
  0x00c4: 00000437    lui x8, 0x00000
  0x00c8: fff40413    addi x8, x8, -1
  0x00cc: 0004050b    pcnt x10, x8            # 0xffffffff
  0x00d0: 04a4a423    sw x10, 72(x9)
  0x00d4: 0004150b    clz  x10, x8
  0x00d8: 04a4a623    sw x10, 76(x9)
  0x00dc: 0004250b    ctz  x10, x8
  0x00e0: 04a4a823    sw x10, 80(x9)
  0x00e4: aaaab437    lui x8, 0xaaaab
  0x00e8: aaa40413    addi x8, x8, -1366
  0x00ec: 0004050b    pcnt x10, x8            # 0xaaaaaaaa
  0x00f0: 04a4aa23    sw x10, 84(x9)
  0x00f4: 0004150b    clz  x10, x8
  0x00f8: 04a4ac23    sw x10, 88(x9)
  0x00fc: 0004250b    ctz  x10, x8
  0x0100: 04a4ae23    sw x10, 92(x9)
  0x0104: 00100073    ebreak
