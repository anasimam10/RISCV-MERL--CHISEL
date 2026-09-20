package Hawkeye

import chisel3._
import chiseltest._
import org.scalatest.FreeSpec

class TopTestAll extends FreeSpec with ChiselScalatestTester {

  // ============================================================
  // Main sequential program
  // Tests 18 of the 20 selected instructions.
  // BGEU and JAL are tested separately below.
  // ============================================================
  "Top should execute sequential instructions" in {
    test(new Top("src/test/resources/alltypes.txt")) { dut =>

      // ----------------------------------------------------------
      // 1. ADD x3, x1, x2
      // 002081B3
      // x1 = 0, x2 = 0 -> result = 0
      // ----------------------------------------------------------
      dut.io.pc.expect(0.U)
      dut.io.instr.expect("h002081B3".U)
      dut.io.alu.expect(0.U)
      dut.io.wb.expect(0.U)
      dut.clock.step()

      // ----------------------------------------------------------
      // 2. JALR x3, 8(x1)
      // 008081E7
      // target = (0 + 8) & ~1 = 8
      // x3 = PC + 4 = 8
      // ----------------------------------------------------------
      dut.io.pc.expect(4.U)
      dut.io.instr.expect("h008081E7".U)
      dut.io.alu.expect(8.U)
      dut.io.wb.expect(8.U)
      dut.clock.step()

      // JALR jumps to PC = 8
      dut.io.pc.expect(8.U)

      // ----------------------------------------------------------
      // 3. SRA x3, x1, x2
      // 4020D1B3
      // ----------------------------------------------------------
      dut.io.instr.expect("h4020D1B3".U)
      dut.io.alu.expect(0.U)
      dut.io.wb.expect(0.U)
      dut.clock.step()

      // ----------------------------------------------------------
      // 4. AND x3, x1, x2
      // 0020F1B3
      // ----------------------------------------------------------
      dut.io.pc.expect(12.U)
      dut.io.instr.expect("h0020F1B3".U)
      dut.io.alu.expect(0.U)
      dut.io.wb.expect(0.U)
      dut.clock.step()

      // ----------------------------------------------------------
      // 5. SLT x3, x1, x2
      // 0020A1B3
      // 0 < 0 = false
      // ----------------------------------------------------------
      dut.io.pc.expect(16.U)
      dut.io.instr.expect("h0020A1B3".U)
      dut.io.alu.expect(0.U)
      dut.io.wb.expect(0.U)
      dut.clock.step()

      // ----------------------------------------------------------
      // 6. ADDI x3, x1, 10
      // 00A08193
      // 0 + 10 = 10
      // ----------------------------------------------------------
      dut.io.pc.expect(20.U)
      dut.io.instr.expect("h00A08193".U)
      dut.io.alu.expect(10.U)
      dut.io.wb.expect(10.U)
      dut.clock.step()

      // ----------------------------------------------------------
      // 7. SRLI x3, x1, 3
      // 0030D193
      // 0 >> 3 = 0
      // ----------------------------------------------------------
      dut.io.pc.expect(24.U)
      dut.io.instr.expect("h0030D193".U)
      dut.io.alu.expect(0.U)
      dut.io.wb.expect(0.U)
      dut.clock.step()

      // ----------------------------------------------------------
      // 8. LW x3, 8(x1)
      // 0080A183
      // Address = 0 + 8 = 8
      // ----------------------------------------------------------
      dut.io.pc.expect(28.U)
      dut.io.instr.expect("h0080A183".U)
      dut.io.alu.expect(8.U)
      dut.io.wb.expect(0.U)
      dut.clock.step()

      // ----------------------------------------------------------
      // 9. SW x3, 8(x1)
      // 0030A423
      // Address = 0 + 8 = 8
      // ----------------------------------------------------------
      dut.io.pc.expect(32.U)
      dut.io.instr.expect("h0030A423".U)
      dut.io.alu.expect(8.U)
      dut.clock.step()

      // ----------------------------------------------------------
      // 10. BNE x1, x2, +8
      // 00209463
      // 0 != 0 -> false, so branch NOT taken
      // ----------------------------------------------------------
      dut.io.pc.expect(36.U)
      dut.io.instr.expect("h00209463".U)
      dut.clock.step()

      dut.io.pc.expect(40.U)

      // ----------------------------------------------------------
      // 11. BLT x1, x2, +8
      // 0020C463
      // 0 < 0 -> false, so branch NOT taken
      // ----------------------------------------------------------
      dut.io.instr.expect("h0020C463".U)
      dut.clock.step()

      dut.io.pc.expect(44.U)

      // ----------------------------------------------------------
      // 12. LUI x3, 0x12345
      // 123451B7
      // result = 0x12345000
      // ----------------------------------------------------------
      dut.io.instr.expect("h123451B7".U)
      dut.io.alu.expect("h12345000".U)
      dut.io.wb.expect("h12345000".U)
      dut.clock.step()

      // ----------------------------------------------------------
      // 13. AUIPC x3, 0x12345
      // 12345197
      // PC = 48 = 0x30
      // result = 0x12345000 + 0x30
      //         = 0x12345030
      // ----------------------------------------------------------
      dut.io.pc.expect(48.U)
      dut.io.instr.expect("h12345197".U)
      dut.io.alu.expect("h12345030".U)
      dut.io.wb.expect("h12345030".U)
      dut.clock.step()

      // ----------------------------------------------------------
      // 14. OR x3, x1, x2
      // 0020E1B3
      // ----------------------------------------------------------
      dut.io.pc.expect(52.U)
      dut.io.instr.expect("h0020E1B3".U)
      dut.io.alu.expect(0.U)
      dut.io.wb.expect(0.U)
      dut.clock.step()

      // ----------------------------------------------------------
      // 15. XOR x3, x1, x2
      // 0020C1B3
      // ----------------------------------------------------------
      dut.io.pc.expect(56.U)
      dut.io.instr.expect("h0020C1B3".U)
      dut.io.alu.expect(0.U)
      dut.io.wb.expect(0.U)
      dut.clock.step()

      // ----------------------------------------------------------
      // 16. SLL x3, x1, x2
      // 002091B3
      // 0 << 0 = 0
      // ----------------------------------------------------------
      dut.io.pc.expect(60.U)
      dut.io.instr.expect("h002091B3".U)
      dut.io.alu.expect(0.U)
      dut.io.wb.expect(0.U)
      dut.clock.step()

      // ----------------------------------------------------------
      // 17. ORI x3, x1, 10
      // 00A0E193
      // 0 | 10 = 10
      // ----------------------------------------------------------
      dut.io.pc.expect(64.U)
      dut.io.instr.expect("h00A0E193".U)
      dut.io.alu.expect(10.U)
      dut.io.wb.expect(10.U)
      dut.clock.step()

      // ----------------------------------------------------------
      // 18. ANDI x3, x1, 10
      // 00A0F193
      // 0 & 10 = 0
      // ----------------------------------------------------------
      dut.io.pc.expect(68.U)
      dut.io.instr.expect("h00A0F193".U)
      dut.io.alu.expect(0.U)
      dut.io.wb.expect(0.U)
      dut.clock.step()

      // Final sequential PC
      dut.io.pc.expect(72.U)
    }
  }


  // ============================================================
  // BGEU test
  // ============================================================
  "Top should execute BGEU correctly" in {
    test(new Top("src/test/resources/bgeu.txt")) { dut =>

      // BGEU x1, x2, +8
      // 0020F463
      // x1 = 0, x2 = 0
      // 0 >= 0 -> TAKEN
      dut.io.pc.expect(0.U)
      dut.io.instr.expect("h0020F463".U)

      dut.clock.step()

      // Branch target = PC + 8
      dut.io.pc.expect(8.U)
    }
  }


  // ============================================================
  // JAL test
  // ============================================================
  "Top should execute JAL correctly" in {
    test(new Top("src/test/resources/jal.txt")) { dut =>

      // JAL x3, +16
      // 010001EF
      //
      // x3 = PC + 4 = 4
      // target = PC + 16 = 16
      dut.io.pc.expect(0.U)
      dut.io.instr.expect("h010001EF".U)
      dut.io.alu.expect(16.U)
      dut.io.wb.expect(4.U)

      dut.clock.step()

      dut.io.pc.expect(16.U)
    }
  }
}
