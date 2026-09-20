package Hawkeye

import chisel3._
import chiseltest._
import org.scalatest.FreeSpec

class TopTestFib extends FreeSpec with ChiselScalatestTester {

  "Top should execute Fibonacci program correctly" in {
    test(new Top("src/test/resources/fibonacci.txt")) { dut =>

      // ==========================================================
      // INITIALIZATION
      // ==========================================================

      // 1. addi x1, x0, 0
      dut.io.pc.expect(0.U)
      dut.io.instr.expect("h00000093".U)
      dut.io.alu.expect(0.U)
      dut.io.wb.expect(0.U)
      dut.clock.step()

      // 2. addi x2, x0, 1
      dut.io.pc.expect(4.U)
      dut.io.instr.expect("h00100113".U)
      dut.io.alu.expect(1.U)
      dut.io.wb.expect(1.U)
      dut.clock.step()

      // 3. addi x3, x0, 8
      dut.io.pc.expect(8.U)
      dut.io.instr.expect("h00800193".U)
      dut.io.alu.expect(8.U)
      dut.io.wb.expect(8.U)
      dut.clock.step()

      // 4. addi x4, x0, 0
      dut.io.pc.expect(12.U)
      dut.io.instr.expect("h00000213".U)
      dut.io.alu.expect(0.U)
      dut.io.wb.expect(0.U)
      dut.clock.step()

      // 5. sw x1, 0(x4)
      dut.io.pc.expect(16.U)
      dut.io.instr.expect("h00122023".U)
      dut.io.alu.expect(0.U)
      dut.io.wb.expect(0.U)
      dut.clock.step()

      // 6. sw x2, 4(x4)
      dut.io.pc.expect(20.U)
      dut.io.instr.expect("h00222223".U)
      dut.io.alu.expect(4.U)
      dut.io.wb.expect(4.U)
      dut.clock.step()

      // 7. addi x4, x4, 8
      dut.io.pc.expect(24.U)
      dut.io.instr.expect("h00820213".U)
      dut.io.alu.expect(8.U)
      dut.io.wb.expect(8.U)
      dut.clock.step()


      // ==========================================================
      // FIBONACCI LOOP
      // ==========================================================

      // ----------------------------------------------------------
      // ITERATION 1
      // Fibonacci: 0, 1 -> 1
      // ----------------------------------------------------------

      // beq x3, x0, END
      dut.io.pc.expect(28.U)
      dut.io.instr.expect("h02018063".U)
      dut.clock.step()

      // add x5, x1, x2 = 0 + 1 = 1
      dut.io.pc.expect(32.U)
      dut.io.instr.expect("h002082B3".U)
      dut.io.alu.expect(1.U)
      dut.io.wb.expect(1.U)
      dut.clock.step()

      // sw x5, 0(x4)
      dut.io.pc.expect(36.U)
      dut.io.instr.expect("h00522023".U)
      dut.io.alu.expect(8.U)
      dut.io.wb.expect(8.U)
      dut.clock.step()

      // add x1, x2, x0 = 1
      dut.io.pc.expect(40.U)
      dut.io.instr.expect("h000100B3".U)
      dut.io.alu.expect(1.U)
      dut.io.wb.expect(1.U)
      dut.clock.step()

      // add x2, x5, x0 = 1
      dut.io.pc.expect(44.U)
      dut.io.instr.expect("h00028133".U)
      dut.io.alu.expect(1.U)
      dut.io.wb.expect(1.U)
      dut.clock.step()

      // addi x4, x4, 4 = 12
      dut.io.pc.expect(48.U)
      dut.io.instr.expect("h00420213".U)
      dut.io.alu.expect(12.U)
      dut.io.wb.expect(12.U)
      dut.clock.step()

      // addi x3, x3, -1 = 7
      dut.io.pc.expect(52.U)
      dut.io.instr.expect("hFFF18193".U)
      dut.io.alu.expect(7.U)
      dut.io.wb.expect(7.U)
      dut.clock.step()

      // jal x0, LOOP
      dut.io.pc.expect(56.U)
      dut.io.instr.expect("hFE5FF06F".U)
      dut.clock.step()

      dut.io.pc.expect(28.U)


      // ----------------------------------------------------------
      // ITERATION 2
      // Fibonacci: 1, 1 -> 2
      // ----------------------------------------------------------

      dut.io.instr.expect("h02018063".U)
      dut.clock.step()

      dut.io.pc.expect(32.U)
      dut.io.instr.expect("h002082B3".U)
      dut.io.alu.expect(2.U)
      dut.io.wb.expect(2.U)
      dut.clock.step()

      // store address = 12
      dut.io.pc.expect(36.U)
      dut.io.instr.expect("h00522023".U)
      dut.io.alu.expect(12.U)
      dut.clock.step()

      // x1 = 1
      dut.io.pc.expect(40.U)
      dut.io.instr.expect("h000100B3".U)
      dut.io.alu.expect(1.U)
      dut.clock.step()

      // x2 = 2
      dut.io.pc.expect(44.U)
      dut.io.instr.expect("h00028133".U)
      dut.io.alu.expect(2.U)
      dut.clock.step()

      // x4 = 16
      dut.io.pc.expect(48.U)
      dut.io.instr.expect("h00420213".U)
      dut.io.alu.expect(16.U)
      dut.clock.step()

      // x3 = 6
      dut.io.pc.expect(52.U)
      dut.io.instr.expect("hFFF18193".U)
      dut.io.alu.expect(6.U)
      dut.clock.step()

      dut.io.pc.expect(56.U)
      dut.io.instr.expect("hFE5FF06F".U)
      dut.clock.step()
      dut.io.pc.expect(28.U)


      // ----------------------------------------------------------
      // ITERATION 3
      // Fibonacci: 1, 2 -> 3
      // ----------------------------------------------------------

      dut.io.instr.expect("h02018063".U)
      dut.clock.step()

      dut.io.pc.expect(32.U)
      dut.io.instr.expect("h002082B3".U)
      dut.io.alu.expect(3.U)
      dut.clock.step()

      dut.io.pc.expect(36.U)
      dut.io.instr.expect("h00522023".U)
      dut.io.alu.expect(16.U)
      dut.clock.step()

      dut.io.pc.expect(40.U)
      dut.io.instr.expect("h000100B3".U)
      dut.io.alu.expect(2.U)
      dut.clock.step()

      dut.io.pc.expect(44.U)
      dut.io.instr.expect("h00028133".U)
      dut.io.alu.expect(3.U)
      dut.clock.step()

      dut.io.pc.expect(48.U)
      dut.io.instr.expect("h00420213".U)
      dut.io.alu.expect(20.U)
      dut.clock.step()

      dut.io.pc.expect(52.U)
      dut.io.instr.expect("hFFF18193".U)
      dut.io.alu.expect(5.U)
      dut.clock.step()

      dut.io.pc.expect(56.U)
      dut.io.instr.expect("hFE5FF06F".U)
      dut.clock.step()
      dut.io.pc.expect(28.U)


      // ----------------------------------------------------------
      // ITERATION 4
      // Fibonacci: 2, 3 -> 5
      // ----------------------------------------------------------

      dut.io.instr.expect("h02018063".U)
      dut.clock.step()

      dut.io.pc.expect(32.U)
      dut.io.instr.expect("h002082B3".U)
      dut.io.alu.expect(5.U)
      dut.clock.step()

      dut.io.pc.expect(36.U)
      dut.io.instr.expect("h00522023".U)
      dut.io.alu.expect(20.U)
      dut.clock.step()

      dut.io.pc.expect(40.U)
      dut.io.instr.expect("h000100B3".U)
      dut.io.alu.expect(3.U)
      dut.clock.step()

      dut.io.pc.expect(44.U)
      dut.io.instr.expect("h00028133".U)
      dut.io.alu.expect(5.U)
      dut.clock.step()

      dut.io.pc.expect(48.U)
      dut.io.instr.expect("h00420213".U)
      dut.io.alu.expect(24.U)
      dut.clock.step()

      dut.io.pc.expect(52.U)
      dut.io.instr.expect("hFFF18193".U)
      dut.io.alu.expect(4.U)
      dut.clock.step()

      dut.io.pc.expect(56.U)
      dut.io.instr.expect("hFE5FF06F".U)
      dut.clock.step()
      dut.io.pc.expect(28.U)


      // ----------------------------------------------------------
      // ITERATION 5
      // Fibonacci: 3, 5 -> 8
      // ----------------------------------------------------------

      dut.io.instr.expect("h02018063".U)
      dut.clock.step()

      dut.io.pc.expect(32.U)
      dut.io.instr.expect("h002082B3".U)
      dut.io.alu.expect(8.U)
      dut.clock.step()

      dut.io.pc.expect(36.U)
      dut.io.instr.expect("h00522023".U)
      dut.io.alu.expect(24.U)
      dut.clock.step()

      dut.io.pc.expect(40.U)
      dut.io.instr.expect("h000100B3".U)
      dut.io.alu.expect(5.U)
      dut.clock.step()

      dut.io.pc.expect(44.U)
      dut.io.instr.expect("h00028133".U)
      dut.io.alu.expect(8.U)
      dut.clock.step()

      dut.io.pc.expect(48.U)
      dut.io.instr.expect("h00420213".U)
      dut.io.alu.expect(28.U)
      dut.clock.step()

      dut.io.pc.expect(52.U)
      dut.io.instr.expect("hFFF18193".U)
      dut.io.alu.expect(3.U)
      dut.clock.step()

      dut.io.pc.expect(56.U)
      dut.io.instr.expect("hFE5FF06F".U)
      dut.clock.step()
      dut.io.pc.expect(28.U)


      // ----------------------------------------------------------
      // ITERATION 6
      // Fibonacci: 5, 8 -> 13
      // ----------------------------------------------------------

      dut.io.instr.expect("h02018063".U)
      dut.clock.step()

      dut.io.pc.expect(32.U)
      dut.io.instr.expect("h002082B3".U)
      dut.io.alu.expect(13.U)
      dut.clock.step()

      dut.io.pc.expect(36.U)
      dut.io.instr.expect("h00522023".U)
      dut.io.alu.expect(28.U)
      dut.clock.step()

      dut.io.pc.expect(40.U)
      dut.io.instr.expect("h000100B3".U)
      dut.io.alu.expect(8.U)
      dut.clock.step()

      dut.io.pc.expect(44.U)
      dut.io.instr.expect("h00028133".U)
      dut.io.alu.expect(13.U)
      dut.clock.step()

      dut.io.pc.expect(48.U)
      dut.io.instr.expect("h00420213".U)
      dut.io.alu.expect(32.U)
      dut.clock.step()

      dut.io.pc.expect(52.U)
      dut.io.instr.expect("hFFF18193".U)
      dut.io.alu.expect(2.U)
      dut.clock.step()

      dut.io.pc.expect(56.U)
      dut.io.instr.expect("hFE5FF06F".U)
      dut.clock.step()
      dut.io.pc.expect(28.U)


      // ----------------------------------------------------------
      // ITERATION 7
      // Fibonacci: 8, 13 -> 21
      // ----------------------------------------------------------

      dut.io.instr.expect("h02018063".U)
      dut.clock.step()

      dut.io.pc.expect(32.U)
      dut.io.instr.expect("h002082B3".U)
      dut.io.alu.expect(21.U)
      dut.clock.step()

      dut.io.pc.expect(36.U)
      dut.io.instr.expect("h00522023".U)
      dut.io.alu.expect(32.U)
      dut.clock.step()

      dut.io.pc.expect(40.U)
      dut.io.instr.expect("h000100B3".U)
      dut.io.alu.expect(13.U)
      dut.clock.step()

      dut.io.pc.expect(44.U)
      dut.io.instr.expect("h00028133".U)
      dut.io.alu.expect(21.U)
      dut.clock.step()

      dut.io.pc.expect(48.U)
      dut.io.instr.expect("h00420213".U)
      dut.io.alu.expect(36.U)
      dut.clock.step()

      dut.io.pc.expect(52.U)
      dut.io.instr.expect("hFFF18193".U)
      dut.io.alu.expect(1.U)
      dut.clock.step()

      dut.io.pc.expect(56.U)
      dut.io.instr.expect("hFE5FF06F".U)
      dut.clock.step()
      dut.io.pc.expect(28.U)


      // ----------------------------------------------------------
      // ITERATION 8
      // Fibonacci: 13, 21 -> 34
      // ----------------------------------------------------------

      dut.io.instr.expect("h02018063".U)
      dut.clock.step()

      dut.io.pc.expect(32.U)
      dut.io.instr.expect("h002082B3".U)
      dut.io.alu.expect(34.U)
      dut.clock.step()

      dut.io.pc.expect(36.U)
      dut.io.instr.expect("h00522023".U)
      dut.io.alu.expect(36.U)
      dut.clock.step()

      dut.io.pc.expect(40.U)
      dut.io.instr.expect("h000100B3".U)
      dut.io.alu.expect(21.U)
      dut.clock.step()

      dut.io.pc.expect(44.U)
      dut.io.instr.expect("h00028133".U)
      dut.io.alu.expect(34.U)
      dut.clock.step()

      dut.io.pc.expect(48.U)
      dut.io.instr.expect("h00420213".U)
      dut.io.alu.expect(40.U)
      dut.clock.step()

      dut.io.pc.expect(52.U)
      dut.io.instr.expect("hFFF18193".U)
      dut.io.alu.expect(0.U)
      dut.clock.step()

      dut.io.pc.expect(56.U)
      dut.io.instr.expect("hFE5FF06F".U)
      dut.clock.step()


      // ==========================================================
      // END
      // ==========================================================

      // Jump back to LOOP one final time
      dut.io.pc.expect(28.U)
      dut.io.instr.expect("h02018063".U)

      // x3 is now 0, therefore BEQ is TAKEN
      dut.clock.step()

      // END = PC 60
      dut.io.pc.expect(60.U)
      dut.io.instr.expect("h0000006F".U)

      // END: jal x0, END
      dut.clock.step()

      // Infinite self-jump
      dut.io.pc.expect(60.U)
      dut.io.instr.expect("h0000006F".U)

      dut.clock.step()

      dut.io.pc.expect(60.U)
    }
  }
}