module  prog_gpio(
  input  clk,
  input  reset_n,
  input  avs_write,
  input  [4:0]  avs_address,
  input  [31:0] avs_writedata,
  input  [31:0] pio_i,
  output [31:0] avs_readdata,
  output [31:0] pio_o,
  output irq
);

logic[31:0] data_out;
logic[31:0] data_in;
logic[31:0] readdata;
logic[31:0] enable;
logic[31:0] irq_mask;
logic[31:0] irq_pol;

assign data_in = pio_i;
assign pio_o = data_out;
assign avs_readdata = readdata;
assign irq = '0;

always_comb begin
    case (avs_address)
        'd0  : readdata = data_in & enable;
        'd4  : readdata = enable;
        'd8  : readdata = irq_mask;
        'd12 : readdata = irq_pol;
        default : readdata = '0;
    endcase
end

always_ff @(posedge clk or negedge reset_n)
begin
    if(!reset_n)
    begin
        data_out <= '0;
        enable   <= '0;
        irq_mask <= '0;
        irq_pol  <= '0;
    end
    else if(avs_address)
    begin
        case (avs_address)
            'd0  : data_out <= avs_writedata & enable;
            'd4  : enable   <= avs_writedata;
            'd8  : irq_mask <= avs_writedata;
            'd12 : irq_pol  <= avs_writedata;
            //todo 16
        endcase   
    end
end

endmodule