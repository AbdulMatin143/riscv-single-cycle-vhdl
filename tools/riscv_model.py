"""
Tiny assembler + reference model for the supported RISC-V subset.

Supported: add, sub, and, or, addi, andi, ori, lw, sw

    python riscv_model.py          # prints machine code and expected results
"""
import re

R_TYPE = {"add": (0b0000000, 0b000), "sub": (0b0100000, 0b000),
          "and": (0b0000000, 0b111), "or": (0b0000000, 0b110)}
I_TYPE = {"addi": 0b000, "andi": 0b111, "ori": 0b110}

PROGRAMS = {
    1: ["addi x1, x0, 5", "addi x2, x0, 10", "addi x3, x0, 7",
        "add x4, x1, x2", "add x5, x4, x3"],
    2: ["addi x1, x0, 12", "addi x2, x0, 10", "and x3, x1, x2", "or x4, x1, x2"],
    3: ["addi x1, x0, 20", "addi x2, x1, -5", "andi x3, x1, 0x0F", "ori x4, x2, 0x01"],
    4: ["addi x1, x0, 8", "addi x2, x0, 42", "sw x2, 0(x1)",
        "addi x1, x1, -3", "lw x3, 3(x1)"],
}


def reg(s):
    return int(s.strip().lstrip("x"))


def assemble(line):
    op, rest = line.split(None, 1)
    args = [a.strip() for a in rest.split(",")]
    if op in R_TYPE:
        f7, f3 = R_TYPE[op]
        rd, rs1, rs2 = map(reg, args)
        return (f7 << 25) | (rs2 << 20) | (rs1 << 15) | (f3 << 12) | (rd << 7) | 0b0110011
    if op in I_TYPE:
        rd, rs1 = reg(args[0]), reg(args[1])
        imm = int(args[2], 0) & 0xFFF
        return (imm << 20) | (rs1 << 15) | (I_TYPE[op] << 12) | (rd << 7) | 0b0010011
    m = re.match(r"(-?\w+)\((x\d+)\)", args[1])
    imm, rs1 = int(m.group(1), 0) & 0xFFF, reg(m.group(2))
    if op == "lw":
        return (imm << 20) | (rs1 << 15) | (0b010 << 12) | (reg(args[0]) << 7) | 0b0000011
    if op == "sw":
        rs2 = reg(args[0])
        return (((imm >> 5) & 0x7F) << 25) | (rs2 << 20) | (rs1 << 15) | (0b010 << 12) \
            | ((imm & 0x1F) << 7) | 0b0100011
    raise ValueError(op)


def sext12(v):
    return v - 0x1000 if v & 0x800 else v


def run(words):
    x = [0] * 32
    mem = bytearray(64)
    for w in words:
        op, rd, f3 = w & 0x7F, (w >> 7) & 0x1F, (w >> 12) & 7
        rs1, rs2, f7 = (w >> 15) & 0x1F, (w >> 20) & 0x1F, w >> 25
        a = x[rs1]
        if op == 0b0110011:
            b = x[rs2]
            r = {0b000: (a - b) if f7 == 0b0100000 else (a + b), 0b111: a & b, 0b110: a | b}[f3]
        elif op == 0b0010011:
            b = sext12(w >> 20)
            r = {0b000: a + b, 0b111: a & b, 0b110: a | b}[f3]
        elif op == 0b0000011:
            addr = (a + sext12(w >> 20)) & 0x3F
            r = int.from_bytes(mem[addr:addr + 4], "little")
        elif op == 0b0100011:
            imm = sext12(((w >> 25) << 5) | ((w >> 7) & 0x1F))
            addr = (a + imm) & 0x3F
            mem[addr:addr + 4] = (x[rs2] & 0xFFFFFFFF).to_bytes(4, "little")
            continue
        if rd:
            x[rd] = r & 0xFFFFFFFF
    return x, mem


if __name__ == "__main__":
    for n, prog in PROGRAMS.items():
        words = [assemble(l) for l in prog]
        x, mem = run(words)
        print(f"Code {n}")
        for l, w in zip(prog, words):
            print(f"  {w:08X}   {l}")
        print("  result: " + ", ".join(f"x{i}={x[i]}" for i in range(1, 6) if x[i]))
