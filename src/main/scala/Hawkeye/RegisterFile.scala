package Hawkeye
import chisel3._

class RegFileIO extends Bundle with Config {

  val readAddr1 = Input(UInt(5.W))
  val readAddr2 = Input(UInt(5.W))

  val readData1 = Output(UInt(WLEN.W))
  val readData2 = Output(UInt(WLEN.W))

  val writeEnable = Input(Bool())
  val writeAddr = Input(UInt(5.W))
  val writeData = Input(UInt(WLEN.W))
}

class RegisterFile extends Module with Config {

  val io = IO(new RegFileIO)

  val registers = Reg(Vec(RegFile_LEN, UInt(WLEN.W)))

  when (io.readAddr1 === 0.U) {
    io.readData1 := 0.U
  } .otherwise {
    io.readData1 := registers(io.readAddr1)
  }

  when (io.readAddr2 === 0.U) {
    io.readData2 := 0.U
  } .otherwise {
    io.readData2 := registers(io.readAddr2)
  }

  when (io.writeEnable) {
    when (io.writeAddr =/= 0.U) {
      registers(io.writeAddr) := io.writeData
    }
  }
}