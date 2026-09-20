package Hawkeye
import chisel3._
import chisel3.tester._
import org.scalatest.FreeSpec
import chisel3.experimental.BundleLiterals._

class TypeDecodetest extends FreeSpec with ChiselScalatestTester {

  "TypeDecode" in {
    test(new TypeDecode) { dut =>

       // TEST CASE 1: R-Type 
      dut.io.op.poke("b0110011".U)
      dut.io.r.expect(true.B)     
      dut.io.l.expect(false.B)     
      dut.io.s.expect(false.B)
      dut.io.b.expect(false.B)
      dut.io.i.expect(false.B)
      dut.io.jr.expect(false.B)
      dut.io.j.expect(false.B)
      dut.io.lui.expect(false.B)
      dut.io.auipc.expect(false.B)

      // --- TEST CASE 2: Load-Type 
      dut.io.op.poke("b0000011".U)
      dut.io.r.expect(false.B)
      dut.io.l.expect(true.B)     
      dut.io.s.expect(false.B)
      dut.io.b.expect(false.B)
      dut.io.i.expect(false.B)
      dut.io.jr.expect(false.B)
      dut.io.j.expect(false.B)
      dut.io.lui.expect(false.B)
      dut.io.auipc.expect(false.B)

      // --- TEST CASE 3: Store-Type 
      dut.io.op.poke("b0100011".U)
      dut.io.r.expect(false.B)
      dut.io.l.expect(false.B)
      dut.io.s.expect(true.B)      
      dut.io.b.expect(false.B)
      dut.io.i.expect(false.B)
      dut.io.jr.expect(false.B)
      dut.io.j.expect(false.B)
      dut.io.lui.expect(false.B)
      dut.io.auipc.expect(false.B)

      // --- TEST CASE 4: LUI-Type 
      dut.io.op.poke("b0110111".U)
      dut.io.r.expect(false.B)
      dut.io.l.expect(false.B)
      dut.io.s.expect(false.B)
      dut.io.b.expect(false.B)
      dut.io.i.expect(false.B)
      dut.io.jr.expect(false.B)
      dut.io.j.expect(false.B)
      dut.io.lui.expect(true.B)    
      dut.io.auipc.expect(false.B)

    }
  }
}
