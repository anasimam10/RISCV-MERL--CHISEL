package Hawkeye

import chisel3._
import chiseltest._
import org.scalatest.FreeSpec

class CacheControllerTest extends FreeSpec with ChiselScalatestTester {

  "Controller stalls on a miss, fills the cache, then returns the word" in {
    test(new CacheController) { dut =>
      dut.io.cpuReq.poke(false.B)
      dut.io.cpuWrite.poke(false.B)
      dut.io.cpuAddr.poke(0.U)
      dut.io.cpuWdata.poke(0.U)
      dut.io.memResp.poke(false.B)
      dut.io.memBlockData(0).poke(10.U)
      dut.io.memBlockData(1).poke(20.U)
      dut.io.memBlockData(2).poke(30.U)
      dut.io.memBlockData(3).poke(40.U)

      // Request word 2 at address 8. The cache starts empty.
      dut.io.cpuReq.poke(true.B)
      dut.io.cpuAddr.poke(8.U)

      dut.io.hit.expect(false.B)
      dut.io.memReq.expect(true.B)
      dut.io.memWrite.expect(false.B)
      dut.io.stall.expect(true.B)
      dut.io.cpuReady.expect(false.B)
      dut.clock.step()

      // RAM returns the whole four-word block in the next cycle.
      dut.io.memResp.poke(true.B)
      dut.io.stall.expect(true.B)
      dut.clock.step()
      dut.io.memResp.poke(false.B)

      // The controller now returns the requested word from the filled cache.
      dut.io.cpuReady.expect(true.B)
      dut.io.stall.expect(false.B)
      dut.io.cpuRdata.expect(30.U)
      dut.clock.step()

      // The same address is now a cache hit; RAM is not requested.
      dut.io.memReq.expect(false.B)
      dut.io.hit.expect(true.B)
      dut.io.cpuReady.expect(true.B)
      dut.io.cpuRdata.expect(30.U)

      // A store hit updates the cache and writes through to RAM.
      dut.io.cpuWrite.poke(true.B)
      dut.io.cpuAddr.poke(8.U)
      dut.io.cpuWdata.poke(99.U)
      dut.io.memReq.expect(true.B)
      dut.io.memWrite.expect(true.B)
      dut.io.cpuReady.expect(true.B)
      dut.io.stall.expect(false.B)
      dut.clock.step()

      dut.io.cpuWrite.poke(false.B)
      dut.io.memReq.expect(false.B)
      dut.io.cpuRdata.expect(99.U)
    }
  }
}
