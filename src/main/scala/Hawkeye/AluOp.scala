package Hawkeye
import chisel3._

object AluOp {

  val ALU_ADD  = 0.U(4.W)
  val ALU_SUB  = 1.U(4.W)
  val ALU_AND  = 2.U(4.W)
  val ALU_OR   = 3.U(4.W)
  val ALU_XOR  = 4.U(4.W)
  val ALU_SLT  = 5.U(4.W)
  val ALU_SLL  = 6.U(4.W)
  val ALU_SLTU = 7.U(4.W)
  val ALU_SRL  = 8.U(4.W)
  val ALU_SRA  = 9.U(4.W)

  val FUNCT3_ADD_SUB = "b000".U(3.W)
  val FUNCT3_SLL     = "b001".U(3.W)
  val FUNCT3_SLT     = "b010".U(3.W)
  val FUNCT3_SLTU    = "b011".U(3.W)
  val FUNCT3_XOR     = "b100".U(3.W)
  val FUNCT3_SRL_SRA = "b101".U(3.W)
  val FUNCT3_OR      = "b110".U(3.W)
  val FUNCT3_AND     = "b111".U(3.W)

  val FUNCT7_NORMAL = "b0000000".U(7.W)
  val FUNCT7_ALT    = "b0100000".U(7.W)

  val FUNCT3_BEQ  = "b000".U(3.W)
  val FUNCT3_BNE  = "b001".U(3.W)
  val FUNCT3_BLT  = "b100".U(3.W)
  val FUNCT3_BGE  = "b101".U(3.W)
  val FUNCT3_BLTU = "b110".U(3.W)
  val FUNCT3_BGEU = "b111".U(3.W)

  val FUNCT3_LB = "b000".U(3.W)
  val FUNCT3_LH = "b001".U(3.W)
  val FUNCT3_LW = "b010".U(3.W)

  val FUNCT3_SB = "b000".U(3.W)
  val FUNCT3_SH = "b001".U(3.W)
  val FUNCT3_SW = "b010".U(3.W)
}

trait Config {

  val WLEN = 32

  val AluOp_SIG_LEN = 4

  val RegFile_LEN = 32
}