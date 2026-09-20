package Hawkeye
import chisel3._

object NSel {
  val PC4 = "b00".U(2.W)
  val TARGET = "b01".U(2.W)
  val JR = "b10".U(2.W)
}

class NextPcSelect extends Module {
  val io = IO(new Bundle {
    val taken = Input(Bool())
    val j = Input(Bool())
    val jr = Input(Bool())

    val sel = Output(UInt(2.W))
  })

  io.sel := NSel.PC4

  when(io.taken || io.j) {
    io.sel := NSel.TARGET
  }

  when(io.jr) {
    io.sel := NSel.JR
  }
}