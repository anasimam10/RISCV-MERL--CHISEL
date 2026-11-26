package Hawkeye

import chisel3._
import chisel3.util._

class DataMemory extends Module {

  import CacheConfig._

  val io = IO(new Bundle {
    val req = Input(Bool())
    val write = Input(Bool())
    val addr = Input(UInt(AddressBits.W))
    val wdata = Input(UInt(WordBits.W))

    val blockData = Output(Vec(WordsPerBlock, UInt(WordBits.W)))
    val respValid = Output(Bool())
  })

  // Main memory
  val memory = SyncReadMem(MemoryWords, UInt(WordBits.W))

  val blockIndex = io.addr(BlockOffsetBits + MemoryIndexBits - 1, BlockOffsetBits)
  val wordIndex = io.addr(BlockOffsetBits - 1, ByteOffsetBits)

  val blockStart = Cat(blockIndex, 0.U(WordOffsetBits.W))
  val wordAddress = Cat(blockIndex, wordIndex)

  val writeEnable = io.req && io.write
  val readEnable = io.req && !io.write

  when(writeEnable) {
    memory.write(wordAddress, io.wdata)
  }

  // Read all four words 
  for (i <- 0 until WordsPerBlock) {
    io.blockData(i) := memory.read(blockStart + i.U, readEnable)
  }

  io.respValid := RegNext(readEnable, false.B)
}