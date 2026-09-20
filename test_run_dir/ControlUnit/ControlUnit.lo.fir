circuit ControlUnit :
  module TypeDecode :
    input clock : Clock
    input reset : UInt<1>
    input io_op : UInt<7>
    output io_r : UInt<1>
    output io_l : UInt<1>
    output io_s : UInt<1>
    output io_b : UInt<1>
    output io_i : UInt<1>
    output io_jr : UInt<1>
    output io_j : UInt<1>
    output io_lui : UInt<1>
    output io_auipc : UInt<1>

    node _io_r_T = eq(io_op, UInt<6>("h33")) @[TypeDecode.scala 19:17]
    node _io_l_T = eq(io_op, UInt<2>("h3")) @[TypeDecode.scala 20:17]
    node _io_s_T = eq(io_op, UInt<6>("h23")) @[TypeDecode.scala 21:17]
    node _io_b_T = eq(io_op, UInt<7>("h63")) @[TypeDecode.scala 22:17]
    node _io_i_T = eq(io_op, UInt<5>("h13")) @[TypeDecode.scala 23:17]
    node _io_jr_T = eq(io_op, UInt<7>("h67")) @[TypeDecode.scala 24:18]
    node _io_j_T = eq(io_op, UInt<7>("h6f")) @[TypeDecode.scala 25:17]
    node _io_lui_T = eq(io_op, UInt<6>("h37")) @[TypeDecode.scala 26:19]
    node _io_auipc_T = eq(io_op, UInt<5>("h17")) @[TypeDecode.scala 27:21]
    io_r <= _io_r_T @[TypeDecode.scala 19:8]
    io_l <= _io_l_T @[TypeDecode.scala 20:8]
    io_s <= _io_s_T @[TypeDecode.scala 21:8]
    io_b <= _io_b_T @[TypeDecode.scala 22:8]
    io_i <= _io_i_T @[TypeDecode.scala 23:8]
    io_jr <= _io_jr_T @[TypeDecode.scala 24:9]
    io_j <= _io_j_T @[TypeDecode.scala 25:8]
    io_lui <= _io_lui_T @[TypeDecode.scala 26:10]
    io_auipc <= _io_auipc_T @[TypeDecode.scala 27:12]

  module ControlUnit :
    input clock : Clock
    input reset : UInt<1>
    input io_op : UInt<7>
    output io_r : UInt<1>
    output io_l : UInt<1>
    output io_s : UInt<1>
    output io_b : UInt<1>
    output io_i : UInt<1>
    output io_jr : UInt<1>
    output io_j : UInt<1>
    output io_lui : UInt<1>
    output io_auipc : UInt<1>

    inst td of TypeDecode @[ControlUnit.scala 19:18]
    io_r <= td.io_r @[ControlUnit.scala 23:8]
    io_l <= td.io_l @[ControlUnit.scala 24:8]
    io_s <= td.io_s @[ControlUnit.scala 25:8]
    io_b <= td.io_b @[ControlUnit.scala 26:8]
    io_i <= td.io_i @[ControlUnit.scala 27:8]
    io_jr <= td.io_jr @[ControlUnit.scala 28:9]
    io_j <= td.io_j @[ControlUnit.scala 29:8]
    io_lui <= td.io_lui @[ControlUnit.scala 30:10]
    io_auipc <= td.io_auipc @[ControlUnit.scala 31:12]
    td.clock <= clock
    td.reset <= reset
    td.io_op <= io_op @[ControlUnit.scala 21:12]
