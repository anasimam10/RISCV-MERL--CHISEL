circuit ControlDecode :
  module ControlDecode :
    input clock : Clock
    input reset : UInt<1>
    input io_r : UInt<1>
    input io_l : UInt<1>
    input io_s : UInt<1>
    input io_b : UInt<1>
    input io_i : UInt<1>
    input io_jr : UInt<1>
    input io_j : UInt<1>
    input io_lui : UInt<1>
    input io_auipc : UInt<1>
    output io_memW : UInt<1>
    output io_memR : UInt<1>
    output io_regW : UInt<1>
    output io_memToReg : UInt<1>
    output io_branch : UInt<1>
    output io_bImm : UInt<1>
    output io_aSel : UInt<2>
    output io_bSel : UInt<1>
    output io_link : UInt<1>

    node _GEN_0 = mux(io_auipc, UInt<1>("h1"), UInt<1>("h0")) @[ControlDecode.scala 88:23 ControlDecode.scala 89:13 ControlDecode.scala 32:11]
    node _GEN_1 = mux(io_lui, UInt<1>("h1"), _GEN_0) @[ControlDecode.scala 83:21 ControlDecode.scala 84:13]
    node _GEN_2 = mux(io_lui, UInt<2>("h2"), _GEN_0) @[ControlDecode.scala 83:21 ControlDecode.scala 85:13]
    node _GEN_3 = mux(io_j, UInt<1>("h1"), _GEN_1) @[ControlDecode.scala 77:19 ControlDecode.scala 78:13]
    node _GEN_4 = mux(io_j, UInt<1>("h1"), UInt<1>("h0")) @[ControlDecode.scala 77:19 ControlDecode.scala 79:13 ControlDecode.scala 41:11]
    node _GEN_5 = mux(io_j, UInt<1>("h1"), _GEN_2) @[ControlDecode.scala 77:19 ControlDecode.scala 80:13]
    node _GEN_6 = mux(io_jr, UInt<1>("h1"), _GEN_3) @[ControlDecode.scala 71:20 ControlDecode.scala 72:13]
    node _GEN_7 = mux(io_jr, UInt<1>("h1"), _GEN_4) @[ControlDecode.scala 71:20 ControlDecode.scala 73:13]
    node _GEN_8 = mux(io_jr, UInt<1>("h0"), _GEN_5) @[ControlDecode.scala 71:20 ControlDecode.scala 74:13]
    node _GEN_9 = mux(io_i, UInt<1>("h1"), _GEN_6) @[ControlDecode.scala 66:19 ControlDecode.scala 67:13]
    node _GEN_10 = mux(io_i, UInt<1>("h0"), _GEN_8) @[ControlDecode.scala 66:19 ControlDecode.scala 68:13]
    node _GEN_11 = mux(io_i, UInt<1>("h0"), _GEN_7) @[ControlDecode.scala 66:19 ControlDecode.scala 41:11]
    node _GEN_12 = mux(io_b, UInt<1>("h1"), UInt<1>("h0")) @[ControlDecode.scala 60:19 ControlDecode.scala 61:15 ControlDecode.scala 34:13]
    node _GEN_13 = mux(io_b, UInt<1>("h0"), _GEN_10) @[ControlDecode.scala 60:19 ControlDecode.scala 63:13]
    node _GEN_14 = mux(io_b, UInt<1>("h0"), _GEN_9) @[ControlDecode.scala 60:19 ControlDecode.scala 64:13]
    node _GEN_15 = mux(io_b, UInt<1>("h0"), _GEN_11) @[ControlDecode.scala 60:19 ControlDecode.scala 41:11]
    node _GEN_16 = mux(io_s, UInt<1>("h1"), UInt<1>("h0")) @[ControlDecode.scala 55:19 ControlDecode.scala 56:13 ControlDecode.scala 30:11]
    node _GEN_17 = mux(io_s, UInt<1>("h0"), _GEN_13) @[ControlDecode.scala 55:19 ControlDecode.scala 57:13]
    node _GEN_18 = mux(io_s, UInt<1>("h1"), _GEN_14) @[ControlDecode.scala 55:19 ControlDecode.scala 58:13]
    node _GEN_19 = mux(io_s, UInt<1>("h0"), _GEN_12) @[ControlDecode.scala 55:19 ControlDecode.scala 34:13]
    node _GEN_20 = mux(io_s, UInt<1>("h0"), _GEN_14) @[ControlDecode.scala 55:19 ControlDecode.scala 32:11]
    node _GEN_21 = mux(io_s, UInt<1>("h0"), _GEN_15) @[ControlDecode.scala 55:19 ControlDecode.scala 41:11]
    node _GEN_22 = mux(io_l, UInt<1>("h1"), _GEN_20) @[ControlDecode.scala 48:19 ControlDecode.scala 49:13]
    node _GEN_23 = mux(io_l, UInt<1>("h1"), UInt<1>("h0")) @[ControlDecode.scala 48:19 ControlDecode.scala 50:13 ControlDecode.scala 31:11]
    node _GEN_24 = mux(io_l, UInt<1>("h0"), _GEN_17) @[ControlDecode.scala 48:19 ControlDecode.scala 52:13]
    node _GEN_25 = mux(io_l, UInt<1>("h1"), _GEN_18) @[ControlDecode.scala 48:19 ControlDecode.scala 53:13]
    node _GEN_26 = mux(io_l, UInt<1>("h0"), _GEN_16) @[ControlDecode.scala 48:19 ControlDecode.scala 30:11]
    node _GEN_27 = mux(io_l, UInt<1>("h0"), _GEN_19) @[ControlDecode.scala 48:19 ControlDecode.scala 34:13]
    node _GEN_28 = mux(io_l, UInt<1>("h0"), _GEN_21) @[ControlDecode.scala 48:19 ControlDecode.scala 41:11]
    node _GEN_29 = mux(io_r, UInt<1>("h1"), _GEN_22) @[ControlDecode.scala 43:14 ControlDecode.scala 44:13]
    node _GEN_30 = mux(io_r, UInt<1>("h0"), _GEN_24) @[ControlDecode.scala 43:14 ControlDecode.scala 45:13]
    node _GEN_31 = mux(io_r, UInt<1>("h0"), _GEN_25) @[ControlDecode.scala 43:14 ControlDecode.scala 46:13]
    node _GEN_32 = mux(io_r, UInt<1>("h0"), _GEN_23) @[ControlDecode.scala 43:14 ControlDecode.scala 31:11]
    node _GEN_33 = mux(io_r, UInt<1>("h0"), _GEN_26) @[ControlDecode.scala 43:14 ControlDecode.scala 30:11]
    node _GEN_34 = mux(io_r, UInt<1>("h0"), _GEN_27) @[ControlDecode.scala 43:14 ControlDecode.scala 34:13]
    node _GEN_35 = mux(io_r, UInt<1>("h0"), _GEN_28) @[ControlDecode.scala 43:14 ControlDecode.scala 41:11]
    io_memW <= _GEN_33
    io_memR <= _GEN_32
    io_regW <= _GEN_29
    io_memToReg <= _GEN_32
    io_branch <= _GEN_34
    io_bImm <= _GEN_34
    io_aSel <= _GEN_30
    io_bSel <= _GEN_31
    io_link <= _GEN_35
