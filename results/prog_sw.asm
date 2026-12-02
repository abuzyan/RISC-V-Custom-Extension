  0x0000: 00000493    addi x9, x0, 0          # dmem base = 0
  0x0004: 00000437    lui x8, 0x00000
  0x0008: 00040413    addi x8, x8, 0
  0x000c: 00040513    addi x10, x8, 0         # arg = 0x00000000
  0x0010: 158000ef    jal x1, sw_pcnt
  0x0014: 00a4a023    sw x10, 0(x9)
  0x0018: 00040513    addi x10, x8, 0         # arg = 0x00000000
  0x001c: 16c000ef    jal x1, sw_clz
  0x0020: 00a4a223    sw x10, 4(x9)
  0x0024: 00040513    addi x10, x8, 0         # arg = 0x00000000
  0x0028: 184000ef    jal x1, sw_ctz
  0x002c: 00a4a423    sw x10, 8(x9)
  0x0030: 00000437    lui x8, 0x00000
  0x0034: 00140413    addi x8, x8, 1
  0x0038: 00040513    addi x10, x8, 0         # arg = 0x00000001
  0x003c: 12c000ef    jal x1, sw_pcnt
  0x0040: 00a4a623    sw x10, 12(x9)
  0x0044: 00040513    addi x10, x8, 0         # arg = 0x00000001
  0x0048: 140000ef    jal x1, sw_clz
  0x004c: 00a4a823    sw x10, 16(x9)
  0x0050: 00040513    addi x10, x8, 0         # arg = 0x00000001
  0x0054: 158000ef    jal x1, sw_ctz
  0x0058: 00a4aa23    sw x10, 20(x9)
  0x005c: 00000437    lui x8, 0x00000
  0x0060: 00f40413    addi x8, x8, 15
  0x0064: 00040513    addi x10, x8, 0         # arg = 0x0000000f
  0x0068: 100000ef    jal x1, sw_pcnt
  0x006c: 00a4ac23    sw x10, 24(x9)
  0x0070: 00040513    addi x10, x8, 0         # arg = 0x0000000f
  0x0074: 114000ef    jal x1, sw_clz
  0x0078: 00a4ae23    sw x10, 28(x9)
  0x007c: 00040513    addi x10, x8, 0         # arg = 0x0000000f
  0x0080: 12c000ef    jal x1, sw_ctz
  0x0084: 02a4a023    sw x10, 32(x9)
  0x0088: 00000437    lui x8, 0x00000
  0x008c: 02840413    addi x8, x8, 40
  0x0090: 00040513    addi x10, x8, 0         # arg = 0x00000028
  0x0094: 0d4000ef    jal x1, sw_pcnt
  0x0098: 02a4a223    sw x10, 36(x9)
  0x009c: 00040513    addi x10, x8, 0         # arg = 0x00000028
  0x00a0: 0e8000ef    jal x1, sw_clz
  0x00a4: 02a4a423    sw x10, 40(x9)
  0x00a8: 00040513    addi x10, x8, 0         # arg = 0x00000028
  0x00ac: 100000ef    jal x1, sw_ctz
  0x00b0: 02a4a623    sw x10, 44(x9)
  0x00b4: 00000437    lui x8, 0x00000
  0x00b8: 0ff40413    addi x8, x8, 255
  0x00bc: 00040513    addi x10, x8, 0         # arg = 0x000000ff
  0x00c0: 0a8000ef    jal x1, sw_pcnt
  0x00c4: 02a4a823    sw x10, 48(x9)
  0x00c8: 00040513    addi x10, x8, 0         # arg = 0x000000ff
  0x00cc: 0bc000ef    jal x1, sw_clz
  0x00d0: 02a4aa23    sw x10, 52(x9)
  0x00d4: 00040513    addi x10, x8, 0         # arg = 0x000000ff
  0x00d8: 0d4000ef    jal x1, sw_ctz
  0x00dc: 02a4ac23    sw x10, 56(x9)
  0x00e0: 80000437    lui x8, 0x80000
  0x00e4: 00040413    addi x8, x8, 0
  0x00e8: 00040513    addi x10, x8, 0         # arg = 0x80000000
  0x00ec: 07c000ef    jal x1, sw_pcnt
  0x00f0: 02a4ae23    sw x10, 60(x9)
  0x00f4: 00040513    addi x10, x8, 0         # arg = 0x80000000
  0x00f8: 090000ef    jal x1, sw_clz
  0x00fc: 04a4a023    sw x10, 64(x9)
  0x0100: 00040513    addi x10, x8, 0         # arg = 0x80000000
  0x0104: 0a8000ef    jal x1, sw_ctz
  0x0108: 04a4a223    sw x10, 68(x9)
  0x010c: 00000437    lui x8, 0x00000
  0x0110: fff40413    addi x8, x8, -1
  0x0114: 00040513    addi x10, x8, 0         # arg = 0xffffffff
  0x0118: 050000ef    jal x1, sw_pcnt
  0x011c: 04a4a423    sw x10, 72(x9)
  0x0120: 00040513    addi x10, x8, 0         # arg = 0xffffffff
  0x0124: 064000ef    jal x1, sw_clz
  0x0128: 04a4a623    sw x10, 76(x9)
  0x012c: 00040513    addi x10, x8, 0         # arg = 0xffffffff
  0x0130: 07c000ef    jal x1, sw_ctz
  0x0134: 04a4a823    sw x10, 80(x9)
  0x0138: aaaab437    lui x8, 0xaaaab
  0x013c: aaa40413    addi x8, x8, -1366
  0x0140: 00040513    addi x10, x8, 0         # arg = 0xaaaaaaaa
  0x0144: 024000ef    jal x1, sw_pcnt
  0x0148: 04a4aa23    sw x10, 84(x9)
  0x014c: 00040513    addi x10, x8, 0         # arg = 0xaaaaaaaa
  0x0150: 038000ef    jal x1, sw_clz
  0x0154: 04a4ac23    sw x10, 88(x9)
  0x0158: 00040513    addi x10, x8, 0         # arg = 0xaaaaaaaa
  0x015c: 050000ef    jal x1, sw_ctz
  0x0160: 04a4ae23    sw x10, 92(x9)
  0x0164: 00100073    ebreak
