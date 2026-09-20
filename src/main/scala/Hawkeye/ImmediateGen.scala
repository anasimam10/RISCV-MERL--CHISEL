package Hawkeye
import chisel3._
import chisel3.util._

class LM_IO_Interface_ImmdValGen extends Bundle {
  val instr  = Input(UInt(32.W))
  val immd_se = Output(UInt(32.W))
}

class ImmediateGen extends Module {

  val io = IO(new LM_IO_Interface_ImmdValGen)

  val opcode = io.instr(6, 0)

  io.immd_se := 0.U

  switch(opcode) {

    // I-Type
    is("b0010011".U, "b0000011".U, "b1100111".U) {
      io.immd_se := Cat(
        Fill(20, io.instr(31)),
        io.instr(31, 20)
      )
    }

    // S-Type
    is("b0100011".U) {
      io.immd_se := Cat(
        Fill(20, io.instr(31)),
        io.instr(31, 25),
        io.instr(11, 7)
      )
    }

    // B-Type
    is("b1100011".U) {
      io.immd_se := Cat(
        Fill(19, io.instr(31)),
        io.instr(31),
        io.instr(7),
        io.instr(30, 25),
        io.instr(11, 8),
        0.U(1.W)
      )
    }

    // U-Type
    is("b0110111".U, "b0010111".U) {
      io.immd_se := Cat(
        io.instr(31, 12),
        0.U(12.W)
      )
    }
    // J-Type
    is("b1101111".U) {
      io.immd_se := Cat(
        Fill(12, io.instr(31)),
        io.instr(19, 12),
        io.instr(20),
        io.instr(30, 21),
        0.U(1.W)
      )
    }
  }
}