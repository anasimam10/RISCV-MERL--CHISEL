package Hawkeye

import chisel3._
import chisel3.util._
import AluOp._

class PipelinedTopgtk(initFile: String) extends Module {

  val io = IO(new Bundle {
    val pc    = Output(UInt(32.W))
    val instr = Output(UInt(32.W))
    val alu   = Output(UInt(32.W))
    val wb    = Output(UInt(32.W))

    // Pipeline debug signals for GTKWave
    val ifidInstr = Output(UInt(32.W))
    val idexInstr = Output(UInt(32.W))

    val ifidValid  = Output(Bool())
    val idexValid  = Output(Bool())
    val exmemValid = Output(Bool())
    val memwbValid = Output(Bool())

    val stall    = Output(Bool())
    val redirect = Output(Bool())

    val forwardA = Output(UInt(2.W))
    val forwardB = Output(UInt(2.W))
  })

  // Modules

  val pc   = Module(new Programcounter(32))
  val imem = Module(new InstructionMem(initFile))

  val cu = Module(new ControlUnit)
  val cd = Module(new ControlDecode)
  val rf = Module(new RegisterFile)
  val ig = Module(new ImmediateGen)

  val a   = Module(new OperandA)
  val b   = Module(new OperandB)
  val ac  = Module(new AluControl)
  val alu = Module(new ALU)

  val bc = Module(new BranchControl)
  val ns = Module(new NextPcSelect)

  val forwardingUnit = Module(new ForwardingUnit)
  val hazardUnit     = Module(new HazardUnit)

  // Pipeline registers

  val ifidReg  = RegInit(0.U.asTypeOf(new IFIDBundle))
  val idexReg  = RegInit(0.U.asTypeOf(new IDEXBundle))
  val exmemReg = RegInit(0.U.asTypeOf(new EXMEMBundle))
  val memwbReg = RegInit(0.U.asTypeOf(new MEMWBBundle))

  // Data cache and external data memory

  val cacheController = Module(new CacheController)
  val dataMemory = Module(new DataMemory)

  val loadRequest =
    exmemReg.valid && exmemReg.memToReg && !exmemReg.link

  val storeRequest =
    exmemReg.valid && exmemReg.memWrite

  cacheController.io.cpuReq := loadRequest || storeRequest
  cacheController.io.cpuWrite := storeRequest
  cacheController.io.cpuAddr := exmemReg.aluResult
  cacheController.io.cpuWdata := exmemReg.storeData

  dataMemory.io.req := cacheController.io.memReq
  dataMemory.io.write := cacheController.io.memWrite
  dataMemory.io.addr := cacheController.io.memAddr
  dataMemory.io.wdata := cacheController.io.memWdata

  cacheController.io.memResp := dataMemory.io.respValid
  cacheController.io.memBlockData := dataMemory.io.blockData

  val memData = cacheController.io.cpuRdata
  val dataStall = cacheController.io.stall

  // IF: Instruction Fetch

  imem.io.addr := pc.io.pc

  val instr   = imem.io.inst
  val pcPlus4 = pc.io.pc + 4.U

  io.pc    := pc.io.pc
  io.instr := instr

  // ID: Instruction Decode

  val idInstr = ifidReg.instr

  val idOp  = idInstr(6, 0)
  val idRd  = idInstr(11, 7)
  val idF3  = idInstr(14, 12)
  val idRs1 = idInstr(19, 15)
  val idRs2 = idInstr(24, 20)
  val idF7  = idInstr(31, 25)

  cu.io.op := idOp

  cd.io.r     := cu.io.r
  cd.io.l     := cu.io.l
  cd.io.s     := cu.io.s
  cd.io.b     := cu.io.b
  cd.io.i     := cu.io.i
  cd.io.jr    := cu.io.jr
  cd.io.j     := cu.io.j
  cd.io.lui   := cu.io.lui
  cd.io.auipc := cu.io.auipc

  rf.io.readAddr1 := idRs1
  rf.io.readAddr2 := idRs2

  ig.io.instr := idInstr

  val idAluOp = Wire(UInt(3.W))
  idAluOp := "b000".U

