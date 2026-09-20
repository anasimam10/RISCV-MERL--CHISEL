;buildInfoPackage: chisel3, version: 3.4.3, scalaVersion: 2.12.12, sbtVersion: 1.3.10
circuit ControlUnit : 
  module TypeDecode : 
    input clock : Clock
    input reset : Reset
    output io : {flip op : UInt<7>, r : UInt<1>, l : UInt<1>, s : UInt<1>, b : UInt<1>, i : UInt<1>, jr : UInt<1>, j : UInt<1>, lui : UInt<1>, auipc : UInt<1>}
    
    node _io_r_T = eq(io.op, UInt<6>("h033")) @[TypeDecode.scala 19:17]
    io.r <= _io_r_T @[TypeDecode.scala 19:8]
    node _io_l_T = eq(io.op, UInt<2>("h03")) @[TypeDecode.scala 20:17]
    io.l <= _io_l_T @[TypeDecode.scala 20:8]
    node _io_s_T = eq(io.op, UInt<6>("h023")) @[TypeDecode.scala 21:17]
    io.s <= _io_s_T @[TypeDecode.scala 21:8]
    node _io_b_T = eq(io.op, UInt<7>("h063")) @[TypeDecode.scala 22:17]
    io.b <= _io_b_T @[TypeDecode.scala 22:8]
    node _io_i_T = eq(io.op, UInt<5>("h013")) @[TypeDecode.scala 23:17]
    io.i <= _io_i_T @[TypeDecode.scala 23:8]
    node _io_jr_T = eq(io.op, UInt<7>("h067")) @[TypeDecode.scala 24:18]
    io.jr <= _io_jr_T @[TypeDecode.scala 24:9]
    node _io_j_T = eq(io.op, UInt<7>("h06f")) @[TypeDecode.scala 25:17]
    io.j <= _io_j_T @[TypeDecode.scala 25:8]
    node _io_lui_T = eq(io.op, UInt<6>("h037")) @[TypeDecode.scala 26:19]
    io.lui <= _io_lui_T @[TypeDecode.scala 26:10]
    node _io_auipc_T = eq(io.op, UInt<5>("h017")) @[TypeDecode.scala 27:21]
    io.auipc <= _io_auipc_T @[TypeDecode.scala 27:12]
    
  module ControlUnit : 
    input clock : Clock
    input reset : UInt<1>
    output io : {flip op : UInt<7>, r : UInt<1>, l : UInt<1>, s : UInt<1>, b : UInt<1>, i : UInt<1>, jr : UInt<1>, j : UInt<1>, lui : UInt<1>, auipc : UInt<1>}
    
    inst td of TypeDecode @[ControlUnit.scala 19:18]
    td.clock <= clock
    td.reset <= reset
    td.io.op <= io.op @[ControlUnit.scala 21:12]
    io.r <= td.io.r @[ControlUnit.scala 23:8]
    io.l <= td.io.l @[ControlUnit.scala 24:8]
    io.s <= td.io.s @[ControlUnit.scala 25:8]
    io.b <= td.io.b @[ControlUnit.scala 26:8]
    io.i <= td.io.i @[ControlUnit.scala 27:8]
    io.jr <= td.io.jr @[ControlUnit.scala 28:9]
    io.j <= td.io.j @[ControlUnit.scala 29:8]
    io.lui <= td.io.lui @[ControlUnit.scala 30:10]
    io.auipc <= td.io.auipc @[ControlUnit.scala 31:12]
    
