package Hawkeye
import chisel3._

class TypeDecode extends Module {
  val io = IO(new Bundle {
    val op = Input(UInt(7.W))

    val r = Output(Bool())
    val l = Output(Bool())
    val s = Output(Bool())
    val b = Output(Bool())
    val i = Output(Bool())
    val jr = Output(Bool())
    val j = Output(Bool())
    val lui = Output(Bool())
    val auipc = Output(Bool())
  })

  io.r := io.op === "b0110011".U
  io.l := io.op === "b0000011".U
  io.s := io.op === "b0100011".U
  io.b := io.op === "b1100011".U
  io.i := io.op === "b0010011".U
  io.jr := io.op === "b1100111".U
  io.j := io.op === "b1101111".U
  io.lui := io.op === "b0110111".U
  io.auipc := io.op === "b0010111".U
}