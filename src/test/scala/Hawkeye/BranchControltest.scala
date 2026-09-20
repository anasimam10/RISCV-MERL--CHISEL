package Hawkeye
import chisel3._
import chisel3.tester._
import org.scalatest.FreeSpec

class BranchControltest extends FreeSpec with ChiselScalatestTester {
  
  "BranchControl" in {
    test(new BranchControl) { dut =>
      
      dut.io.enable.poke(false.B)
      dut.io.a.poke(10.U)
      dut.io.b.poke(10.U)
      dut.io.f3.poke(0.U)
      dut.clock.step()
      dut.io.taken.expect(false.B)

      dut.io.enable.poke(true.B)

      dut.io.f3.poke(0.U)
      dut.io.a.poke(42.U)
      dut.io.b.poke(42.U)
      dut.clock.step()
      dut.io.taken.expect(true.B)

      dut.io.b.poke(43.U)
      dut.clock.step()
      dut.io.taken.expect(false.B)

      dut.io.f3.poke(1.U)
      dut.io.a.poke(42.U)
      dut.io.b.poke(43.U)
      dut.clock.step()
      dut.io.taken.expect(true.B)

      dut.io.f3.poke(4.U)
      dut.io.a.poke("hFFFF_FFFF".U)
      dut.io.b.poke(1.U)
      dut.clock.step()
      dut.io.taken.expect(true.B)

      dut.io.f3.poke(6.U)
      dut.clock.step()
      dut.io.taken.expect(false.B)

      dut.io.f3.poke(5.U)
      dut.io.a.poke(5.U)
      dut.io.b.poke("hFFFF_FFFB".U)
      dut.clock.step()
      dut.io.taken.expect(true.B)

      dut.io.f3.poke(7.U)
      dut.io.a.poke(10.U)
      dut.io.b.poke(5.U)
      dut.clock.step()
      dut.io.taken.expect(true.B)
    }
  }
}
