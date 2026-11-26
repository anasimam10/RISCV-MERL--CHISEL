package Hawkeye

import chisel3._
import chisel3.util._

class DirectMappedCache extends Module {

  import CacheConfig._

  val io = IO(new Bundle {
    val lookupAddr = Input(UInt(AddressBits.W))
    val hit = Output(Bool())
    val readData = Output(UInt(WordBits.W))

    val fill = Input(Bool())
    val fillAddr = Input(UInt(AddressBits.W))
    val fillData = Input(Vec(WordsPerBlock, UInt(WordBits.W)))

    val writeEnable = Input(Bool())
    val writeAddr = Input(UInt(AddressBits.W))
    val writeData = Input(UInt(WordBits.W))
  })

  val validArray = RegInit(
    VecInit(Seq.fill(NumLines)(false.B))
  )

  val tagArray = RegInit(
    VecInit(Seq.fill(NumLines)(0.U(TagBits.W)))
  )

  val dataArray = RegInit(
    VecInit(Seq.fill(NumLines) {
      VecInit(Seq.fill(WordsPerBlock)(0.U(WordBits.W)))
    })
  )

  val index = io.lookupAddr(BlockOffsetBits + IndexBits - 1, BlockOffsetBits)
  val tag = io.lookupAddr(AddressBits - 1, BlockOffsetBits + IndexBits)
  val word = io.lookupAddr(BlockOffsetBits - 1, ByteOffsetBits)

  io.hit := validArray(index) && (tagArray(index) === tag)
  io.readData := dataArray(index)(word)

  val fillIndex = io.fillAddr(BlockOffsetBits + IndexBits - 1, BlockOffsetBits)
  val fillTag = io.fillAddr(AddressBits - 1, BlockOffsetBits + IndexBits)

  when(io.fill) {
    validArray(fillIndex) := true.B
    tagArray(fillIndex) := fillTag

    for (i <- 0 until WordsPerBlock) {
      dataArray(fillIndex)(i) := io.fillData(i)
    }
  }

  val writeIndex = io.writeAddr(BlockOffsetBits + IndexBits - 1, BlockOffsetBits)
  val writeTag = io.writeAddr(AddressBits - 1, BlockOffsetBits + IndexBits)
  val writeWord = io.writeAddr(BlockOffsetBits - 1, ByteOffsetBits)

  when(
    io.writeEnable &&
    validArray(writeIndex) &&
    (tagArray(writeIndex) === writeTag)
  ) {
    dataArray(writeIndex)(writeWord) := io.writeData
  }
}
