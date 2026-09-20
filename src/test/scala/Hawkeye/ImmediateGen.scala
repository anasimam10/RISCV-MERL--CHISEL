package Hawkeye
import chisel3._
import chisel3.tester._
import org.scalatest.FreeSpec
import chisel3.experimental.BundleLiterals._

class ImmediateGentest extends FreeSpec with ChiselScalatestTester {

  "Immediate 3lab verify" in {
    test(new ImmediateGen) { dut =>
    dut.io.instr.poke("h00A00013".U)
    dut.io.immd_se.expect(10.U)

    dut.io.instr.poke("h00000A23".U)
    dut.io.immd_se.expect(20.U)

}}}