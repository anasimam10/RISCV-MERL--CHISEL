;buildInfoPackage: chisel3, version: 3.4.3, scalaVersion: 2.12.12, sbtVersion: 1.3.10
circuit InstructionMem : 
  module InstructionMem : 
    input clock : Clock
    input reset : UInt<1>
    output io : {flip addr : UInt<32>, inst : UInt<32>}
    
    cmem imem : UInt<32>[1024] @[InstructionMem.scala 20:17]
    node _io_inst_T = shr(io.addr, 2) @[InstructionMem.scala 24:27]
    node _io_inst_T_1 = bits(_io_inst_T, 9, 0) @[InstructionMem.scala 24:18]
    infer mport io_inst_MPORT = imem[_io_inst_T_1], clock @[InstructionMem.scala 24:18]
    io.inst <= io_inst_MPORT @[InstructionMem.scala 24:11]
    
