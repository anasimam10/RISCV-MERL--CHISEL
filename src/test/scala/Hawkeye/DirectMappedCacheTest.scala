package Hawkeye

import chisel3._
import chiseltest._
import org.scalatest.FreeSpec

class DirectMappedCacheTest extends FreeSpec with ChiselScalatestTester {

  "Direct mapped cache stores and returns four words in one block" in {
    test(new DirectMappedCache) { dut =>
      dut.io.lookupAddr.poke(0.U)
      dut.io.fill.poke(false.B)
      dut.io.fillAddr.poke(0.U)
      dut.io.fillData(0).poke(0.U)
      dut.io.fillData(1).poke(0.U)
      dut.io.fillData(2).poke(0.U)
      dut.io.fillData(3).poke(0.U)
      dut.io.writeEnable.poke(false.B)
      dut.io.writeAddr.poke(0.U)
      dut.io.writeData.poke(0.U)

      dut.io.hit.expect(false.B)

      dut.io.fillAddr.poke(0.U)
      dut.io.fillData(0).poke(11.U)
      dut.io.fillData(1).poke(22.U)
      dut.io.fillData(2).poke(33.U)
      dut.io.fillData(3).poke(44.U)
      dut.io.fill.poke(true.B)
      dut.clock.step()
      dut.io.fill.poke(false.B)

      dut.io.lookupAddr.poke(0.U)
      dut.io.hit.expect(true.B)
      dut.io.readData.expect(11.U)

      dut.io.lookupAddr.poke(4.U)
      dut.io.hit.expect(true.B)
      dut.io.readData.expect(22.U)

      dut.io.lookupAddr.poke(8.U)
      dut.io.hit.expect(true.B)
      dut.io.readData.expect(33.U)

      dut.io.lookupAddr.poke(12.U)
      dut.io.hit.expect(true.B)
      dut.io.readData.expect(44.U)

      // 0x100 maps to the same cache line but has a different tag.
      dut.io.lookupAddr.poke("h100".U)
      dut.io.hit.expect(false.B)
    }
  }
}
