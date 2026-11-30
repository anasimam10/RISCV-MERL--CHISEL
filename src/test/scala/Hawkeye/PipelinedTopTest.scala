package Hawkeye

import chisel3._
import chiseltest._
import org.scalatest.FreeSpec

class PipelinedTopTest extends FreeSpec with ChiselScalatestTester {
    "run the RISC-V program" in {
    val initFile = "/home/hawkeye/Documents/Hawkeye Merl/src/test/resources/fibonacci.txt"

    test(new PipelinedTopgtk(initFile)) { dut =>
      dut.clock.step(120)
    }
  }
}