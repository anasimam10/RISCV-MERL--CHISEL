package Hawkeye
import chisel3._
import chisel3.tester._
import org.scalatest.FreeSpec
import chisel3.experimental.BundleLiterals._
import AluOp._

class RegisterFiletest extends FreeSpec with ChiselScalatestTester {

  "RegisterFile"  in {
    test(new RegisterFile) { dut =>
      
   
      dut.io.readAddr1.poke(0.U)
      dut.io.readAddr2.poke(0.U)
      dut.io.readData1.expect(0.U)
      dut.io.readData2.expect(0.U)

      // 3. Test Case 1: Write 42 into register x5
      dut.io.writeEnable.poke(true.B)
      dut.io.writeAddr.poke(5.U)
      dut.io.writeData.poke(42.U)
      dut.clock.step(1) 

      // 4. Test Case 2: Read back from register x5
      dut.io.writeEnable.poke(false.B) 
      dut.io.readAddr1.poke(5.U)
      dut.io.readData1.expect(42.U) 

      // 5. Test Case 3: Ensure writing to x0 is safely ignored
      dut.io.writeEnable.poke(true.B)
      dut.io.writeAddr.poke(0.U)      
      dut.io.writeData.poke(999.U)    
      dut.clock.step(1)

      // Verify x0 stays 0 despite our attempt to overwrite it
      dut.io.readAddr1.poke(0.U)
      dut.io.readData1.expect(0.U)
    }
  }
}
