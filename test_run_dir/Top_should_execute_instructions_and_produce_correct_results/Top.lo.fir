circuit Top :
  module Programcounter :
    input clock : Clock
    input reset : UInt<1>
    input io_target : UInt<32>
    input io_load_target : UInt<1>
    output io_pc : UInt<32>
    output io_next_pc : UInt<32>

    reg pc_reg : UInt<32>, clock with :
      reset => (UInt<1>("h0"), pc_reg) @[Programcounter.scala 13:23]
    node _pc_reg_T = add(pc_reg, UInt<3>("h4")) @[Programcounter.scala 18:22]
    node _pc_reg_T_1 = tail(_pc_reg_T, 1) @[Programcounter.scala 18:22]
    node _GEN_0 = mux(io_load_target, io_target, _pc_reg_T_1) @[Programcounter.scala 15:24 Programcounter.scala 16:12 Programcounter.scala 18:12]
    node _io_next_pc_T = add(pc_reg, UInt<3>("h4")) @[Programcounter.scala 26:26]
    node _io_next_pc_T_1 = tail(_io_next_pc_T, 1) @[Programcounter.scala 26:26]
    node _GEN_1 = mux(io_load_target, io_target, _io_next_pc_T_1) @[Programcounter.scala 23:24 Programcounter.scala 24:16 Programcounter.scala 26:16]
    io_pc <= pc_reg @[Programcounter.scala 21:9]
    io_next_pc <= _GEN_1
    pc_reg <= mux(reset, UInt<32>("h0"), _GEN_0) @[Programcounter.scala 13:23 Programcounter.scala 13:23]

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

  module RegisterFile :
    input clock : Clock
    input reset : UInt<1>
    input io_readAddr1 : UInt<5>
    input io_readAddr2 : UInt<5>
    output io_readData1 : UInt<32>
    output io_readData2 : UInt<32>
    input io_writeEnable : UInt<1>
    input io_writeAddr : UInt<5>
    input io_writeData : UInt<32>

    reg registers_0 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_0) @[RegisterFile.scala 21:22]
    reg registers_1 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_1) @[RegisterFile.scala 21:22]
    reg registers_2 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_2) @[RegisterFile.scala 21:22]
    reg registers_3 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_3) @[RegisterFile.scala 21:22]
    reg registers_4 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_4) @[RegisterFile.scala 21:22]
    reg registers_5 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_5) @[RegisterFile.scala 21:22]
    reg registers_6 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_6) @[RegisterFile.scala 21:22]
    reg registers_7 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_7) @[RegisterFile.scala 21:22]
    reg registers_8 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_8) @[RegisterFile.scala 21:22]
    reg registers_9 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_9) @[RegisterFile.scala 21:22]
    reg registers_10 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_10) @[RegisterFile.scala 21:22]
    reg registers_11 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_11) @[RegisterFile.scala 21:22]
    reg registers_12 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_12) @[RegisterFile.scala 21:22]
    reg registers_13 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_13) @[RegisterFile.scala 21:22]
    reg registers_14 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_14) @[RegisterFile.scala 21:22]
    reg registers_15 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_15) @[RegisterFile.scala 21:22]
    reg registers_16 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_16) @[RegisterFile.scala 21:22]
    reg registers_17 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_17) @[RegisterFile.scala 21:22]
    reg registers_18 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_18) @[RegisterFile.scala 21:22]
    reg registers_19 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_19) @[RegisterFile.scala 21:22]
    reg registers_20 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_20) @[RegisterFile.scala 21:22]
    reg registers_21 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_21) @[RegisterFile.scala 21:22]
    reg registers_22 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_22) @[RegisterFile.scala 21:22]
    reg registers_23 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_23) @[RegisterFile.scala 21:22]
    reg registers_24 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_24) @[RegisterFile.scala 21:22]
    reg registers_25 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_25) @[RegisterFile.scala 21:22]
    reg registers_26 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_26) @[RegisterFile.scala 21:22]
    reg registers_27 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_27) @[RegisterFile.scala 21:22]
    reg registers_28 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_28) @[RegisterFile.scala 21:22]
    reg registers_29 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_29) @[RegisterFile.scala 21:22]
    reg registers_30 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_30) @[RegisterFile.scala 21:22]
    reg registers_31 : UInt<32>, clock with :
      reset => (UInt<1>("h0"), registers_31) @[RegisterFile.scala 21:22]
    node _T = eq(io_readAddr1, UInt<1>("h0")) @[RegisterFile.scala 23:22]
    node _GEN_0 = validif(eq(UInt<1>("h0"), io_readAddr1), registers_0) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_1 = mux(eq(UInt<1>("h1"), io_readAddr1), registers_1, _GEN_0) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_2 = mux(eq(UInt<2>("h2"), io_readAddr1), registers_2, _GEN_1) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_3 = mux(eq(UInt<2>("h3"), io_readAddr1), registers_3, _GEN_2) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_4 = mux(eq(UInt<3>("h4"), io_readAddr1), registers_4, _GEN_3) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_5 = mux(eq(UInt<3>("h5"), io_readAddr1), registers_5, _GEN_4) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_6 = mux(eq(UInt<3>("h6"), io_readAddr1), registers_6, _GEN_5) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_7 = mux(eq(UInt<3>("h7"), io_readAddr1), registers_7, _GEN_6) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_8 = mux(eq(UInt<4>("h8"), io_readAddr1), registers_8, _GEN_7) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_9 = mux(eq(UInt<4>("h9"), io_readAddr1), registers_9, _GEN_8) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_10 = mux(eq(UInt<4>("ha"), io_readAddr1), registers_10, _GEN_9) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_11 = mux(eq(UInt<4>("hb"), io_readAddr1), registers_11, _GEN_10) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_12 = mux(eq(UInt<4>("hc"), io_readAddr1), registers_12, _GEN_11) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_13 = mux(eq(UInt<4>("hd"), io_readAddr1), registers_13, _GEN_12) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_14 = mux(eq(UInt<4>("he"), io_readAddr1), registers_14, _GEN_13) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_15 = mux(eq(UInt<4>("hf"), io_readAddr1), registers_15, _GEN_14) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_16 = mux(eq(UInt<5>("h10"), io_readAddr1), registers_16, _GEN_15) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_17 = mux(eq(UInt<5>("h11"), io_readAddr1), registers_17, _GEN_16) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_18 = mux(eq(UInt<5>("h12"), io_readAddr1), registers_18, _GEN_17) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_19 = mux(eq(UInt<5>("h13"), io_readAddr1), registers_19, _GEN_18) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_20 = mux(eq(UInt<5>("h14"), io_readAddr1), registers_20, _GEN_19) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_21 = mux(eq(UInt<5>("h15"), io_readAddr1), registers_21, _GEN_20) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_22 = mux(eq(UInt<5>("h16"), io_readAddr1), registers_22, _GEN_21) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_23 = mux(eq(UInt<5>("h17"), io_readAddr1), registers_23, _GEN_22) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_24 = mux(eq(UInt<5>("h18"), io_readAddr1), registers_24, _GEN_23) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_25 = mux(eq(UInt<5>("h19"), io_readAddr1), registers_25, _GEN_24) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_26 = mux(eq(UInt<5>("h1a"), io_readAddr1), registers_26, _GEN_25) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_27 = mux(eq(UInt<5>("h1b"), io_readAddr1), registers_27, _GEN_26) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_28 = mux(eq(UInt<5>("h1c"), io_readAddr1), registers_28, _GEN_27) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_29 = mux(eq(UInt<5>("h1d"), io_readAddr1), registers_29, _GEN_28) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_30 = mux(eq(UInt<5>("h1e"), io_readAddr1), registers_30, _GEN_29) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _GEN_31 = mux(eq(UInt<5>("h1f"), io_readAddr1), registers_31, _GEN_30) @[RegisterFile.scala 26:18 RegisterFile.scala 26:18]
    node _registers_io_readAddr1 = _GEN_31 @[RegisterFile.scala 26:18]
    node _GEN_32 = mux(_T, UInt<1>("h0"), _registers_io_readAddr1) @[RegisterFile.scala 23:31 RegisterFile.scala 24:18 RegisterFile.scala 26:18]
    node _T_1 = eq(io_readAddr2, UInt<1>("h0")) @[RegisterFile.scala 29:22]
    node _GEN_33 = validif(eq(UInt<1>("h0"), io_readAddr2), registers_0) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_34 = mux(eq(UInt<1>("h1"), io_readAddr2), registers_1, _GEN_33) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_35 = mux(eq(UInt<2>("h2"), io_readAddr2), registers_2, _GEN_34) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_36 = mux(eq(UInt<2>("h3"), io_readAddr2), registers_3, _GEN_35) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_37 = mux(eq(UInt<3>("h4"), io_readAddr2), registers_4, _GEN_36) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_38 = mux(eq(UInt<3>("h5"), io_readAddr2), registers_5, _GEN_37) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_39 = mux(eq(UInt<3>("h6"), io_readAddr2), registers_6, _GEN_38) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_40 = mux(eq(UInt<3>("h7"), io_readAddr2), registers_7, _GEN_39) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_41 = mux(eq(UInt<4>("h8"), io_readAddr2), registers_8, _GEN_40) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_42 = mux(eq(UInt<4>("h9"), io_readAddr2), registers_9, _GEN_41) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_43 = mux(eq(UInt<4>("ha"), io_readAddr2), registers_10, _GEN_42) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_44 = mux(eq(UInt<4>("hb"), io_readAddr2), registers_11, _GEN_43) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_45 = mux(eq(UInt<4>("hc"), io_readAddr2), registers_12, _GEN_44) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_46 = mux(eq(UInt<4>("hd"), io_readAddr2), registers_13, _GEN_45) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_47 = mux(eq(UInt<4>("he"), io_readAddr2), registers_14, _GEN_46) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_48 = mux(eq(UInt<4>("hf"), io_readAddr2), registers_15, _GEN_47) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_49 = mux(eq(UInt<5>("h10"), io_readAddr2), registers_16, _GEN_48) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_50 = mux(eq(UInt<5>("h11"), io_readAddr2), registers_17, _GEN_49) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_51 = mux(eq(UInt<5>("h12"), io_readAddr2), registers_18, _GEN_50) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_52 = mux(eq(UInt<5>("h13"), io_readAddr2), registers_19, _GEN_51) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_53 = mux(eq(UInt<5>("h14"), io_readAddr2), registers_20, _GEN_52) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_54 = mux(eq(UInt<5>("h15"), io_readAddr2), registers_21, _GEN_53) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_55 = mux(eq(UInt<5>("h16"), io_readAddr2), registers_22, _GEN_54) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_56 = mux(eq(UInt<5>("h17"), io_readAddr2), registers_23, _GEN_55) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_57 = mux(eq(UInt<5>("h18"), io_readAddr2), registers_24, _GEN_56) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_58 = mux(eq(UInt<5>("h19"), io_readAddr2), registers_25, _GEN_57) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_59 = mux(eq(UInt<5>("h1a"), io_readAddr2), registers_26, _GEN_58) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_60 = mux(eq(UInt<5>("h1b"), io_readAddr2), registers_27, _GEN_59) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_61 = mux(eq(UInt<5>("h1c"), io_readAddr2), registers_28, _GEN_60) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_62 = mux(eq(UInt<5>("h1d"), io_readAddr2), registers_29, _GEN_61) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_63 = mux(eq(UInt<5>("h1e"), io_readAddr2), registers_30, _GEN_62) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _GEN_64 = mux(eq(UInt<5>("h1f"), io_readAddr2), registers_31, _GEN_63) @[RegisterFile.scala 32:18 RegisterFile.scala 32:18]
    node _registers_io_readAddr2 = _GEN_64 @[RegisterFile.scala 32:18]
    node _GEN_65 = mux(_T_1, UInt<1>("h0"), _registers_io_readAddr2) @[RegisterFile.scala 29:31 RegisterFile.scala 30:18 RegisterFile.scala 32:18]
    node _T_2 = neq(io_writeAddr, UInt<1>("h0")) @[RegisterFile.scala 36:24]
    node _registers_io_writeAddr = io_writeData @[RegisterFile.scala 37:31 RegisterFile.scala 37:31]
    node _GEN_66 = mux(eq(UInt<1>("h0"), io_writeAddr), _registers_io_writeAddr, registers_0) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_67 = mux(eq(UInt<1>("h1"), io_writeAddr), _registers_io_writeAddr, registers_1) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_68 = mux(eq(UInt<2>("h2"), io_writeAddr), _registers_io_writeAddr, registers_2) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_69 = mux(eq(UInt<2>("h3"), io_writeAddr), _registers_io_writeAddr, registers_3) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_70 = mux(eq(UInt<3>("h4"), io_writeAddr), _registers_io_writeAddr, registers_4) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_71 = mux(eq(UInt<3>("h5"), io_writeAddr), _registers_io_writeAddr, registers_5) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_72 = mux(eq(UInt<3>("h6"), io_writeAddr), _registers_io_writeAddr, registers_6) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_73 = mux(eq(UInt<3>("h7"), io_writeAddr), _registers_io_writeAddr, registers_7) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_74 = mux(eq(UInt<4>("h8"), io_writeAddr), _registers_io_writeAddr, registers_8) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_75 = mux(eq(UInt<4>("h9"), io_writeAddr), _registers_io_writeAddr, registers_9) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_76 = mux(eq(UInt<4>("ha"), io_writeAddr), _registers_io_writeAddr, registers_10) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_77 = mux(eq(UInt<4>("hb"), io_writeAddr), _registers_io_writeAddr, registers_11) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_78 = mux(eq(UInt<4>("hc"), io_writeAddr), _registers_io_writeAddr, registers_12) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_79 = mux(eq(UInt<4>("hd"), io_writeAddr), _registers_io_writeAddr, registers_13) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_80 = mux(eq(UInt<4>("he"), io_writeAddr), _registers_io_writeAddr, registers_14) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_81 = mux(eq(UInt<4>("hf"), io_writeAddr), _registers_io_writeAddr, registers_15) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_82 = mux(eq(UInt<5>("h10"), io_writeAddr), _registers_io_writeAddr, registers_16) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_83 = mux(eq(UInt<5>("h11"), io_writeAddr), _registers_io_writeAddr, registers_17) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_84 = mux(eq(UInt<5>("h12"), io_writeAddr), _registers_io_writeAddr, registers_18) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_85 = mux(eq(UInt<5>("h13"), io_writeAddr), _registers_io_writeAddr, registers_19) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_86 = mux(eq(UInt<5>("h14"), io_writeAddr), _registers_io_writeAddr, registers_20) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_87 = mux(eq(UInt<5>("h15"), io_writeAddr), _registers_io_writeAddr, registers_21) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_88 = mux(eq(UInt<5>("h16"), io_writeAddr), _registers_io_writeAddr, registers_22) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_89 = mux(eq(UInt<5>("h17"), io_writeAddr), _registers_io_writeAddr, registers_23) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_90 = mux(eq(UInt<5>("h18"), io_writeAddr), _registers_io_writeAddr, registers_24) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_91 = mux(eq(UInt<5>("h19"), io_writeAddr), _registers_io_writeAddr, registers_25) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_92 = mux(eq(UInt<5>("h1a"), io_writeAddr), _registers_io_writeAddr, registers_26) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_93 = mux(eq(UInt<5>("h1b"), io_writeAddr), _registers_io_writeAddr, registers_27) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_94 = mux(eq(UInt<5>("h1c"), io_writeAddr), _registers_io_writeAddr, registers_28) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_95 = mux(eq(UInt<5>("h1d"), io_writeAddr), _registers_io_writeAddr, registers_29) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_96 = mux(eq(UInt<5>("h1e"), io_writeAddr), _registers_io_writeAddr, registers_30) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_97 = mux(eq(UInt<5>("h1f"), io_writeAddr), _registers_io_writeAddr, registers_31) @[RegisterFile.scala 37:31 RegisterFile.scala 37:31 RegisterFile.scala 21:22]
    node _GEN_98 = mux(_T_2, _GEN_66, registers_0) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_99 = mux(_T_2, _GEN_67, registers_1) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_100 = mux(_T_2, _GEN_68, registers_2) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_101 = mux(_T_2, _GEN_69, registers_3) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_102 = mux(_T_2, _GEN_70, registers_4) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_103 = mux(_T_2, _GEN_71, registers_5) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_104 = mux(_T_2, _GEN_72, registers_6) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_105 = mux(_T_2, _GEN_73, registers_7) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_106 = mux(_T_2, _GEN_74, registers_8) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_107 = mux(_T_2, _GEN_75, registers_9) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_108 = mux(_T_2, _GEN_76, registers_10) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_109 = mux(_T_2, _GEN_77, registers_11) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_110 = mux(_T_2, _GEN_78, registers_12) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_111 = mux(_T_2, _GEN_79, registers_13) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_112 = mux(_T_2, _GEN_80, registers_14) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_113 = mux(_T_2, _GEN_81, registers_15) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_114 = mux(_T_2, _GEN_82, registers_16) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_115 = mux(_T_2, _GEN_83, registers_17) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_116 = mux(_T_2, _GEN_84, registers_18) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_117 = mux(_T_2, _GEN_85, registers_19) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_118 = mux(_T_2, _GEN_86, registers_20) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_119 = mux(_T_2, _GEN_87, registers_21) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_120 = mux(_T_2, _GEN_88, registers_22) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_121 = mux(_T_2, _GEN_89, registers_23) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_122 = mux(_T_2, _GEN_90, registers_24) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_123 = mux(_T_2, _GEN_91, registers_25) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_124 = mux(_T_2, _GEN_92, registers_26) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_125 = mux(_T_2, _GEN_93, registers_27) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_126 = mux(_T_2, _GEN_94, registers_28) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_127 = mux(_T_2, _GEN_95, registers_29) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_128 = mux(_T_2, _GEN_96, registers_30) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_129 = mux(_T_2, _GEN_97, registers_31) @[RegisterFile.scala 36:33 RegisterFile.scala 21:22]
    node _GEN_130 = mux(io_writeEnable, _GEN_98, registers_0) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_131 = mux(io_writeEnable, _GEN_99, registers_1) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_132 = mux(io_writeEnable, _GEN_100, registers_2) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_133 = mux(io_writeEnable, _GEN_101, registers_3) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_134 = mux(io_writeEnable, _GEN_102, registers_4) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_135 = mux(io_writeEnable, _GEN_103, registers_5) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_136 = mux(io_writeEnable, _GEN_104, registers_6) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_137 = mux(io_writeEnable, _GEN_105, registers_7) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_138 = mux(io_writeEnable, _GEN_106, registers_8) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_139 = mux(io_writeEnable, _GEN_107, registers_9) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_140 = mux(io_writeEnable, _GEN_108, registers_10) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_141 = mux(io_writeEnable, _GEN_109, registers_11) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_142 = mux(io_writeEnable, _GEN_110, registers_12) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_143 = mux(io_writeEnable, _GEN_111, registers_13) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_144 = mux(io_writeEnable, _GEN_112, registers_14) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_145 = mux(io_writeEnable, _GEN_113, registers_15) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_146 = mux(io_writeEnable, _GEN_114, registers_16) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_147 = mux(io_writeEnable, _GEN_115, registers_17) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_148 = mux(io_writeEnable, _GEN_116, registers_18) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_149 = mux(io_writeEnable, _GEN_117, registers_19) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_150 = mux(io_writeEnable, _GEN_118, registers_20) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_151 = mux(io_writeEnable, _GEN_119, registers_21) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_152 = mux(io_writeEnable, _GEN_120, registers_22) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_153 = mux(io_writeEnable, _GEN_121, registers_23) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_154 = mux(io_writeEnable, _GEN_122, registers_24) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_155 = mux(io_writeEnable, _GEN_123, registers_25) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_156 = mux(io_writeEnable, _GEN_124, registers_26) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_157 = mux(io_writeEnable, _GEN_125, registers_27) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_158 = mux(io_writeEnable, _GEN_126, registers_28) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_159 = mux(io_writeEnable, _GEN_127, registers_29) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_160 = mux(io_writeEnable, _GEN_128, registers_30) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    node _GEN_161 = mux(io_writeEnable, _GEN_129, registers_31) @[RegisterFile.scala 35:25 RegisterFile.scala 21:22]
    io_readData1 <= _GEN_32
    io_readData2 <= _GEN_65
    registers_0 <= _GEN_130
    registers_1 <= _GEN_131
    registers_2 <= _GEN_132
    registers_3 <= _GEN_133
    registers_4 <= _GEN_134
    registers_5 <= _GEN_135
    registers_6 <= _GEN_136
    registers_7 <= _GEN_137
    registers_8 <= _GEN_138
    registers_9 <= _GEN_139
    registers_10 <= _GEN_140
    registers_11 <= _GEN_141
    registers_12 <= _GEN_142
    registers_13 <= _GEN_143
    registers_14 <= _GEN_144
    registers_15 <= _GEN_145
    registers_16 <= _GEN_146
    registers_17 <= _GEN_147
    registers_18 <= _GEN_148
    registers_19 <= _GEN_149
    registers_20 <= _GEN_150
    registers_21 <= _GEN_151
    registers_22 <= _GEN_152
    registers_23 <= _GEN_153
    registers_24 <= _GEN_154
    registers_25 <= _GEN_155
    registers_26 <= _GEN_156
    registers_27 <= _GEN_157
    registers_28 <= _GEN_158
    registers_29 <= _GEN_159
    registers_30 <= _GEN_160
    registers_31 <= _GEN_161

  module ImmediateGen :
    input clock : Clock
    input reset : UInt<1>
    input io_instr : UInt<32>
    output io_immd_se : UInt<32>

    node opcode = bits(io_instr, 6, 0) @[ImmediateGen.scala 14:24]
    node _T = eq(UInt<5>("h13"), opcode) @[Conditional.scala 37:30]
    node _T_1 = eq(UInt<2>("h3"), opcode) @[Conditional.scala 37:30]
    node _T_2 = eq(UInt<7>("h67"), opcode) @[Conditional.scala 37:30]
    node _T_3 = or(_T, _T_1) @[Conditional.scala 37:55]
    node _T_4 = or(_T_3, _T_2) @[Conditional.scala 37:55]
    node _io_immd_se_T = bits(io_instr, 31, 31) @[ImmediateGen.scala 23:26]
    node _io_immd_se_T_1 = bits(_io_immd_se_T, 0, 0) @[Bitwise.scala 72:15]
    node io_immd_se_hi = mux(_io_immd_se_T_1, UInt<20>("hfffff"), UInt<20>("h0")) @[Bitwise.scala 72:12]
    node io_immd_se_lo = bits(io_instr, 31, 20) @[ImmediateGen.scala 24:17]
    node _io_immd_se_T_2 = cat(io_immd_se_hi, io_immd_se_lo) @[Cat.scala 30:58]
    node _T_5 = eq(UInt<6>("h23"), opcode) @[Conditional.scala 37:30]
    node _io_immd_se_T_3 = bits(io_instr, 31, 31) @[ImmediateGen.scala 31:26]
    node _io_immd_se_T_4 = bits(_io_immd_se_T_3, 0, 0) @[Bitwise.scala 72:15]
    node io_immd_se_hi_hi = mux(_io_immd_se_T_4, UInt<20>("hfffff"), UInt<20>("h0")) @[Bitwise.scala 72:12]
    node io_immd_se_hi_lo = bits(io_instr, 31, 25) @[ImmediateGen.scala 32:17]
    node io_immd_se_lo_1 = bits(io_instr, 11, 7) @[ImmediateGen.scala 33:17]
    node io_immd_se_hi_1 = cat(io_immd_se_hi_hi, io_immd_se_hi_lo) @[Cat.scala 30:58]
    node _io_immd_se_T_5 = cat(io_immd_se_hi_1, io_immd_se_lo_1) @[Cat.scala 30:58]
    node _T_6 = eq(UInt<7>("h63"), opcode) @[Conditional.scala 37:30]
    node _io_immd_se_T_6 = bits(io_instr, 31, 31) @[ImmediateGen.scala 40:26]
    node _io_immd_se_T_7 = bits(_io_immd_se_T_6, 0, 0) @[Bitwise.scala 72:15]
    node io_immd_se_hi_hi_hi = mux(_io_immd_se_T_7, UInt<19>("h7ffff"), UInt<19>("h0")) @[Bitwise.scala 72:12]
    node io_immd_se_hi_hi_lo = bits(io_instr, 31, 31) @[ImmediateGen.scala 41:17]
    node io_immd_se_hi_lo_1 = bits(io_instr, 7, 7) @[ImmediateGen.scala 42:17]
    node io_immd_se_lo_hi_hi = bits(io_instr, 30, 25) @[ImmediateGen.scala 43:17]
    node io_immd_se_lo_hi_lo = bits(io_instr, 11, 8) @[ImmediateGen.scala 44:17]
    node io_immd_se_lo_hi = cat(io_immd_se_lo_hi_hi, io_immd_se_lo_hi_lo) @[Cat.scala 30:58]
    node io_immd_se_lo_2 = cat(io_immd_se_lo_hi, UInt<1>("h0")) @[Cat.scala 30:58]
    node io_immd_se_hi_hi_1 = cat(io_immd_se_hi_hi_hi, io_immd_se_hi_hi_lo) @[Cat.scala 30:58]
    node io_immd_se_hi_2 = cat(io_immd_se_hi_hi_1, io_immd_se_hi_lo_1) @[Cat.scala 30:58]
    node _io_immd_se_T_8 = cat(io_immd_se_hi_2, io_immd_se_lo_2) @[Cat.scala 30:58]
    node _T_7 = eq(UInt<6>("h37"), opcode) @[Conditional.scala 37:30]
    node _T_8 = eq(UInt<5>("h17"), opcode) @[Conditional.scala 37:30]
    node _T_9 = or(_T_7, _T_8) @[Conditional.scala 37:55]
    node io_immd_se_hi_3 = bits(io_instr, 31, 12) @[ImmediateGen.scala 52:17]
    node _io_immd_se_T_9 = cat(io_immd_se_hi_3, UInt<12>("h0")) @[Cat.scala 30:58]
    node _T_10 = eq(UInt<7>("h6f"), opcode) @[Conditional.scala 37:30]
    node _io_immd_se_T_10 = bits(io_instr, 31, 31) @[ImmediateGen.scala 59:26]
    node _io_immd_se_T_11 = bits(_io_immd_se_T_10, 0, 0) @[Bitwise.scala 72:15]
    node io_immd_se_hi_hi_hi_1 = mux(_io_immd_se_T_11, UInt<12>("hfff"), UInt<12>("h0")) @[Bitwise.scala 72:12]
    node io_immd_se_hi_hi_lo_1 = bits(io_instr, 19, 12) @[ImmediateGen.scala 60:17]
    node io_immd_se_hi_lo_2 = bits(io_instr, 20, 20) @[ImmediateGen.scala 61:17]
    node io_immd_se_lo_hi_1 = bits(io_instr, 30, 21) @[ImmediateGen.scala 62:17]
    node io_immd_se_lo_3 = cat(io_immd_se_lo_hi_1, UInt<1>("h0")) @[Cat.scala 30:58]
    node io_immd_se_hi_hi_2 = cat(io_immd_se_hi_hi_hi_1, io_immd_se_hi_hi_lo_1) @[Cat.scala 30:58]
    node io_immd_se_hi_4 = cat(io_immd_se_hi_hi_2, io_immd_se_hi_lo_2) @[Cat.scala 30:58]
    node _io_immd_se_T_12 = cat(io_immd_se_hi_4, io_immd_se_lo_3) @[Cat.scala 30:58]
    node _GEN_0 = mux(_T_10, _io_immd_se_T_12, UInt<1>("h0")) @[Conditional.scala 39:67 ImmediateGen.scala 58:18 ImmediateGen.scala 16:14]
    node _GEN_1 = mux(_T_9, _io_immd_se_T_9, _GEN_0) @[Conditional.scala 39:67 ImmediateGen.scala 51:18]
    node _GEN_2 = mux(_T_6, _io_immd_se_T_8, _GEN_1) @[Conditional.scala 39:67 ImmediateGen.scala 39:18]
    node _GEN_3 = mux(_T_5, _io_immd_se_T_5, _GEN_2) @[Conditional.scala 39:67 ImmediateGen.scala 30:18]
    node _GEN_4 = mux(_T_4, _io_immd_se_T_2, _GEN_3) @[Conditional.scala 40:58 ImmediateGen.scala 22:18]
    io_immd_se <= _GEN_4

  module OperandA :
    input clock : Clock
    input reset : UInt<1>
    input io_rs1 : UInt<32>
    input io_pc : UInt<32>
    input io_j : UInt<1>
    input io_jr : UInt<1>
    input io_lui : UInt<1>
    input io_auipc : UInt<1>
    output io_sel : UInt<2>
    output io_y : UInt<32>

    node _T = or(io_j, io_auipc) @[OperandA.scala 27:13]
    node _GEN_0 = mux(_T, UInt<1>("h1"), UInt<1>("h0")) @[OperandA.scala 27:26 OperandA.scala 28:12 OperandA.scala 24:10]
    node _GEN_1 = mux(_T, io_pc, io_rs1) @[OperandA.scala 27:26 OperandA.scala 29:10 OperandA.scala 25:8]
    node _GEN_2 = mux(io_lui, UInt<2>("h2"), _GEN_0) @[OperandA.scala 32:16 OperandA.scala 33:12]
    node _GEN_3 = mux(io_lui, UInt<1>("h0"), _GEN_1) @[OperandA.scala 32:16 OperandA.scala 34:10]
    node _GEN_4 = mux(io_jr, UInt<1>("h0"), _GEN_2) @[OperandA.scala 37:15 OperandA.scala 38:12]
    node _GEN_5 = mux(io_jr, io_rs1, _GEN_3) @[OperandA.scala 37:15 OperandA.scala 39:10]
    io_sel <= _GEN_4
    io_y <= _GEN_5

  module OperandB :
    input clock : Clock
    input reset : UInt<1>
    input io_rs2 : UInt<32>
    input io_imm : UInt<32>
    input io_sel : UInt<1>
    output io_y : UInt<32>

    node _io_y_T = mux(io_sel, io_imm, io_rs2) @[OperandB.scala 18:14]
    io_y <= _io_y_T @[OperandB.scala 18:8]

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

  module ALU :
    input clock : Clock
    input reset : UInt<1>
    input io_in_A : SInt<32>
    input io_in_B : SInt<32>
    input io_alu_Op : UInt<4>
    output io_out : SInt<32>

    node _T = eq(UInt<4>("h0"), io_alu_Op) @[Conditional.scala 37:30]
    node _io_out_T = add(io_in_A, io_in_B) @[ALU.scala 22:25]
    node _io_out_T_1 = tail(_io_out_T, 1) @[ALU.scala 22:25]
    node _io_out_T_2 = asSInt(_io_out_T_1) @[ALU.scala 22:25]
    node _T_1 = eq(UInt<4>("h1"), io_alu_Op) @[Conditional.scala 37:30]
    node _io_out_T_3 = sub(io_in_A, io_in_B) @[ALU.scala 26:25]
    node _io_out_T_4 = tail(_io_out_T_3, 1) @[ALU.scala 26:25]
    node _io_out_T_5 = asSInt(_io_out_T_4) @[ALU.scala 26:25]
    node _T_2 = eq(UInt<4>("h2"), io_alu_Op) @[Conditional.scala 37:30]
    node _io_out_T_6 = and(io_in_A, io_in_B) @[ALU.scala 30:25]
    node _io_out_T_7 = asSInt(_io_out_T_6) @[ALU.scala 30:25]
    node _T_3 = eq(UInt<4>("h3"), io_alu_Op) @[Conditional.scala 37:30]
    node _io_out_T_8 = or(io_in_A, io_in_B) @[ALU.scala 34:25]
    node _io_out_T_9 = asSInt(_io_out_T_8) @[ALU.scala 34:25]
    node _T_4 = eq(UInt<4>("h4"), io_alu_Op) @[Conditional.scala 37:30]
    node _io_out_T_10 = xor(io_in_A, io_in_B) @[ALU.scala 38:25]
    node _io_out_T_11 = asSInt(_io_out_T_10) @[ALU.scala 38:25]
    node _T_5 = eq(UInt<4>("h5"), io_alu_Op) @[Conditional.scala 37:30]
    node _T_6 = lt(io_in_A, io_in_B) @[ALU.scala 42:20]
    node _GEN_0 = mux(_T_6, asSInt(UInt<2>("h1")), asSInt(UInt<1>("h0"))) @[ALU.scala 42:31 ALU.scala 43:16 ALU.scala 45:16]
    node _T_7 = eq(UInt<4>("h6"), io_alu_Op) @[Conditional.scala 37:30]
    node _io_out_T_12 = asUInt(io_in_A) @[ALU.scala 50:26]
    node _io_out_T_13 = bits(io_in_B, 4, 0) @[ALU.scala 50:43]
    node _io_out_T_14 = dshl(_io_out_T_12, _io_out_T_13) @[ALU.scala 50:33]
    node _io_out_T_15 = asSInt(_io_out_T_14) @[ALU.scala 50:51]
    node _T_8 = eq(UInt<4>("h7"), io_alu_Op) @[Conditional.scala 37:30]
    node _T_9 = asUInt(io_in_A) @[ALU.scala 54:20]
    node _T_10 = asUInt(io_in_B) @[ALU.scala 54:37]
    node _T_11 = lt(_T_9, _T_10) @[ALU.scala 54:27]
    node _GEN_1 = mux(_T_11, asSInt(UInt<2>("h1")), asSInt(UInt<1>("h0"))) @[ALU.scala 54:45 ALU.scala 55:16 ALU.scala 57:16]
    node _T_12 = eq(UInt<4>("h8"), io_alu_Op) @[Conditional.scala 37:30]
    node _io_out_T_16 = asUInt(io_in_A) @[ALU.scala 62:26]
    node _io_out_T_17 = bits(io_in_B, 4, 0) @[ALU.scala 62:43]
    node _io_out_T_18 = dshr(_io_out_T_16, _io_out_T_17) @[ALU.scala 62:33]
    node _io_out_T_19 = asSInt(_io_out_T_18) @[ALU.scala 62:51]
    node _T_13 = eq(UInt<4>("h9"), io_alu_Op) @[Conditional.scala 37:30]
    node _io_out_T_20 = bits(io_in_B, 4, 0) @[ALU.scala 66:35]
    node _io_out_T_21 = dshr(io_in_A, _io_out_T_20) @[ALU.scala 66:25]
    node _GEN_2 = mux(_T_13, _io_out_T_21, asSInt(UInt<1>("h0"))) @[Conditional.scala 39:67 ALU.scala 66:14 ALU.scala 17:10]
    node _GEN_3 = mux(_T_12, _io_out_T_19, _GEN_2) @[Conditional.scala 39:67 ALU.scala 62:14]
    node _GEN_4 = mux(_T_8, _GEN_1, _GEN_3) @[Conditional.scala 39:67]
    node _GEN_5 = mux(_T_7, _io_out_T_15, _GEN_4) @[Conditional.scala 39:67 ALU.scala 50:14]
    node _GEN_6 = mux(_T_5, _GEN_0, _GEN_5) @[Conditional.scala 39:67]
    node _GEN_7 = mux(_T_4, _io_out_T_11, _GEN_6) @[Conditional.scala 39:67 ALU.scala 38:14]
    node _GEN_8 = mux(_T_3, _io_out_T_9, _GEN_7) @[Conditional.scala 39:67 ALU.scala 34:14]
    node _GEN_9 = mux(_T_2, _io_out_T_7, _GEN_8) @[Conditional.scala 39:67 ALU.scala 30:14]
    node _GEN_10 = mux(_T_1, _io_out_T_5, _GEN_9) @[Conditional.scala 39:67 ALU.scala 26:14]
    node _GEN_11 = mux(_T, _io_out_T_2, _GEN_10) @[Conditional.scala 40:58 ALU.scala 22:14]
    io_out <= asSInt(bits(_GEN_11, 31, 0))

  module BranchControl :
    input clock : Clock
    input reset : UInt<1>
    input io_a : UInt<32>
    input io_b : UInt<32>
    input io_f3 : UInt<3>
    input io_enable : UInt<1>
    output io_taken : UInt<1>

    node _T = eq(UInt<1>("h0"), io_f3) @[Conditional.scala 37:30]
    node _io_taken_T = eq(io_a, io_b) @[BranchControl.scala 22:26]
    node _T_1 = eq(UInt<1>("h1"), io_f3) @[Conditional.scala 37:30]
    node _io_taken_T_1 = neq(io_a, io_b) @[BranchControl.scala 25:26]
    node _T_2 = eq(UInt<3>("h4"), io_f3) @[Conditional.scala 37:30]
    node _io_taken_T_2 = asSInt(io_a) @[BranchControl.scala 28:26]
    node _io_taken_T_3 = asSInt(io_b) @[BranchControl.scala 28:40]
    node _io_taken_T_4 = lt(_io_taken_T_2, _io_taken_T_3) @[BranchControl.scala 28:33]
    node _T_3 = eq(UInt<3>("h5"), io_f3) @[Conditional.scala 37:30]
    node _io_taken_T_5 = asSInt(io_a) @[BranchControl.scala 31:26]
    node _io_taken_T_6 = asSInt(io_b) @[BranchControl.scala 31:41]
    node _io_taken_T_7 = geq(_io_taken_T_5, _io_taken_T_6) @[BranchControl.scala 31:33]
    node _T_4 = eq(UInt<3>("h6"), io_f3) @[Conditional.scala 37:30]
    node _io_taken_T_8 = lt(io_a, io_b) @[BranchControl.scala 34:26]
    node _T_5 = eq(UInt<3>("h7"), io_f3) @[Conditional.scala 37:30]
    node _io_taken_T_9 = geq(io_a, io_b) @[BranchControl.scala 37:26]
    node _GEN_0 = mux(_T_5, _io_taken_T_9, UInt<1>("h0")) @[Conditional.scala 39:67 BranchControl.scala 37:18 BranchControl.scala 16:12]
    node _GEN_1 = mux(_T_4, _io_taken_T_8, _GEN_0) @[Conditional.scala 39:67 BranchControl.scala 34:18]
    node _GEN_2 = mux(_T_3, _io_taken_T_7, _GEN_1) @[Conditional.scala 39:67 BranchControl.scala 31:18]
    node _GEN_3 = mux(_T_2, _io_taken_T_4, _GEN_2) @[Conditional.scala 39:67 BranchControl.scala 28:18]
    node _GEN_4 = mux(_T_1, _io_taken_T_1, _GEN_3) @[Conditional.scala 39:67 BranchControl.scala 25:18]
    node _GEN_5 = mux(_T, _io_taken_T, _GEN_4) @[Conditional.scala 40:58 BranchControl.scala 22:18]
    node _GEN_6 = mux(io_enable, _GEN_5, UInt<1>("h0")) @[BranchControl.scala 18:19 BranchControl.scala 16:12]
    io_taken <= _GEN_6

  module NextPcSelect :
    input clock : Clock
    input reset : UInt<1>
    input io_taken : UInt<1>
    input io_j : UInt<1>
    input io_jr : UInt<1>
    output io_sel : UInt<2>

    node _T = or(io_taken, io_j) @[NextPcSelect.scala 21:17]
    node _GEN_0 = mux(_T, UInt<2>("h1"), UInt<2>("h0")) @[NextPcSelect.scala 21:26 NextPcSelect.scala 22:12 NextPcSelect.scala 19:10]
    node _GEN_1 = mux(io_jr, UInt<2>("h2"), _GEN_0) @[NextPcSelect.scala 25:15 NextPcSelect.scala 26:12]
    io_sel <= _GEN_1

  module Top :
    input clock : Clock
    input reset : UInt<1>
    output io_pc : UInt<32>
    output io_instr : UInt<32>
    output io_alu : UInt<32>
    output io_wb : UInt<32>

    inst pc of Programcounter @[Top.scala 16:18]
    inst imem of InstructionMem @[Top.scala 17:20]
    inst cu of ControlUnit @[Top.scala 19:18]
    inst cd of ControlDecode @[Top.scala 20:18]
    inst rf of RegisterFile @[Top.scala 22:18]
    inst ig of ImmediateGen @[Top.scala 23:18]
    inst a of OperandA @[Top.scala 25:17]
    inst b of OperandB @[Top.scala 26:17]
    inst ac of AluControl @[Top.scala 28:18]
    inst alu of ALU @[Top.scala 29:19]
    inst bc of BranchControl @[Top.scala 31:18]
    inst ns of NextPcSelect @[Top.scala 32:18]
    mem dmem : @[Top.scala 121:17]
      data-type => UInt<32>
      depth => 4096
      read-latency => 0
      write-latency => 1
      reader => memData
      writer => MPORT
      read-under-write => undefined
    node op = bits(imem.io_inst, 6, 0) @[Top.scala 38:17]
    node rd = bits(imem.io_inst, 11, 7) @[Top.scala 39:17]
    node f3 = bits(imem.io_inst, 14, 12) @[Top.scala 40:17]
    node rs1 = bits(imem.io_inst, 19, 15) @[Top.scala 41:18]
    node rs2 = bits(imem.io_inst, 24, 20) @[Top.scala 42:18]
    node f7 = bits(imem.io_inst, 31, 25) @[Top.scala 43:17]
    node _T = or(cu.io_r, cu.io_i) @[Top.scala 82:16]
    node _GEN_0 = mux(cu.io_b, UInt<1>("h1"), UInt<1>("h0")) @[Top.scala 84:23 Top.scala 85:11 Top.scala 80:9]
    node _GEN_1 = mux(_T, UInt<2>("h2"), _GEN_0) @[Top.scala 82:28 Top.scala 83:11]
    node _alu_io_in_A_T = asSInt(a.io_y) @[Top.scala 92:25]
    node _alu_io_in_B_T = asSInt(b.io_y) @[Top.scala 93:25]
    node _io_alu_T = asUInt(alu.io_out) @[Top.scala 96:24]
    node _branchTarget_T = add(pc.io_pc, ig.io_immd_se) @[Top.scala 107:31]
    node branchTarget = tail(_branchTarget_T, 1) @[Top.scala 107:31]
    node _jalrTarget_T = add(rf.io_readData1, ig.io_immd_se) @[Top.scala 110:22]
    node _jalrTarget_T_1 = tail(_jalrTarget_T, 1) @[Top.scala 110:22]
    node jalrTarget = and(_jalrTarget_T_1, UInt<32>("hfffffffe")) @[Top.scala 110:39]
    node _target_T = eq(ns.io_sel, UInt<2>("h2")) @[Top.scala 113:15]
    node target = mux(_target_T, jalrTarget, branchTarget) @[Top.scala 112:19]
    node _pc_io_load_target_T = neq(ns.io_sel, UInt<2>("h0")) @[Top.scala 119:34]
    node _memAddr_T = asUInt(alu.io_out) @[Top.scala 123:34]
    node memAddr = bits(_memAddr_T, 11, 2) @[Top.scala 123:36]
    node _GEN_2 = validif(cd.io_memW, memAddr) @[Top.scala 125:20 Top.scala 126:9]
    node _GEN_3 = validif(cd.io_memW, clock) @[Top.scala 125:20 Top.scala 126:9]
    node _GEN_4 = mux(cd.io_memW, UInt<1>("h1"), UInt<1>("h0")) @[Top.scala 125:20 Top.scala 126:9 Top.scala 121:17]
    node _GEN_5 = validif(cd.io_memW, UInt<1>("h1")) @[Top.scala 125:20 Top.scala 126:19]
    node _GEN_6 = validif(cd.io_memW, rf.io_readData2) @[Top.scala 125:20 Top.scala 126:19]
    node _normalWb_T = asUInt(alu.io_out) @[Top.scala 134:16]
    node normalWb = mux(cd.io_memToReg, dmem.memData.data, _normalWb_T) @[Top.scala 131:21]
    node _wb_T = add(pc.io_pc, UInt<3>("h4")) @[Top.scala 139:14]
    node _wb_T_1 = tail(_wb_T, 1) @[Top.scala 139:14]
    node wb = mux(cd.io_link, _wb_T_1, normalWb) @[Top.scala 137:15]
    node aluOp = pad(_GEN_1, 3) @[Top.scala 78:19]
    io_pc <= pc.io_pc @[Top.scala 45:9]
    io_instr <= imem.io_inst @[Top.scala 46:12]
    io_alu <= _io_alu_T @[Top.scala 96:10]
    io_wb <= wb @[Top.scala 145:9]
    pc.clock <= clock
    pc.reset <= reset
    pc.io_target <= target @[Top.scala 118:16]
    pc.io_load_target <= _pc_io_load_target_T @[Top.scala 119:21]
    imem.clock <= clock
    imem.reset <= reset
    imem.io_addr <= pc.io_pc @[Top.scala 34:16]
    cu.clock <= clock
    cu.reset <= reset
    cu.io_op <= op @[Top.scala 48:12]
    cd.clock <= clock
    cd.reset <= reset
    cd.io_r <= cu.io_r @[Top.scala 50:11]
    cd.io_l <= cu.io_l @[Top.scala 51:11]
    cd.io_s <= cu.io_s @[Top.scala 52:11]
    cd.io_b <= cu.io_b @[Top.scala 53:11]
    cd.io_i <= cu.io_i @[Top.scala 54:11]
    cd.io_jr <= cu.io_jr @[Top.scala 55:12]
    cd.io_j <= cu.io_j @[Top.scala 56:11]
    cd.io_lui <= cu.io_lui @[Top.scala 57:13]
    cd.io_auipc <= cu.io_auipc @[Top.scala 58:15]
    rf.clock <= clock
    rf.reset <= reset
    rf.io_readAddr1 <= rs1 @[Top.scala 60:19]
    rf.io_readAddr2 <= rs2 @[Top.scala 61:19]
    rf.io_writeEnable <= cd.io_regW @[Top.scala 63:21]
    rf.io_writeAddr <= rd @[Top.scala 62:19]
    rf.io_writeData <= wb @[Top.scala 143:19]
    ig.clock <= clock
    ig.reset <= reset
    ig.io_instr <= imem.io_inst @[Top.scala 65:15]
    a.clock <= clock
    a.reset <= reset
    a.io_rs1 <= rf.io_readData1 @[Top.scala 67:12]
    a.io_pc <= pc.io_pc @[Top.scala 68:11]
    a.io_j <= cu.io_j @[Top.scala 69:10]
    a.io_jr <= cu.io_jr @[Top.scala 70:11]
    a.io_lui <= cu.io_lui @[Top.scala 71:12]
    a.io_auipc <= cu.io_auipc @[Top.scala 72:14]
    b.clock <= clock
    b.reset <= reset
    b.io_rs2 <= rf.io_readData2 @[Top.scala 74:12]
    b.io_imm <= ig.io_immd_se @[Top.scala 75:12]
    b.io_sel <= cd.io_bSel @[Top.scala 76:12]
    ac.clock <= clock
    ac.reset <= reset
    ac.io_aluOp <= aluOp @[Top.scala 88:15]
    ac.io_funct3 <= f3 @[Top.scala 89:16]
    ac.io_funct7 <= f7 @[Top.scala 90:16]
    alu.clock <= clock
    alu.reset <= reset
    alu.io_in_A <= _alu_io_in_A_T @[Top.scala 92:15]
    alu.io_in_B <= _alu_io_in_B_T @[Top.scala 93:15]
    alu.io_alu_Op <= ac.io_aluCtrl @[Top.scala 94:17]
    bc.clock <= clock
    bc.reset <= reset
    bc.io_a <= rf.io_readData1 @[Top.scala 98:11]
    bc.io_b <= rf.io_readData2 @[Top.scala 99:11]
    bc.io_f3 <= f3 @[Top.scala 100:12]
    bc.io_enable <= cd.io_branch @[Top.scala 101:16]
    ns.clock <= clock
    ns.reset <= reset
    ns.io_taken <= bc.io_taken @[Top.scala 103:15]
    ns.io_j <= cu.io_j @[Top.scala 104:11]
    ns.io_jr <= cu.io_jr @[Top.scala 105:12]
    dmem.memData.addr <= memAddr @[Top.scala 129:21]
    dmem.memData.en <= UInt<1>("h1") @[Top.scala 129:21]
    dmem.memData.clk <= clock @[Top.scala 129:21]
    dmem.MPORT.addr <= _GEN_2
    dmem.MPORT.en <= _GEN_4
    dmem.MPORT.clk <= _GEN_3
    dmem.MPORT.data <= _GEN_6
    dmem.MPORT.mask <= _GEN_5
