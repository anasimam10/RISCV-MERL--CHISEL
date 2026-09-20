package Hawkeye

import chisel3._
import chisel3.util._
import AluOp._

class Top(initFile: String) extends Module {

  val io = IO(new Bundle {
    val pc = Output(UInt(32.W))
    val instr = Output(UInt(32.W))
    val alu = Output(UInt(32.W))
    val wb = Output(UInt(32.W))
  })

  val pc = Module(new Programcounter(32))
  val imem = Module(new InstructionMem(initFile))

  val cu = Module(new ControlUnit)
  val cd = Module(new ControlDecode)

  val rf = Module(new RegisterFile)
  val ig = Module(new ImmediateGen)

  val a = Module(new OperandA)
  val b = Module(new OperandB)

  val ac = Module(new AluControl)
  val alu = Module(new ALU)

  val bc = Module(new BranchControl)
  val ns = Module(new NextPcSelect)

  imem.io.addr := pc.io.pc

  val instr = imem.io.inst

  val op = instr(6, 0)
  val rd = instr(11, 7)
  val f3 = instr(14, 12)
  val rs1 = instr(19, 15)
  val rs2 = instr(24, 20)
  val f7 = instr(31, 25)

  io.pc := pc.io.pc
  io.instr := instr

  cu.io.op := op

  cd.io.r := cu.io.r
  cd.io.l := cu.io.l
  cd.io.s := cu.io.s
  cd.io.b := cu.io.b
  cd.io.i := cu.io.i
  cd.io.jr := cu.io.jr
  cd.io.j := cu.io.j
  cd.io.lui := cu.io.lui
  cd.io.auipc := cu.io.auipc

  rf.io.readAddr1 := rs1
  rf.io.readAddr2 := rs2
  rf.io.writeAddr := rd
  rf.io.writeEnable := cd.io.regW

  ig.io.instr := instr

  a.io.rs1 := rf.io.readData1
  a.io.pc := pc.io.pc
  a.io.j := cu.io.j
  a.io.jr := cu.io.jr
  a.io.lui := cu.io.lui
  a.io.auipc := cu.io.auipc

  b.io.rs2 := rf.io.readData2
  b.io.imm := ig.io.immd_se
  b.io.sel := cd.io.bSel

  val aluOp = Wire(UInt(3.W))

  aluOp := "b000".U

  when(cu.io.r || cu.io.i) {
    aluOp := "b010".U
  }.elsewhen(cu.io.b) {
    aluOp := "b001".U
  }

  ac.io.aluOp := aluOp
  ac.io.funct3 := f3
  ac.io.funct7 := f7

  alu.io.in_A := a.io.y.asSInt
  alu.io.in_B := b.io.y.asSInt
  alu.io.alu_Op := ac.io.aluCtrl

  io.alu := alu.io.out.asUInt

  bc.io.a := rf.io.readData1
  bc.io.b := rf.io.readData2
  bc.io.f3 := f3
  bc.io.enable := cd.io.branch

  ns.io.taken := bc.io.taken
  ns.io.j := cu.io.j
  ns.io.jr := cu.io.jr

  val branchTarget = pc.io.pc + ig.io.immd_se

  val jalrTarget =
    (rf.io.readData1 + ig.io.immd_se) & "hFFFFFFFE".U

  val target = Mux(
    ns.io.sel === NSel.JR,
    jalrTarget,
    branchTarget
  )

  pc.io.target := target
  pc.io.load_target := ns.io.sel =/= NSel.PC4

  val dmem = Mem(4096, UInt(32.W))

  val memAddr = alu.io.out.asUInt()(11, 2)

  when(cd.io.memW) {
    dmem(memAddr) := rf.io.readData2
  }

  val memData = dmem(memAddr)

  val normalWb = Mux(
    cd.io.memToReg,
    memData,
    alu.io.out.asUInt
  )

  val wb = Mux(
    cd.io.link,
    pc.io.pc + 4.U,
    normalWb
  )

  rf.io.writeData := wb

  io.wb := wb
}