  when(cu.io.r || cu.io.i) {
    idAluOp := "b010".U
  }.elsewhen(cu.io.b) {
    idAluOp := "b001".U
  }

  // Load-use hazard detection

  hazardUnit.io.ifidValid := ifidReg.valid
  hazardUnit.io.ifidRs1   := idRs1
  hazardUnit.io.ifidRs2   := idRs2

  hazardUnit.io.usesRs1 :=
    cu.io.r || cu.io.i || cu.io.l ||
    cu.io.s || cu.io.b || cu.io.jr

  hazardUnit.io.usesRs2 :=
    cu.io.r || cu.io.s || cu.io.b

  hazardUnit.io.idexValid := idexReg.valid

  hazardUnit.io.idexMemRead :=
    idexReg.memToReg && !idexReg.link

  hazardUnit.io.idexRd := idexReg.rd

  val hazardStall = hazardUnit.io.stall
  val stall = hazardStall || dataStall

  // WB: Write Back

  val wbValue = Mux(
    memwbReg.link,
    memwbReg.pc4,
    Mux(
      memwbReg.memToReg,
      memwbReg.memData,
      memwbReg.aluResult
    )
  )

  rf.io.writeAddr   := memwbReg.rd
  rf.io.writeData   := wbValue
  rf.io.writeEnable := memwbReg.valid && memwbReg.regWrite

  io.wb := wbValue

  // Forwarding Unit

  forwardingUnit.io.rs1 := idexReg.rs1
  forwardingUnit.io.rs2 := idexReg.rs2

  forwardingUnit.io.exmemValid    := exmemReg.valid
  forwardingUnit.io.exmemRegWrite := exmemReg.regWrite
  forwardingUnit.io.exmemMemToReg := exmemReg.memToReg
  forwardingUnit.io.exmemLink     := exmemReg.link
  forwardingUnit.io.exmemRd       := exmemReg.rd

  forwardingUnit.io.memwbValid    := memwbReg.valid
  forwardingUnit.io.memwbRegWrite := memwbReg.regWrite
  forwardingUnit.io.memwbRd       := memwbReg.rd

  val exmemForwardValue = Mux(
    exmemReg.link,
    exmemReg.pc4,
    exmemReg.aluResult
  )

  val exRs1 = Mux(
    forwardingUnit.io.forwardA === 1.U,
    exmemForwardValue,
    Mux(
      forwardingUnit.io.forwardA === 2.U,
      wbValue,
      idexReg.rs1Val
    )
  )

  val exRs2 = Mux(
    forwardingUnit.io.forwardB === 1.U,
    exmemForwardValue,
    Mux(
      forwardingUnit.io.forwardB === 2.U,
      wbValue,
      idexReg.rs2Val
    )
  )

  // EX: Execute

  a.io.rs1   := exRs1
  a.io.pc    := idexReg.pc
  a.io.j     := idexReg.jump
  a.io.jr    := idexReg.jalr
  a.io.lui   := idexReg.lui
  a.io.auipc := idexReg.auipc

  b.io.rs2 := exRs2
  b.io.imm := idexReg.imm
  b.io.sel := idexReg.bSel

  ac.io.aluOp  := idexReg.aluOp
  ac.io.funct3 := idexReg.funct3
  ac.io.funct7 := idexReg.funct7

  alu.io.in_A   := a.io.y.asSInt
  alu.io.in_B   := b.io.y.asSInt
  alu.io.alu_Op := ac.io.aluCtrl

  io.alu := alu.io.out.asUInt

  // Branch and Jump Control

  bc.io.a      := exRs1
  bc.io.b      := exRs2
  bc.io.f3     := idexReg.funct3
  bc.io.enable := idexReg.valid && idexReg.branch

  ns.io.taken := bc.io.taken
  ns.io.j     := idexReg.valid && idexReg.jump
  ns.io.jr    := idexReg.valid && idexReg.jalr

  val branchTarget = idexReg.pc + idexReg.imm

  val jalrTarget =
    (exRs1 + idexReg.imm) & "hFFFFFFFE".U

  val target = Mux(
    ns.io.sel === NSel.JR,
    jalrTarget,
    branchTarget
  )

