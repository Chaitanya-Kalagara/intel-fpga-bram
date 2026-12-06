`timescale 1ns/1ps
module tb_wave;
  reg clk=0; always #5 clk=~clk;
  reg en=0, we=0; reg [9:0] addr=0; reg [7:0] din=0; wire [7:0] dout;
  ram_sp #(.DATA_WIDTH(8),.ADDR_WIDTH(10)) u(.clk(clk),.en(en),.we(we),.addr(addr),.din(din),.dout(dout));
  task op(input w, input [9:0] a, input [7:0] d); begin @(negedge clk); en=1; we=w; addr=a; din=d; end endtask
  initial begin
    $dumpfile("wave.vcd"); $dumpvars(0,tb_wave);
    op(1,10'h000,8'hA5); op(1,10'h001,8'h3C); op(1,10'h3FF,8'h5A);
    op(0,10'h000,0); op(0,10'h001,0); op(0,10'h3FF,0);
    op(1,10'h001,8'hC3); op(0,10'h001,0);
    @(negedge clk); en=0; @(negedge clk); @(negedge clk); $finish;
  end
endmodule
