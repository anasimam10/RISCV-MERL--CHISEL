package Hawkeye
import chisel3._
import chisel3.tester._
import org.scalatest.FreeSpec

  
object ASel {
  val RS1  = 0.U
  val PC   = 1.U
  val ZERO = 2.U
}

object BSel {
  val RS2 = false.B
  val IMM = true.B
}

class ControlDecodetest extends FreeSpec with ChiselScalatestTester {

  "ControlDecode" in {

    test(new ControlDecode) { dut =>

      dut.io.r.poke(true.B)
      dut.io.l.poke(false.B)
      dut.io.s.poke(false.B)
      dut.io.b.poke(false.B)
      dut.io.i.poke(false.B)
      dut.io.jr.poke(false.B)
      dut.io.j.poke(false.B)
      dut.io.lui.poke(false.B)
      dut.io.auipc.poke(false.B)

      dut.io.regW.expect(true.B)
      dut.io.memW.expect(false.B)
      dut.io.aSel.expect(ASel.RS1)
      dut.io.bSel.expect(BSel.RS2)
    }
  }

     " Ctrl" in {
    test(new ControlDecode) { dut =>

      dut.io.r.poke(false.B)
      dut.io.l.poke(true.B) // Active Load instruction
      dut.io.s.poke(false.B)
      dut.io.b.poke(false.B)
      dut.io.i.poke(false.B)
      dut.io.jr.poke(false.B)
      dut.io.j.poke(false.B)
      dut.io.lui.poke(false.B)
      dut.io.auipc.poke(false.B)

      dut.io.regW.expect(true.B)
      dut.io.memR.expect(true.B)
      dut.io.memToReg.expect(true.B)
      dut.io.aSel.expect(ASel.RS1)
      dut.io.bSel.expect(BSel.IMM)
    }
  }
}
