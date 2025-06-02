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
logic irq_sig;
logic irq_reg;

assign pio_o = data_out;
assign avs_readdata = readdata;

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
        data_in  <= '0;
        data_out <= '0;
        enable   <= '0;
        irq_mask <= '0;
        irq_pol  <= '0;
        irq_reg  <= '0;
    end
    else 
    begin
        data_in <= pio_i;

        if(irq_sig)
            irq_reg <= 1;

        if(avs_write)
        begin
            case (avs_address)
                'd0  : data_out <= avs_writedata & enable;
                'd4  : enable   <= avs_writedata;
                'd8  : irq_mask <= avs_writedata;
                'd12 : irq_pol  <= avs_writedata;
                'd16 : irq_reg  <= 0;
            endcase   
        end
    end
end

assign irq_sig = |((data_in ^ irq_pol) & enable & irq_mask);
assign irq = irq_reg;

endmodule