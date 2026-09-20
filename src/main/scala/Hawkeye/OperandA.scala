package Hawkeye
import chisel3._

object ASel {
  val RS1 = "b00".U(2.W)
  val PC = "b01".U(2.W)
  val ZERO = "b10".U(2.W)
}

class OperandA extends Module {
  val io = IO(new Bundle {
    val rs1 = Input(UInt(32.W))
    val pc = Input(UInt(32.W))

    val j = Input(Bool())
    val jr = Input(Bool())
    val lui = Input(Bool())
    val auipc = Input(Bool())

    val sel = Output(UInt(2.W))
    val y = Output(UInt(32.W))
  })

  io.sel := ASel.RS1
  io.y := io.rs1

  when(io.j || io.auipc) {
    io.sel := ASel.PC
    io.y := io.pc
  }

  when(io.lui) {
    io.sel := ASel.ZERO
    io.y := 0.U
  }

  when(io.jr) {
    io.sel := ASel.RS1
    io.y := io.rs1
  }
}