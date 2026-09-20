package Hawkeye
import chisel3._

object ISel {
  val I = "b000".U(3.W)
  val S = "b001".U(3.W)
  val B = "b010".U(3.W)
  val U = "b011".U(3.W)
  val J = "b100".U(3.W)
}

class ImmediateSelect extends Module {
  val io = IO(new Bundle {
    val i = Input(Bool())
    val l = Input(Bool())
    val s = Input(Bool())
    val b = Input(Bool())
    val jr = Input(Bool())
    val j = Input(Bool())
    val lui = Input(Bool())
    val auipc = Input(Bool())

    val sel = Output(UInt(3.W))
  })

  io.sel := ISel.I

  when(io.i || io.l || io.jr) {
    io.sel := ISel.I
  }.elsewhen(io.s) {
    io.sel := ISel.S
  }.elsewhen(io.b) {
    io.sel := ISel.B
  }.elsewhen(io.lui || io.auipc) {
    io.sel := ISel.U
  }.elsewhen(io.j) {
    io.sel := ISel.J
  }
}