circuit BranchControl :
  module BranchControl :
    input clock : Clock
    input reset : UInt<1>
    input io_a : UInt<32>
    input io_b : UInt<32>
    input io_f3 : UInt<3>
    input io_enable : UInt<1>
    output io_taken : UInt<1>

    node _T = eq(UInt<1>("h0"), io_f3) @[Conditional.scala 37:30]
    node _io_taken_T = eq(io_a, io_b) @[BranchControl.scala 21:26]
    node _T_1 = eq(UInt<1>("h1"), io_f3) @[Conditional.scala 37:30]
    node _io_taken_T_1 = neq(io_a, io_b) @[BranchControl.scala 24:26]
    node _T_2 = eq(UInt<3>("h4"), io_f3) @[Conditional.scala 37:30]
    node _io_taken_T_2 = asSInt(io_a) @[BranchControl.scala 27:26]
    node _io_taken_T_3 = asSInt(io_b) @[BranchControl.scala 27:40]
    node _io_taken_T_4 = lt(_io_taken_T_2, _io_taken_T_3) @[BranchControl.scala 27:33]
    node _T_3 = eq(UInt<3>("h5"), io_f3) @[Conditional.scala 37:30]
    node _io_taken_T_5 = asSInt(io_a) @[BranchControl.scala 30:26]
    node _io_taken_T_6 = asSInt(io_b) @[BranchControl.scala 30:41]
    node _io_taken_T_7 = geq(_io_taken_T_5, _io_taken_T_6) @[BranchControl.scala 30:33]
    node _T_4 = eq(UInt<3>("h6"), io_f3) @[Conditional.scala 37:30]
    node _io_taken_T_8 = lt(io_a, io_b) @[BranchControl.scala 33:26]
    node _T_5 = eq(UInt<3>("h7"), io_f3) @[Conditional.scala 37:30]
    node _io_taken_T_9 = geq(io_a, io_b) @[BranchControl.scala 36:26]
    node _GEN_0 = mux(_T_5, _io_taken_T_9, UInt<1>("h0")) @[Conditional.scala 39:67 BranchControl.scala 36:18 BranchControl.scala 15:12]
    node _GEN_1 = mux(_T_4, _io_taken_T_8, _GEN_0) @[Conditional.scala 39:67 BranchControl.scala 33:18]
    node _GEN_2 = mux(_T_3, _io_taken_T_7, _GEN_1) @[Conditional.scala 39:67 BranchControl.scala 30:18]
    node _GEN_3 = mux(_T_2, _io_taken_T_4, _GEN_2) @[Conditional.scala 39:67 BranchControl.scala 27:18]
    node _GEN_4 = mux(_T_1, _io_taken_T_1, _GEN_3) @[Conditional.scala 39:67 BranchControl.scala 24:18]
    node _GEN_5 = mux(_T, _io_taken_T, _GEN_4) @[Conditional.scala 40:58 BranchControl.scala 21:18]
    node _GEN_6 = mux(io_enable, _GEN_5, UInt<1>("h0")) @[BranchControl.scala 17:19 BranchControl.scala 15:12]
    io_taken <= _GEN_6
