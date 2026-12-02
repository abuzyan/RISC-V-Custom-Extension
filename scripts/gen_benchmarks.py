#!/usr/bin/env python3
"""Generates RV32I software-baseline and custom-bitmanip hex programs."""

from pathlib import Path

OUT_DIR = Path("results")
OUT_DIR.mkdir(parents=True, exist_ok=True)

# 8 representative 32-bit benchmark vectors
TEST_VECTORS = [
    0x00000000,
    0x00000001,
    0x0000000F,
    0x00000028,
    0x000000FF,
    0x80000000,
    0xFFFFFFFF,
    0xAAAAAAAA,
]

# Register aliases
X0, RA, T0, T1, T2, S0, S1, A0 = 0, 1, 5, 6, 7, 8, 9, 10


def enc_r(funct7, rs2, rs1, funct3, rd, opcode=0b0110011):
    return (
        ((funct7 & 0x7F) << 25)
        | ((rs2 & 0x1F) << 20)
        | ((rs1 & 0x1F) << 15)
        | ((funct3 & 0x7) << 12)
        | ((rd & 0x1F) << 7)
        | (opcode & 0x7F)
    )


def enc_i(imm, rs1, funct3, rd, opcode=0b0010011):
    return (
        ((imm & 0xFFF) << 20)
        | ((rs1 & 0x1F) << 15)
        | ((funct3 & 0x7) << 12)
        | ((rd & 0x1F) << 7)
        | (opcode & 0x7F)
    )


def enc_s(imm, rs2, rs1, funct3=0b010, opcode=0b0100011):
    imm12 = imm & 0xFFF
    return (
        (((imm12 >> 5) & 0x7F) << 25)
        | ((rs2 & 0x1F) << 20)
        | ((rs1 & 0x1F) << 15)
        | ((funct3 & 0x7) << 12)
        | ((imm12 & 0x1F) << 7)
        | (opcode & 0x7F)
    )


def enc_b(offset, rs2, rs1, funct3, opcode=0b1100011):
    imm = offset & 0x1FFF
    b12 = (imm >> 12) & 0x1
    b11 = (imm >> 11) & 0x1
    b10_5 = (imm >> 5) & 0x3F
    b4_1 = (imm >> 1) & 0xF
    return (
        (b12 << 31)
        | (b10_5 << 25)
        | ((rs2 & 0x1F) << 20)
        | ((rs1 & 0x1F) << 15)
        | ((funct3 & 0x7) << 12)
        | (b4_1 << 8)
        | (b11 << 7)
        | (opcode & 0x7F)
    )


def enc_u(imm20, rd, opcode=0b0110111):
    return ((imm20 & 0xFFFFF) << 12) | ((rd & 0x1F) << 7) | (opcode & 0x7F)


def enc_j(offset, rd, opcode=0b1101111):
    imm = offset & 0x1FFFFF
    b20 = (imm >> 20) & 0x1
    b10_1 = (imm >> 1) & 0x3FF
    b11 = (imm >> 11) & 0x1
    b19_12 = (imm >> 12) & 0xFF
    return (
        (b20 << 31)
        | (b10_1 << 21)
        | (b11 << 20)
        | (b19_12 << 12)
        | ((rd & 0x1F) << 7)
        | (opcode & 0x7F)
    )


