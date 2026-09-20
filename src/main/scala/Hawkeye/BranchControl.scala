package Hawkeye
import chisel3._
import chisel3.util._  


class BranchControl extends Module {
  val io = IO(new Bundle {
    val a = Input(UInt(32.W))
    val b = Input(UInt(32.W))
    val f3 = Input(UInt(3.W))
    val enable = Input(Bool())

    val taken = Output(Bool())
  })

  io.taken := false.B

  when(io.enable) {

    switch(io.f3) {
      is("b000".U) {
        io.taken := io.a === io.b
      }
      is("b001".U) {
        io.taken := io.a =/= io.b
      }
      is("b100".U) {
        io.taken := io.a.asSInt < io.b.asSInt
      }
      is("b101".U) {
        io.taken := io.a.asSInt >= io.b.asSInt
      }
      is("b110".U) {
        io.taken := io.a < io.b
      }
      is("b111".U) {
        io.taken := io.a >= io.b
      }
    }
  }
}