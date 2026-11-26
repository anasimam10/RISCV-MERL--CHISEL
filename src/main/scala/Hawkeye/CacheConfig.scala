package Hawkeye

import chisel3.util._

object CacheConfig {
  val AddressBits = 32
  val WordBits = 32
  val WordBytes = 4

  val NumLines = 16
  val WordsPerBlock = 4

  val MemoryWords = 4096

  val ByteOffsetBits = log2Ceil(WordBytes)
  val WordOffsetBits = log2Ceil(WordsPerBlock)
  val BlockOffsetBits = ByteOffsetBits + WordOffsetBits
  val IndexBits = log2Ceil(NumLines)
  val TagBits = AddressBits - IndexBits - BlockOffsetBits

  val MemoryBlocks = MemoryWords / WordsPerBlock
  val MemoryIndexBits = log2Ceil(MemoryBlocks)

  require(NumLines >= 2 && (NumLines & (NumLines - 1)) == 0)
  require(WordsPerBlock >= 2 && (WordsPerBlock & (WordsPerBlock - 1)) == 0)
  require(MemoryWords >= WordsPerBlock)
  require(MemoryWords % WordsPerBlock == 0)
  require((MemoryBlocks & (MemoryBlocks - 1)) == 0)
  require(TagBits > 0)
}
