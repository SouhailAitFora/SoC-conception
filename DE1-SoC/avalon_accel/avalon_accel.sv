module avalon_accel(
  input  clk,
  input  reset_n,
  // target interface
  input         avs_write,
  input  [31:0] avs_writedata,
  output [31:0] avs_readdata,
  input  [4:0]  avs_address,
  // initiator interface
  output logic       avm_write,
  output logic       avm_read,
  input              avm_waitrequest,
  output logic[31:0] avm_writedata,
  input  [31:0]      avm_readdata,
  output logic[31:0] avm_address,
  // interrupt
  output logic irq
);

/*******************************
* Registers
  R0  -> K0
  R1  -> K1
  R2  -> K2
  R3  -> K3
  R4  -> src
  R5  -> dest
  R6  -> num
  R7  -> ctrl/status
*******************************/
logic[31:0] R[0:7];

// Aliases
wire[3:0][31:0] key_reg  = {R[3],R[2],R[1],R[0]};
wire[31:0]      src_addr_reg = R[4];
wire[31:0]     dest_addr_reg = R[5];
wire[31:0]       num_blk_reg = R[6];
wire[31:0]          ctrl_reg = R[7];

wire start_dma = ctrl_reg[0];

// Avalon Target interface to update the registers
always_ff@(posedge clk or negedge reset_n)
  if(!reset_n)
    for(int i=0; i<8;i++)
      R[i] <= '0;
  else if(avs_write)
      R[avs_address[4:2]] <= avs_writedata;

assign avs_readdata = R[avs_address[4:2]];

// state machine

enum logic[2:0] {INIT, R1, R2, C, W1, W2, IRQ, NEVER} state;

logic[1:0][31:0] data_in;
logic[1:0][31:0] data_out;
logic[63:0] result;
logic[31:0] num_counter;
logic finish;
logic present_start;
logic present_eoc;

assign finish = (num_counter == num_blk_reg - 1);

always_ff@(posedge clk or negedge reset_n)
begin
  if(!reset_n)
  begin
    state <= INIT;
    data_in <= '0;
    num_counter <= '0;
    present_start <= 0;
    data_out <= '0;
  end
  else
  begin
    if(state == R1)
      data_in[0] <= avm_readdata;

    if(state == R2)
      data_in[1] <= avm_readdata;

    case(state)
    INIT : if(start_dma) state <= R1;

    R1   : if(!avm_waitrequest) state <= R2;

    R2   : if(!avm_waitrequest)begin
      state <= C;
      present_start <= 1;
    end 

    C    : begin
      present_start <= 0;
      if(present_eoc) begin
        state <= W1;
        data_out <= result;
      end;
    end

    W1   : if(!avm_waitrequest) state <= W2;

    W2   : begin
      if(!avm_waitrequest)
        if(finish) begin
          state <= IRQ;
          num_counter <= '0;
        end
        else begin
          state <= R1;
          num_counter <= num_counter + 1;
        end
    end

    IRQ  : if(!start_dma) state <= INIT;
    
    NEVER : begin
    end
    endcase
  end
end

always_comb
begin
  avm_read = 0;
  avm_write = 0;
  avm_address = 0;
  avm_writedata = '0;
  irq = 0;

  case(state)
  INIT : begin
  end

  R1 : begin
    avm_read = 1;
    avm_address = src_addr_reg + 8 * num_counter;
  end

  R2 : begin
    avm_read = 1;
    avm_address = src_addr_reg + 8 * num_counter + 4;
  end

  C  : begin
  end

  W1 : begin
    avm_write = 1;
    avm_address = dest_addr_reg + 8 * num_counter;
    avm_writedata = data_out[0];
  end

  W2 : begin
    avm_write = 1;
    avm_address = dest_addr_reg + 8 * num_counter + 4;
    avm_writedata = data_out[1];
  end

  IRQ : irq = 1;

  NEVER : begin
  end

  endcase
end

present present_0(
          .clk(clk),
          .nrst(reset_n),
          .start(present_start),
          .eoc(present_eoc),
          .plaintext(data_in),
          .key(key_reg),
          .ciphertext(result)
);

endmodule