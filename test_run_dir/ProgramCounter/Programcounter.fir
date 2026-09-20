;buildInfoPackage: chisel3, version: 3.4.3, scalaVersion: 2.12.12, sbtVersion: 1.3.10
circuit Programcounter : 
  module Programcounter : 
    input clock : Clock
    input reset : UInt<1>
    output io : {flip target : UInt<8>, flip load_target : UInt<1>, pc : UInt<8>, next_pc : UInt<8>}
    
    reg pc_reg : UInt<8>, clock with : (reset => (reset, UInt<8>("h00"))) @[Programcounter.scala 13:23]
    when io.load_target : @[Programcounter.scala 15:24]
      pc_reg <= io.target @[Programcounter.scala 16:12]
      skip @[Programcounter.scala 15:24]
    else : @[Programcounter.scala 17:15]
      node _pc_reg_T = add(pc_reg, UInt<3>("h04")) @[Programcounter.scala 18:22]
      node _pc_reg_T_1 = tail(_pc_reg_T, 1) @[Programcounter.scala 18:22]
      pc_reg <= _pc_reg_T_1 @[Programcounter.scala 18:12]
      skip @[Programcounter.scala 17:15]
    io.pc <= pc_reg @[Programcounter.scala 21:9]
    when io.load_target : @[Programcounter.scala 23:24]
      io.next_pc <= io.target @[Programcounter.scala 24:16]
      skip @[Programcounter.scala 23:24]
    else : @[Programcounter.scala 25:15]
      node _io_next_pc_T = add(pc_reg, UInt<3>("h04")) @[Programcounter.scala 26:26]
      node _io_next_pc_T_1 = tail(_io_next_pc_T, 1) @[Programcounter.scala 26:26]
      io.next_pc <= _io_next_pc_T_1 @[Programcounter.scala 26:16]
      skip @[Programcounter.scala 25:15]
    