class MiniAssembler:
    def __init__(self):
        self.items = []  # ("label", name) or ("inst", op, args, text)

    def label(self, name):
        self.items.append(("label", name))

    def emit(self, op, args, text):
        self.items.append(("inst", op, args, text))

    def li(self, rd, val):
        val &= 0xFFFFFFFF
        upper = ((val + 0x800) >> 12) & 0xFFFFF
        lower = val & 0xFFF
        signed_lower = lower - 0x1000 if (lower & 0x800) else lower
        self.emit("lui", (rd, upper), f"lui x{rd}, 0x{upper:05x}")
        self.emit("addi", (rd, rd, signed_lower), f"addi x{rd}, x{rd}, {signed_lower}")

    def assemble(self):
        labels = {}
        pc = 0
        for item in self.items:
            if item[0] == "label":
                labels[item[1]] = pc
            else:
                pc += 4

        words = []
        listing = []
        pc = 0
        for item in self.items:
            if item[0] == "label":
                listing.append(f"{item[1]}:")
                continue
            _, op, a, text = item
            if op == "lui":
                w = enc_u(a[1], a[0])
            elif op == "addi":
                w = enc_i(a[2], a[1], 0b000, a[0])
            elif op == "andi":
                w = enc_i(a[2], a[1], 0b111, a[0])
            elif op == "slli":
                w = enc_i(a[2] & 0x1F, a[1], 0b001, a[0])
            elif op == "srli":
                w = enc_i(a[2] & 0x1F, a[1], 0b101, a[0])
            elif op == "add":
                w = enc_r(0b0000000, a[2], a[1], 0b000, a[0])
            elif op == "sw":
                w = enc_s(a[2], a[0], a[1])
            elif op == "beq":
                w = enc_b(labels[a[2]] - pc, a[1], a[0], 0b000)
            elif op == "bne":
                w = enc_b(labels[a[2]] - pc, a[1], a[0], 0b001)
            elif op == "blt":
                w = enc_b(labels[a[2]] - pc, a[1], a[0], 0b100)
            elif op == "jal":
                w = enc_j(labels[a[1]] - pc, a[0])
            elif op == "jalr":
                w = enc_i(a[2], a[1], 0b000, a[0], opcode=0b1100111)
            elif op == "pcnt":
                w = enc_r(0b0000000, 0, a[1], 0b000, a[0], opcode=0b0001011)
            elif op == "clz":
                w = enc_r(0b0000000, 0, a[1], 0b001, a[0], opcode=0b0001011)
            elif op == "ctz":
                w = enc_r(0b0000000, 0, a[1], 0b010, a[0], opcode=0b0001011)
            elif op == "ebreak":
                w = 0x00100073
            else:
                raise ValueError(f"Unknown op: {op}")
            words.append(w)
            listing.append(f"  0x{pc:04x}: {w:08x}    {text}")
            pc += 4
        return words, listing


def ref_pcnt(v):
    return bin(v & 0xFFFFFFFF).count("1")


def ref_clz(v):
    v &= 0xFFFFFFFF
    if v == 0:
        return 32
    return 32 - v.bit_length()


def ref_ctz(v):
    v &= 0xFFFFFFFF
    if v == 0:
        return 32
    return (v & -v).bit_length() - 1


def build_custom_program():
    asm = MiniAssembler()
    asm.emit("addi", (S1, X0, 0), "addi x9, x0, 0          # dmem base = 0")
    offset = 0
    for val in TEST_VECTORS:
        asm.li(S0, val)
        asm.emit("pcnt", (A0, S0), f"pcnt x10, x8            # 0x{val:08x}")
        asm.emit("sw", (A0, S1, offset), f"sw x10, {offset}(x9)")
        offset += 4
        asm.emit("clz", (A0, S0), f"clz  x10, x8")
        asm.emit("sw", (A0, S1, offset), f"sw x10, {offset}(x9)")
        offset += 4
        asm.emit("ctz", (A0, S0), f"ctz  x10, x8")
        asm.emit("sw", (A0, S1, offset), f"sw x10, {offset}(x9)")
        offset += 4
    asm.emit("ebreak", (), "ebreak")
    return asm.assemble()


