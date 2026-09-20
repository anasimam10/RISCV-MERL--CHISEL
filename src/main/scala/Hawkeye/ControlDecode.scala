package Hawkeye
import chisel3._

class ControlDecode extends Module {
  val io = IO(new Bundle {
    val r = Input(Bool())
    val l = Input(Bool())
    val s = Input(Bool())
    val b = Input(Bool())
    val i = Input(Bool())
    val jr = Input(Bool())
    val j = Input(Bool())
    val lui = Input(Bool())
    val auipc = Input(Bool())

    val memW = Output(Bool())
    val memR = Output(Bool())
    val regW = Output(Bool())
    val memToReg = Output(Bool())
    val branch = Output(Bool())

    val bImm = Output(Bool())

    val aSel = Output(UInt(2.W))
    val bSel = Output(Bool())

    val link = Output(Bool())
  })

  io.memW := false.B
  io.memR := false.B
  io.regW := false.B
  io.memToReg := false.B
  io.branch := false.B

  io.bImm := false.B

  io.aSel := ASel.RS1
  io.bSel := BSel.RS2

  io.link := false.B

  when(io.r) {
    io.regW := true.B
    io.aSel := ASel.RS1
    io.bSel := BSel.RS2
  }
  .elsewhen(io.l) {
    io.regW := true.B
    io.memR := true.B
    io.memToReg := true.B
    io.aSel := ASel.RS1
    io.bSel := BSel.IMM
  }
  .elsewhen(io.s) {
    io.memW := true.B
    io.aSel := ASel.RS1
    io.bSel := BSel.IMM
  }
  .elsewhen(io.b) {
    io.branch := true.B
    io.bImm := true.B
    io.aSel := ASel.RS1
    io.bSel := BSel.RS2
  }
  .elsewhen(io.i) {
    io.regW := true.B
    io.aSel := ASel.RS1
    io.bSel := BSel.IMM
  }
  .elsewhen(io.jr) {
    io.regW := true.B
    io.link := true.B
    io.aSel := ASel.RS1
    io.bSel := BSel.IMM
  }
  .elsewhen(io.j) {
    io.regW := true.B
    io.link := true.B
    io.aSel := ASel.PC
    io.bSel := BSel.IMM
  }
  .elsewhen(io.lui) {
    io.regW := true.B
    io.aSel := ASel.ZERO
    io.bSel := BSel.IMM
  }
  .elsewhen(io.auipc) {
    io.regW := true.B
    io.aSel := ASel.PC
    io.bSel := BSel.IMM
  }
}