package Hawkeye

import chisel3._
import chiseltest._
import org.scalatest.FreeSpec

class TopTestAlu extends FreeSpec with ChiselScalatestTester {

  "Top should execute instructions and produce correct results" in {
    test(new Top("src/test/resources/program.txt")) { dut =>

      // 1. ADDI x1, x0, 10
      dut.io.pc.expect(0.U)
      dut.io.instr.expect("h00A00093".U)
      dut.io.alu.expect(10.U)
      dut.io.wb.expect(10.U)
      dut.clock.step()
      dut.io.pc.expect(4.U)

      // 2. ADDI x2, x0, 20
      dut.io.instr.expect("h01400113".U)
      dut.io.alu.expect(20.U)
      dut.io.wb.expect(20.U)
      dut.clock.step()
      dut.io.pc.expect(8.U)

      // 3. ADD x3, x1, x2
      dut.io.instr.expect("h002081B3".U)
      dut.io.alu.expect(30.U)
      dut.io.wb.expect(30.U)
      dut.clock.step()
      dut.io.pc.expect(12.U)

      // 4. SUB x3, x1, x2
      dut.io.instr.expect("h402081B3".U)
      dut.io.alu.expect("hFFFFFFF6".U)
      dut.io.wb.expect("hFFFFFFF6".U)
      dut.clock.step()
      dut.io.pc.expect(16.U)

      // 5. AND x3, x1, x2
      dut.io.instr.expect("h0020F1B3".U)
      dut.io.alu.expect(0.U)
      dut.io.wb.expect(0.U)
      dut.clock.step()
      dut.io.pc.expect(20.U)

      // 6. OR x3, x1, x2
      dut.io.instr.expect("h0020E1B3".U)
      dut.io.alu.expect(30.U)
      dut.io.wb.expect(30.U)
      dut.clock.step()
      dut.io.pc.expect(24.U)

      // 7. XOR x3, x1, x2
      dut.io.instr.expect("h0020C1B3".U)
      dut.io.alu.expect(30.U)
      dut.io.wb.expect(30.U)
      dut.clock.step()
      dut.io.pc.expect(28.U)

      // 8. SLT x3, x1, x2
      dut.io.instr.expect("h0020A1B3".U)
      dut.io.alu.expect(1.U)
      dut.io.wb.expect(1.U)
      dut.clock.step()
      dut.io.pc.expect(32.U)

      // 9. SLTU x3, x1, x2
      dut.io.instr.expect("h0020B1B3".U)
      dut.io.alu.expect(1.U)
      dut.io.wb.expect(1.U)
      dut.clock.step()
      dut.io.pc.expect(36.U)

      // 10. SLL x3, x1, x2
      dut.io.instr.expect("h002091B3".U)
      dut.io.alu.expect("h00A00000".U)
      dut.io.wb.expect("h00A00000".U)
      dut.clock.step()
      dut.io.pc.expect(40.U)

      // 11. SRL x3, x1, x2
      dut.io.instr.expect("h0020D1B3".U)
      dut.io.alu.expect(0.U)
      dut.io.wb.expect(0.U)
      dut.clock.step()
      dut.io.pc.expect(44.U)

      // 12. SRA x3, x1, x2
      dut.io.instr.expect("h4020D1B3".U)
      dut.io.alu.expect(0.U)
      dut.io.wb.expect(0.U)
      dut.clock.step()
      dut.io.pc.expect(48.U)

      // 13. ADDI x3, x1, 10
      dut.io.instr.expect("h00A08193".U)
      dut.io.alu.expect(20.U)
      dut.io.wb.expect(20.U)
      dut.clock.step()
      dut.io.pc.expect(52.U)

      // 14. SLTI x3, x1, 10
      dut.io.instr.expect("h00A0A193".U)
      dut.io.alu.expect(0.U)
      dut.io.wb.expect(0.U)
      dut.clock.step()
      dut.io.pc.expect(56.U)

      // 15. SLTIU x3, x1, 10
      dut.io.instr.expect("h00A0B193".U)
      dut.io.alu.expect(0.U)
      dut.io.wb.expect(0.U)
      dut.clock.step()
      dut.io.pc.expect(60.U)

      // 16. XORI x3, x1, 10
      dut.io.instr.expect("h00A0C193".U)
      dut.io.alu.expect(0.U)
      dut.io.wb.expect(0.U)
      dut.clock.step()
      dut.io.pc.expect(64.U)

      // 17. ORI x3, x1, 10
      dut.io.instr.expect("h00A0E193".U)
      dut.io.alu.expect(10.U)
      dut.io.wb.expect(10.U)
      dut.clock.step()
      dut.io.pc.expect(68.U)

      // 18. ANDI x3, x1, 10
      dut.io.instr.expect("h00A0F193".U)
      dut.io.alu.expect(10.U)
      dut.io.wb.expect(10.U)
      dut.clock.step()
      dut.io.pc.expect(72.U)

      // 19. SLLI x3, x1, 3
      dut.io.instr.expect("h00309193".U)
      dut.io.alu.expect(80.U)
      dut.io.wb.expect(80.U)
      dut.clock.step()
      dut.io.pc.expect(76.U)

      // 20. SRLI x3, x1, 3
      dut.io.instr.expect("h0030D193".U)
      dut.io.alu.expect(1.U)
      dut.io.wb.expect(1.U)
      dut.clock.step()
      dut.io.pc.expect(80.U)

      // 21. SRAI x3, x1, 3
      dut.io.instr.expect("h4030D193".U)
      dut.io.alu.expect(1.U)
      dut.io.wb.expect(1.U)
      dut.clock.step()
      dut.io.pc.expect(84.U)
    }
  }
}
