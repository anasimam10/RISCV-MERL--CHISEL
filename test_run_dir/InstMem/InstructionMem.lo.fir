circuit InstructionMem :
  module InstructionMem :
    input clock : Clock
    input reset : UInt<1>
    input io_addr : UInt<32>
    output io_inst : UInt<32>

    mem imem : @[InstructionMem.scala 21:17]
      data-type => UInt<32>
      depth => 1024
      read-latency => 0
      write-latency => 1
      reader => io_inst_MPORT
      read-under-write => undefined
    node _io_inst_T = shr(io_addr, 2) @[InstructionMem.scala 25:27]
    node _io_inst_T_1 = bits(_io_inst_T, 9, 0) @[InstructionMem.scala 25:18]
    io_inst <= imem.io_inst_MPORT.data @[InstructionMem.scala 25:11]
    imem.io_inst_MPORT.addr <= _io_inst_T_1 @[InstructionMem.scala 25:18]
    imem.io_inst_MPORT.en <= UInt<1>("h1") @[InstructionMem.scala 25:18]
    imem.io_inst_MPORT.clk <= clock @[InstructionMem.scala 25:18]
