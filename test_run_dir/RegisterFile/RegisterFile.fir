;buildInfoPackage: chisel3, version: 3.4.3, scalaVersion: 2.12.12, sbtVersion: 1.3.10
circuit RegisterFile : 
  module RegisterFile : 
    input clock : Clock
    input reset : UInt<1>
    output io : {flip readAddr1 : UInt<5>, flip readAddr2 : UInt<5>, readData1 : UInt<32>, readData2 : UInt<32>, flip writeEnable : UInt<1>, flip writeAddr : UInt<5>, flip writeData : UInt<32>}
    
    reg registers : UInt<32>[32], clock @[RegisterFile.scala 21:22]
    node _T = eq(io.readAddr1, UInt<1>("h00")) @[RegisterFile.scala 23:22]
    when _T : @[RegisterFile.scala 23:31]
      io.readData1 <= UInt<1>("h00") @[RegisterFile.scala 24:18]
      skip @[RegisterFile.scala 23:31]
    else : @[RegisterFile.scala 25:16]
      io.readData1 <= registers[io.readAddr1] @[RegisterFile.scala 26:18]
      skip @[RegisterFile.scala 25:16]
    node _T_1 = eq(io.readAddr2, UInt<1>("h00")) @[RegisterFile.scala 29:22]
    when _T_1 : @[RegisterFile.scala 29:31]
      io.readData2 <= UInt<1>("h00") @[RegisterFile.scala 30:18]
      skip @[RegisterFile.scala 29:31]
    else : @[RegisterFile.scala 31:16]
      io.readData2 <= registers[io.readAddr2] @[RegisterFile.scala 32:18]
      skip @[RegisterFile.scala 31:16]
    when io.writeEnable : @[RegisterFile.scala 35:25]
      node _T_2 = neq(io.writeAddr, UInt<1>("h00")) @[RegisterFile.scala 36:24]
      when _T_2 : @[RegisterFile.scala 36:33]
        registers[io.writeAddr] <= io.writeData @[RegisterFile.scala 37:31]
        skip @[RegisterFile.scala 36:33]
      skip @[RegisterFile.scala 35:25]
    
