package Hawkeye
import chisel3._

object BSel {
  val RS2 = false.B
  val IMM = true.B
}

class OperandB extends Module {
  val io = IO(new Bundle {
    val rs2 = Input(UInt(32.W))
    val imm = Input(UInt(32.W))

    val sel = Input(Bool())
    val y = Output(UInt(32.W))
  })

  io.y := Mux(io.sel, io.imm, io.rs2)
}