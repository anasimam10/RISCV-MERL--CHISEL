package Hawkeye
import chisel3._
import chiseltest._
import org.scalatest.FreeSpec
import AluOp._

class AluControltest extends FreeSpec with ChiselScalatestTester {
  
    "ALU control" in {
      test(new AluControl) { dut =>

        dut.io.aluOp.poke(0.U)
        dut.io.funct3.poke(0.U)
        dut.io.funct7.poke(0.U)
        dut.clock.step()
        dut.io.aluCtrl.expect(ALU_ADD)

        dut.io.aluOp.poke(1.U)
        dut.clock.step()
        dut.io.aluCtrl.expect(ALU_SUB)

        dut.io.aluOp.poke(2.U)

        dut.io.funct3.poke(FUNCT3_ADD_SUB)
        dut.io.funct7.poke(0.U)
        dut.clock.step()
        dut.io.aluCtrl.expect(ALU_ADD)

        dut.io.funct7.poke(FUNCT7_ALT)
        dut.clock.step()
        dut.io.aluCtrl.expect(ALU_SUB)

        dut.io.funct3.poke(FUNCT3_SLL)
        dut.clock.step()
        dut.io.aluCtrl.expect(ALU_SLL)

        dut.io.funct3.poke(FUNCT3_SLT)
        dut.clock.step()
        dut.io.aluCtrl.expect(ALU_SLT)

        dut.io.funct3.poke(FUNCT3_SLTU)
        dut.clock.step()
        dut.io.aluCtrl.expect(ALU_SLTU)

        dut.io.funct3.poke(FUNCT3_XOR)
        dut.clock.step()
        dut.io.aluCtrl.expect(ALU_XOR)

        dut.io.funct3.poke(FUNCT3_SRL_SRA)
        dut.io.funct7.poke(0.U)
        dut.clock.step()
        dut.io.aluCtrl.expect(ALU_SRL)

        dut.io.funct7.poke(FUNCT7_ALT)
        dut.clock.step()
        dut.io.aluCtrl.expect(ALU_SRA)

        dut.io.funct3.poke(FUNCT3_OR)
        dut.clock.step()
        dut.io.aluCtrl.expect(ALU_OR)

        dut.io.funct3.poke(FUNCT3_AND)
        dut.clock.step()
        dut.io.aluCtrl.expect(ALU_AND)
      }
    }
  }