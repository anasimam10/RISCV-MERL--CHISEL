package Hawkeye
import chisel3._
import chisel3.tester._
import org.scalatest.FreeSpec

class ControlUnittest extends FreeSpec with ChiselScalatestTester {

  "ControlUnit" in {
    test(new ControlUnit) { dut =>
      

      val rTypeOpcode     = "b0110011".U
      val loadTypeOpcode  = "b0000011".U
      val sTypeOpcode     = "b0100011".U
      val bTypeOpcode     = "b1100011".U
      val iTypeOpcode     = "b0010011".U
      val jalrTypeOpcode  = "b1100111".U
      val jalTypeOpcode   = "b1101111".U
      val luiTypeOpcode   = "b0110111".U
      val auipcTypeOpcode = "b0010111".U


      dut.io.op.poke(rTypeOpcode)
      dut.io.r.expect(true.B)     
      dut.io.l.expect(false.B)     
      dut.io.s.expect(false.B)
      dut.io.b.expect(false.B)
      dut.io.i.expect(false.B)
      dut.io.jr.expect(false.B)
      dut.io.j.expect(false.B)
      dut.io.lui.expect(false.B)
      dut.io.auipc.expect(false.B)

      // 3. Test Case 2: Testing a Load instruction
      dut.io.op.poke(loadTypeOpcode)
      dut.io.r.expect(false.B)
      dut.io.l.expect(true.B)     
      dut.io.s.expect(false.B)
      dut.io.b.expect(false.B)
      dut.io.i.expect(false.B)
      dut.io.jr.expect(false.B)
      dut.io.j.expect(false.B)
      dut.io.lui.expect(false.B)
      dut.io.auipc.expect(false.B)
      
      // 4. Test Case 3: Testing a JAL instruction
      dut.io.op.poke(jalTypeOpcode)
      dut.io.r.expect(false.B)
      dut.io.l.expect(false.B)
      dut.io.s.expect(false.B)
      dut.io.b.expect(false.B)
      dut.io.i.expect(false.B)
      dut.io.jr.expect(false.B)
      dut.io.j.expect(true.B)      
      dut.io.lui.expect(false.B)
      dut.io.auipc.expect(false.B)
    }
  }
}
