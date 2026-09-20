package Hawkeye
import chisel3 . _
import chisel3 . util
import org.scalatest.FreeSpec
import chiseltest . _
import chiseltest . experimental . TestOptionBuilder . _
import chiseltest . internal . VerilatorBackendAnnotation
import scala . util . Random
import AluOp . _

class ALUtest extends FreeSpec with ChiselScalatestTester {
  "ALU Test" in {
    test ( new ALU ) { c =>

      val array_op = Array ( ALU_ADD , ALU_SUB , ALU_AND , ALU_OR , ALU_XOR , ALU_SLT ,
      ALU_SLL , ALU_SLTU , ALU_SRL , ALU_SRA )
      
      for ( i <- 0 until 100) {
        val src_a = Random . nextLong () & 0xFFFFFFFFL
        val src_b = Random . nextLong () & 0xFFFFFFFFL
        val opr = Random . nextInt (10) 
        val aluop = array_op ( opr )
        
        val result = aluop match {
          case ALU_ADD    => src_a + src_b
          case ALU_SUB    => src_a - src_b
          case ALU_AND    => src_a & src_b
          case ALU_OR     => src_a | src_b
          case ALU_XOR    => src_a ^ src_b
          case ALU_SLT    => if ( src_a . toInt < src_b . toInt ) 1L else 0L
          case ALU_SLL    => src_a << ( src_b & 0x1F )
          case ALU_SLTU   => if ( src_a < src_b ) 1L else 0L
          case ALU_SRL    => src_a >>> ( src_b & 0x1F ) 
          case ALU_SRA    => ( src_a . toInt >> ( src_b & 0x1F ) ) . toLong 
          case _          => 0L
        }
        
        val result1 : BigInt = BigInt ( result ) & 0xFFFFFFFFL
        
        c . io . in_A . poke ( src_a . S )
        c . io . in_B . poke ( src_b . S )
        c . io . alu_Op . poke ( aluop )
        c . clock . step (1)

        c . io . out . expect ( result1 . toInt . S (32 . W) )
      }
      c . clock . step (2)
    }
  }
}