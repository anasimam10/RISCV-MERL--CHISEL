circuit Programcounter :
  module Programcounter :
    input clock : Clock
    input reset : UInt<1>
    input io_target : UInt<8>
    input io_load_target : UInt<1>
    output io_pc : UInt<8>
    output io_next_pc : UInt<8>

    reg pc_reg : UInt<8>, clock with :
      reset => (UInt<1>("h0"), pc_reg) @[Programcounter.scala 13:23]
    node _pc_reg_T = add(pc_reg, UInt<3>("h4")) @[Programcounter.scala 18:22]
    node _pc_reg_T_1 = tail(_pc_reg_T, 1) @[Programcounter.scala 18:22]
    node _GEN_0 = mux(io_load_target, io_target, _pc_reg_T_1) @[Programcounter.scala 15:24 Programcounter.scala 16:12 Programcounter.scala 18:12]
    node _io_next_pc_T = add(pc_reg, UInt<3>("h4")) @[Programcounter.scala 26:26]
    node _io_next_pc_T_1 = tail(_io_next_pc_T, 1) @[Programcounter.scala 26:26]
    node _GEN_1 = mux(io_load_target, io_target, _io_next_pc_T_1) @[Programcounter.scala 23:24 Programcounter.scala 24:16 Programcounter.scala 26:16]
    io_pc <= pc_reg @[Programcounter.scala 21:9]
    io_next_pc <= _GEN_1
    pc_reg <= mux(reset, UInt<8>("h0"), _GEN_0) @[Programcounter.scala 13:23 Programcounter.scala 13:23]
