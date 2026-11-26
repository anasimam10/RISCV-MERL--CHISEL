package Hawkeye

import chisel3._
import chiseltest._
import org.scalatest.FreeSpec

class CachePipelineTest extends FreeSpec with ChiselScalatestTester {

  "Pipeline should handle cache miss and load-use hazard" in {

    test(new PipelinedTopgtk("src/test/resources/cache_program.txt")) { dut =>

      var stallCount = 0
      var resultFound = false

      for (i <- 0 until 25) {

        // Count pipeline stall cycles
        if (dut.io.stall.peek().litToBoolean) {
          stallCount = stallCount + 1
        }

        // Check whether write-back value becomes 84
        if (dut.io.wb.peek().litValue == 84) {
          resultFound = true
        }

        dut.clock.step()
      }

      // Check total stall cycles
      assert(stallCount == 3)

      // Check final calculation result
      assert(resultFound)
    }
  }
}
