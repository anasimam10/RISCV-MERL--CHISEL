package Hawkeye

import chisel3._
import chisel3.util._

class CacheController extends Module {

  import CacheConfig._

  val io = IO(new Bundle {
    val cpuReq = Input(Bool())
    val cpuWrite = Input(Bool())
    val cpuAddr = Input(UInt(AddressBits.W))
    val cpuWdata = Input(UInt(WordBits.W))

    val cpuReady = Output(Bool())
    val cpuRdata = Output(UInt(WordBits.W))
    val hit = Output(Bool())
    val stall = Output(Bool())

    val memReq = Output(Bool())
    val memWrite = Output(Bool())
    val memAddr = Output(UInt(AddressBits.W))
    val memWdata = Output(UInt(WordBits.W))

    val memResp = Input(Bool())
    val memBlockData = Input(Vec(WordsPerBlock, UInt(WordBits.W)))
  })

  val cache = Module(new DirectMappedCache)

  val idle = 0.U(2.W)
  val waitMemory = 1.U(2.W)
  val returnData = 2.U(2.W)
  val state = RegInit(idle)

  val savedAddress = RegInit(0.U(AddressBits.W))

  cache.io.lookupAddr := io.cpuAddr
  when(state === returnData) {
    cache.io.lookupAddr := savedAddress
  }

  val storeRequest = (state === idle) && io.cpuReq && io.cpuWrite
  val loadRequest = (state === idle) && io.cpuReq && !io.cpuWrite
  val loadHit = loadRequest && cache.io.hit
  val loadMiss = loadRequest && !cache.io.hit

  cache.io.fill := (state === waitMemory) && io.memResp
  cache.io.fillAddr := savedAddress
  cache.io.fillData := io.memBlockData

  cache.io.writeEnable := storeRequest && cache.io.hit
  cache.io.writeAddr := io.cpuAddr
  cache.io.writeData := io.cpuWdata

  io.cpuReady := false.B
  io.cpuRdata := 0.U
  io.hit := false.B
  io.stall := false.B

  when(loadHit) {
    io.cpuReady := true.B
    io.cpuRdata := cache.io.readData
    io.hit := true.B
  }

  when(storeRequest) {
    io.cpuReady := true.B
    when(cache.io.hit) {
      io.hit := true.B
    }
  }

  when(state === returnData) {
    io.cpuReady := true.B
    io.cpuRdata := cache.io.readData
  }

  when(loadMiss || (state === waitMemory)) {
    io.stall := true.B
  }

  io.memReq := loadMiss || storeRequest
  io.memWrite := storeRequest
  io.memAddr := io.cpuAddr
  io.memWdata := io.cpuWdata

  when(state === idle) {
    when(loadMiss) {
      savedAddress := io.cpuAddr
      state := waitMemory
    }
  }

  when(state === waitMemory) {
    when(io.memResp) {
      state := returnData
    }
  }

  when(state === returnData) {
    state := idle
  }
}
