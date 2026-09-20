package Hawkeye
import chisel3._
import chisel3.util._

class Programcounter(n: Int) extends Module {
  val io = IO(new Bundle {
    val target   = Input(UInt(n.W))  
    val load_target = Input(Bool())      
    val pc          = Output(UInt(n.W))  
    val next_pc     = Output(UInt(n.W))  
  })

  val pc_reg = RegInit(0.U(n.W))

  when(io.load_target) {
    pc_reg := io.target    
  }.otherwise {
    pc_reg := pc_reg + 4.U    
  }

  io.pc := pc_reg              
  
  when(io.load_target) {
    io.next_pc := io.target
  }.otherwise {
    io.next_pc := pc_reg + 4.U
  }
}
