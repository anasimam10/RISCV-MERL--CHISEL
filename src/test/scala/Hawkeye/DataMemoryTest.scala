package Hawkeye

import chisel3._
import chiseltest._
import org.scalatest.FreeSpec

class DataMemoryTest extends FreeSpec with ChiselScalatestTester {

  "Data memory writes words and reads a complete four-word block" in {
    test(new DataMemory) { dut =>
      dut.io.req.poke(false.B)
      dut.io.write.poke(false.B)
      dut.io.addr.poke(0.U)
      dut.io.wdata.poke(0.U)

      // Write four words into addresses 0, 4, 8 and 12.
      dut.io.req.poke(true.B)
      dut.io.write.poke(true.B)

      dut.io.addr.poke(0.U)
      dut.io.wdata.poke(101.U)
      dut.clock.step()

      dut.io.addr.poke(4.U)
      dut.io.wdata.poke(202.U)
      dut.clock.step()

      dut.io.addr.poke(8.U)
      dut.io.wdata.poke(303.U)
      dut.clock.step()

      dut.io.addr.poke(12.U)
      dut.io.wdata.poke(404.U)
      dut.clock.step()

      // Read any word in this block; all four words are returned.
      dut.io.write.poke(false.B)
      dut.io.addr.poke(8.U)
      dut.io.req.poke(true.B)
      dut.clock.step()

      dut.io.respValid.expect(true.B)
      dut.io.blockData(0).expect(101.U)
      dut.io.blockData(1).expect(202.U)
      dut.io.blockData(2).expect(303.U)
      dut.io.blockData(3).expect(404.U)
    }
  }
}
