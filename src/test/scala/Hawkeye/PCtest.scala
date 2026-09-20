package Hawkeye
import chisel3._
import chisel3.tester._
import org.scalatest.FreeSpec

class PCtest extends FreeSpec with ChiselScalatestTester {
  "ProgramCounter" in {
    test(new Programcounter(8)) { dut =>
      
      dut.io.load_target.poke(false.B)
      dut.io.pc.expect(0.U)
      dut.io.next_pc.expect(4.U)
      dut.clock.step(1)

      dut.io.pc.expect(4.U)
      dut.io.next_pc.expect(8.U)

      val currentNextPc = dut.io.next_pc.peek() 
      dut.io.target.poke(currentNextPc) 
      
      dut.io.load_target.poke(true.B)  
      dut.io.next_pc.expect(8.U)       
      dut.clock.step(1)

      dut.io.load_target.poke(false.B)
      dut.io.pc.expect(8.U)            
      dut.io.next_pc.expect(12.U)
    }
  }
}