  val redirect =
    idexReg.valid && (ns.io.sel =/= NSel.PC4)

  val doRedirect = redirect && !dataStall

  pc.io.target := Mux(
    doRedirect,
    target,
    pc.io.pc
  )

  pc.io.load_target := stall || doRedirect


  // Next IF/ID pipeline register

  val ifidNext = Wire(new IFIDBundle)
  ifidNext := ifidReg

  when(doRedirect) {
    ifidNext := 0.U.asTypeOf(new IFIDBundle)
  }.elsewhen(stall) {
    ifidNext := ifidReg
  }.otherwise {
    ifidNext.valid := true.B
    ifidNext.pc    := pc.io.pc
    ifidNext.pc4   := pcPlus4
    ifidNext.instr := instr
  }

  // Next ID/EX pipeline register

  val idexNext = Wire(new IDEXBundle)
  idexNext := 0.U.asTypeOf(new IDEXBundle)

  when(dataStall) {
    idexNext := idexReg
  }.elsewhen(!hazardStall && !doRedirect) {
    idexNext.valid := ifidReg.valid

    idexNext.pc    := ifidReg.pc
    idexNext.pc4   := ifidReg.pc4
    idexNext.instr := idInstr

    idexNext.rs1 := idRs1
    idexNext.rs2 := idRs2
    idexNext.rd  := idRd

    idexNext.funct3 := idF3
    idexNext.funct7 := idF7

    idexNext.rs1Val := rf.io.readData1
    idexNext.rs2Val := rf.io.readData2
    idexNext.imm    := ig.io.immd_se

    idexNext.aluOp := idAluOp
    idexNext.bSel  := cd.io.bSel

    idexNext.regWrite := cd.io.regW
    idexNext.memWrite := cd.io.memW
    idexNext.memToReg := cd.io.memToReg

    idexNext.branch := cd.io.branch

    idexNext.jump := cu.io.j
    idexNext.jalr := cu.io.jr
    idexNext.link := cd.io.link

    idexNext.lui   := cu.io.lui
    idexNext.auipc := cu.io.auipc
  }

  // Next EX/MEM pipeline register

  val exmemNext = Wire(new EXMEMBundle)
  exmemNext := 0.U.asTypeOf(new EXMEMBundle)

  when(dataStall) {
    exmemNext := exmemReg
  }.otherwise {
    exmemNext.valid     := idexReg.valid
    exmemNext.pc4       := idexReg.pc4
    exmemNext.aluResult := alu.io.out.asUInt
    exmemNext.storeData := exRs2
    exmemNext.rd        := idexReg.rd

    exmemNext.regWrite := idexReg.regWrite
    exmemNext.memWrite := idexReg.memWrite
    exmemNext.memToReg := idexReg.memToReg
    exmemNext.link     := idexReg.link
  }

  // Next MEM/WB pipeline register

  val memwbNext = Wire(new MEMWBBundle)
  memwbNext := 0.U.asTypeOf(new MEMWBBundle)

  when(!dataStall) {
    memwbNext.valid     := exmemReg.valid
    memwbNext.pc4       := exmemReg.pc4
    memwbNext.aluResult := exmemReg.aluResult
    memwbNext.memData   := memData
    memwbNext.rd        := exmemReg.rd

    memwbNext.regWrite := exmemReg.regWrite
    memwbNext.memToReg := exmemReg.memToReg
    memwbNext.link     := exmemReg.link
  }

  // Advance pipeline registers

  ifidReg  := ifidNext
  idexReg  := idexNext
  exmemReg := exmemNext
  memwbReg := memwbNext

  // Debug outputs for GTKWave

  io.ifidInstr := ifidReg.instr
  io.idexInstr := idexReg.instr

  io.ifidValid  := ifidReg.valid
  io.idexValid  := idexReg.valid
  io.exmemValid := exmemReg.valid
  io.memwbValid := memwbReg.valid

  io.stall    := stall
  io.redirect := redirect

  io.forwardA := forwardingUnit.io.forwardA
  io.forwardB := forwardingUnit.io.forwardB
}