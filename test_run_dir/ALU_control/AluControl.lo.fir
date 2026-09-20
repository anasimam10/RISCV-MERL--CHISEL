circuit AluControl :
  module AluControl :
    input clock : Clock
    input reset : UInt<1>
    input io_aluOp : UInt<3>
    input io_funct3 : UInt<3>
    input io_funct7 : UInt<7>
    output io_aluCtrl : UInt<4>

    node _T = eq(UInt<1>("h0"), io_aluOp) @[Conditional.scala 37:30]
    node _T_1 = eq(UInt<1>("h1"), io_aluOp) @[Conditional.scala 37:30]
    node _T_2 = eq(UInt<2>("h2"), io_aluOp) @[Conditional.scala 37:30]
    node _T_3 = eq(UInt<3>("h0"), io_funct3) @[Conditional.scala 37:30]
    node _T_4 = eq(io_funct7, UInt<7>("h20")) @[AluControl.scala 35:26]
    node _GEN_0 = mux(_T_4, UInt<4>("h1"), UInt<4>("h0")) @[AluControl.scala 35:42 AluControl.scala 36:24 AluControl.scala 38:24]
    node _T_5 = eq(UInt<3>("h1"), io_funct3) @[Conditional.scala 37:30]
    node _T_6 = eq(UInt<3>("h2"), io_funct3) @[Conditional.scala 37:30]
    node _T_7 = eq(UInt<3>("h3"), io_funct3) @[Conditional.scala 37:30]
    node _T_8 = eq(UInt<3>("h4"), io_funct3) @[Conditional.scala 37:30]
    node _T_9 = eq(UInt<3>("h5"), io_funct3) @[Conditional.scala 37:30]
    node _T_10 = eq(io_funct7, UInt<7>("h20")) @[AluControl.scala 60:26]
    node _GEN_1 = mux(_T_10, UInt<4>("h9"), UInt<4>("h8")) @[AluControl.scala 60:42 AluControl.scala 61:24 AluControl.scala 63:24]
    node _T_11 = eq(UInt<3>("h6"), io_funct3) @[Conditional.scala 37:30]
    node _T_12 = eq(UInt<3>("h7"), io_funct3) @[Conditional.scala 37:30]
    node _GEN_2 = mux(_T_12, UInt<4>("h2"), UInt<4>("h0")) @[Conditional.scala 39:67 AluControl.scala 72:22 AluControl.scala 17:14]
    node _GEN_3 = mux(_T_11, UInt<4>("h3"), _GEN_2) @[Conditional.scala 39:67 AluControl.scala 68:22]
    node _GEN_4 = mux(_T_9, _GEN_1, _GEN_3) @[Conditional.scala 39:67]
    node _GEN_5 = mux(_T_8, UInt<4>("h4"), _GEN_4) @[Conditional.scala 39:67 AluControl.scala 55:22]
    node _GEN_6 = mux(_T_7, UInt<4>("h7"), _GEN_5) @[Conditional.scala 39:67 AluControl.scala 51:22]
    node _GEN_7 = mux(_T_6, UInt<4>("h5"), _GEN_6) @[Conditional.scala 39:67 AluControl.scala 47:22]
    node _GEN_8 = mux(_T_5, UInt<4>("h6"), _GEN_7) @[Conditional.scala 39:67 AluControl.scala 43:22]
    node _GEN_9 = mux(_T_3, _GEN_0, _GEN_8) @[Conditional.scala 40:58]
    node _GEN_10 = mux(_T_2, _GEN_9, UInt<4>("h0")) @[Conditional.scala 39:67 AluControl.scala 17:14]
    node _GEN_11 = mux(_T_1, UInt<4>("h1"), _GEN_10) @[Conditional.scala 39:67 AluControl.scala 26:18]
    node _GEN_12 = mux(_T, UInt<4>("h0"), _GEN_11) @[Conditional.scala 40:58 AluControl.scala 22:18]
    io_aluCtrl <= _GEN_12
