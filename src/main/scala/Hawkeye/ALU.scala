package Hawkeye
import chisel3._
import chisel3.util._
import AluOp._

class ALUIO extends Bundle with Config {
  val in_A   = Input(SInt(WLEN.W))
  val in_B   = Input(SInt(WLEN.W))
  val alu_Op = Input(UInt(AluOp_SIG_LEN.W))
  val out    = Output(SInt(WLEN.W))
}

class ALU extends Module with Config {

  val io = IO(new ALUIO)

  io.out := 0.S

  switch(io.alu_Op) {

    is(ALU_ADD) {
      io.out := io.in_A + io.in_B
    }

    is(ALU_SUB) {
      io.out := io.in_A - io.in_B
    }

    is(ALU_AND) {
      io.out := io.in_A & io.in_B
    }

    is(ALU_OR) {
      io.out := io.in_A | io.in_B
    }

    is(ALU_XOR) {
      io.out := io.in_A ^ io.in_B
    }

    is(ALU_SLT) {
      when(io.in_A < io.in_B) {
        io.out := 1.S
      }.otherwise {
        io.out := 0.S
      }
    }

    is(ALU_SLL) {
      io.out := (io.in_A.asUInt << io.in_B(4, 0)).asSInt
    }

    is(ALU_SLTU) {
      when(io.in_A.asUInt < io.in_B.asUInt) {
        io.out := 1.S
      }.otherwise {
        io.out := 0.S
      }
    }

    is(ALU_SRL) {
      io.out := (io.in_A.asUInt >> io.in_B(4, 0)).asSInt
    }

    is(ALU_SRA) {
      io.out := io.in_A >> io.in_B(4, 0)
    }
  }
}