sw_pcnt:
  0x0168: 00000293    addi x5, x0, 0
sw_pcnt_loop:
  0x016c: 00050a63    beq x10, x0, sw_pcnt_done
  0x0170: 00157313    andi x6, x10, 1
  0x0174: 006282b3    add x5, x5, x6
  0x0178: 00155513    srli x10, x10, 1
  0x017c: ff1ff06f    jal x0, sw_pcnt_loop
sw_pcnt_done:
  0x0180: 00028513    addi x10, x5, 0
  0x0184: 00008067    jalr x0, x1, 0
sw_clz:
  0x0188: 00000293    addi x5, x0, 0
  0x018c: 02000313    addi x6, x0, 32
sw_clz_loop:
  0x0190: 00628a63    beq x5, x6, sw_clz_done
  0x0194: 00054863    blt x10, x0, sw_clz_done
  0x0198: 00151513    slli x10, x10, 1
  0x019c: 00128293    addi x5, x5, 1
  0x01a0: ff1ff06f    jal x0, sw_clz_loop
sw_clz_done:
  0x01a4: 00028513    addi x10, x5, 0
  0x01a8: 00008067    jalr x0, x1, 0
sw_ctz:
  0x01ac: 00000293    addi x5, x0, 0
  0x01b0: 00050c63    beq x10, x0, sw_ctz_zero
sw_ctz_loop:
  0x01b4: 00157393    andi x7, x10, 1
  0x01b8: 00039a63    bne x7, x0, sw_ctz_done
  0x01bc: 00155513    srli x10, x10, 1
  0x01c0: 00128293    addi x5, x5, 1
  0x01c4: ff1ff06f    jal x0, sw_ctz_loop
sw_ctz_zero:
  0x01c8: 02000293    addi x5, x0, 32
sw_ctz_done:
  0x01cc: 00028513    addi x10, x5, 0
  0x01d0: 00008067    jalr x0, x1, 0
