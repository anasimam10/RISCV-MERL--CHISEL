package Hawkeye
import chisel3._
import chisel3.tester._
import org.scalatest.FreeSpec

class InstructionMemtest extends FreeSpec with ChiselScalatestTester {
  
  "InstMem" in {

    val hexFilePath = "src/main/resources/Inst.txt"

    test(new InstructionMem(hexFilePath)) { dut =>

      dut.io.addr.poke(0.U)
      dut.io.inst.expect("h00500093".U)

      dut.io.addr.poke(4.U) 
      dut.io.inst.expect("h00A00113".U)
    }
  }
}
