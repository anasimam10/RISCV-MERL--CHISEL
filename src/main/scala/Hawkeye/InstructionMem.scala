package Hawkeye
import chisel3._
import chisel3.util._
import chisel3.util.experimental.loadMemoryFromFile

object InstMemConfig {
  val WLEN = 32
  val INST_MEM_LEN = 1024
}

class InstMemIO extends Bundle {
  import InstMemConfig._
  val addr = Input(UInt(WLEN.W))
  val inst = Output(UInt(WLEN.W))
}

class InstructionMem(initFile: String) extends Module {
  import InstMemConfig._
  val io = IO(new InstMemIO)

  val imem = Mem(INST_MEM_LEN, UInt(WLEN.W))

  loadMemoryFromFile(imem, initFile)
  
  io.inst := imem(io.addr >> 2)
}
