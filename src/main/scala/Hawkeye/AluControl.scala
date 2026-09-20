package Hawkeye
import chisel3._
import chisel3.util._
import AluOp._

class AluControl extends Module {

  val io = IO(new Bundle {

    val aluOp = Input(UInt(3.W))
    val funct3 = Input(UInt(3.W))
    val funct7 = Input(UInt(7.W))

    val aluCtrl = Output(UInt(4.W))
  })

  io.aluCtrl := ALU_ADD

  switch(io.aluOp) {

    is("b000".U) {
      io.aluCtrl := ALU_ADD
    }

    is("b001".U) {
      io.aluCtrl := ALU_SUB
    }

    is("b010".U) {

      switch(io.funct3) {

        is(FUNCT3_ADD_SUB) {

          when(io.funct7 === FUNCT7_ALT) {
            io.aluCtrl := ALU_SUB
          }.otherwise {
            io.aluCtrl := ALU_ADD
          }
        }

        is(FUNCT3_SLL) {
          io.aluCtrl := ALU_SLL
        }

        is(FUNCT3_SLT) {
          io.aluCtrl := ALU_SLT
        }

        is(FUNCT3_SLTU) {
          io.aluCtrl := ALU_SLTU
        }

        is(FUNCT3_XOR) {
          io.aluCtrl := ALU_XOR
        }

        is(FUNCT3_SRL_SRA) {

          when(io.funct7 === FUNCT7_ALT) {
            io.aluCtrl := ALU_SRA
          }.otherwise {
            io.aluCtrl := ALU_SRL
          }
        }

        is(FUNCT3_OR) {
          io.aluCtrl := ALU_OR
        }

        is(FUNCT3_AND) {
          io.aluCtrl := ALU_AND
        }
      }
    }
  }
}