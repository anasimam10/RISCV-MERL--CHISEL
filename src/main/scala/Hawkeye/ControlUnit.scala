package Hawkeye
import chisel3._

class ControlUnit extends Module {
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

  val td = Module(new TypeDecode)

  td.io.op := io.op

  io.r := td.io.r
  io.l := td.io.l
  io.s := td.io.s
  io.b := td.io.b
  io.i := td.io.i
  io.jr := td.io.jr
  io.j := td.io.j
  io.lui := td.io.lui
  io.auipc := td.io.auipc
}