def build_sw_program():
    asm = MiniAssembler()
    asm.emit("addi", (S1, X0, 0), "addi x9, x0, 0          # dmem base = 0")
    offset = 0
    for val in TEST_VECTORS:
        asm.li(S0, val)
        for fn in ("sw_pcnt", "sw_clz", "sw_ctz"):
            asm.emit("addi", (A0, S0, 0), f"addi x10, x8, 0         # arg = 0x{val:08x}")
            asm.emit("jal", (RA, fn), f"jal x1, {fn}")
            asm.emit("sw", (A0, S1, offset), f"sw x10, {offset}(x9)")
            offset += 4
    asm.emit("ebreak", (), "ebreak")

    # Software PCNT (RV32I)
    asm.label("sw_pcnt")
    asm.emit("addi", (T0, X0, 0), "addi x5, x0, 0")
    asm.label("sw_pcnt_loop")
    asm.emit("beq", (A0, X0, "sw_pcnt_done"), "beq x10, x0, sw_pcnt_done")
    asm.emit("andi", (T1, A0, 1), "andi x6, x10, 1")
    asm.emit("add", (T0, T0, T1), "add x5, x5, x6")
    asm.emit("srli", (A0, A0, 1), "srli x10, x10, 1")
    asm.emit("jal", (X0, "sw_pcnt_loop"), "jal x0, sw_pcnt_loop")
    asm.label("sw_pcnt_done")
    asm.emit("addi", (A0, T0, 0), "addi x10, x5, 0")
    asm.emit("jalr", (X0, RA, 0), "jalr x0, x1, 0")

    # Software CLZ (RV32I)
    asm.label("sw_clz")
    asm.emit("addi", (T0, X0, 0), "addi x5, x0, 0")
    asm.emit("addi", (T1, X0, 32), "addi x6, x0, 32")
    asm.label("sw_clz_loop")
    asm.emit("beq", (T0, T1, "sw_clz_done"), "beq x5, x6, sw_clz_done")
    asm.emit("blt", (A0, X0, "sw_clz_done"), "blt x10, x0, sw_clz_done")
    asm.emit("slli", (A0, A0, 1), "slli x10, x10, 1")
    asm.emit("addi", (T0, T0, 1), "addi x5, x5, 1")
    asm.emit("jal", (X0, "sw_clz_loop"), "jal x0, sw_clz_loop")
    asm.label("sw_clz_done")
    asm.emit("addi", (A0, T0, 0), "addi x10, x5, 0")
    asm.emit("jalr", (X0, RA, 0), "jalr x0, x1, 0")

    # Software CTZ (RV32I)
    asm.label("sw_ctz")
    asm.emit("addi", (T0, X0, 0), "addi x5, x0, 0")
    asm.emit("beq", (A0, X0, "sw_ctz_zero"), "beq x10, x0, sw_ctz_zero")
    asm.label("sw_ctz_loop")
    asm.emit("andi", (T2, A0, 1), "andi x7, x10, 1")
    asm.emit("bne", (T2, X0, "sw_ctz_done"), "bne x7, x0, sw_ctz_done")
    asm.emit("srli", (A0, A0, 1), "srli x10, x10, 1")
    asm.emit("addi", (T0, T0, 1), "addi x5, x5, 1")
    asm.emit("jal", (X0, "sw_ctz_loop"), "jal x0, sw_ctz_loop")
    asm.label("sw_ctz_zero")
    asm.emit("addi", (T0, X0, 32), "addi x5, x0, 32")
    asm.label("sw_ctz_done")
    asm.emit("addi", (A0, T0, 0), "addi x10, x5, 0")
    asm.emit("jalr", (X0, RA, 0), "jalr x0, x1, 0")

    return asm.assemble()


def main():
    cust_words, cust_asm = build_custom_program()
    sw_words, sw_asm = build_sw_program()

    (OUT_DIR / "prog_custom.hex").write_text(
        "\n".join(f"{w:08x}" for w in cust_words) + "\n"
    )
    (OUT_DIR / "prog_custom.asm").write_text("\n".join(cust_asm) + "\n")

    (OUT_DIR / "prog_sw.hex").write_text(
        "\n".join(f"{w:08x}" for w in sw_words) + "\n"
    )
    (OUT_DIR / "prog_sw.asm").write_text("\n".join(sw_asm) + "\n")

    expected = []
    for v in TEST_VECTORS:
        expected.extend([ref_pcnt(v), ref_clz(v), ref_ctz(v)])
    (OUT_DIR / "expected_results.hex").write_text(
        "\n".join(f"{e:08x}" for e in expected) + "\n"
    )

    print(f"Generated prog_custom.hex ({len(cust_words)} instructions)")
    print(f"Generated prog_sw.hex     ({len(sw_words)} instructions)")
    print(f"Generated expected_results.hex ({len(expected)} golden values)")


if __name__ == "__main__":
    main()