// tb_ram.v - self-checking testbench for ram_sp and ram_sdp
// Compares every read against a reference model and counts errors.
`timescale 1ns/1ps
module tb_ram;
    localparam DW = 8, AW = 10, DEPTH = 1 << AW;

    reg clk = 0;  always #5 clk = ~clk;   // 100 MHz

    // ---- DUT 1: single port ----
    reg en, we; reg [AW-1:0] addr; reg [DW-1:0] din; wire [DW-1:0] dout;
    ram_sp #(.DATA_WIDTH(DW), .ADDR_WIDTH(AW)) u_sp (
        .clk(clk), .en(en), .we(we), .addr(addr), .din(din), .dout(dout));

    // ---- DUT 2: simple dual port ----
    reg we2, re2; reg [AW-1:0] waddr, raddr; reg [DW-1:0] din2; wire [DW-1:0] dout2;
    ram_sdp #(.DATA_WIDTH(DW), .ADDR_WIDTH(AW)) u_sdp (
        .clk(clk), .we(we2), .waddr(waddr), .din(din2),
        .re(re2), .raddr(raddr), .dout(dout2));

    reg [DW-1:0] model  [0:DEPTH-1];
    reg [DW-1:0] model2 [0:DEPTH-1];
    integer i, errors = 0, checks = 0;
    reg [DW-1:0] exp;

    task check(input [DW-1:0] got, input [DW-1:0] want, input [8*24-1:0] tag);
        begin
            checks = checks + 1;
            if (got !== want) begin
                errors = errors + 1;
                $display("FAIL %0s t=%0t got=%h exp=%h", tag, $time, got, want);
            end
        end
    endtask

    // single-port helpers (drive on negedge, sample after posedge)
    task sp_write(input [AW-1:0] a, input [DW-1:0] d);
        begin @(negedge clk); en=1; we=1; addr=a; din=d; model[a]=d; end
    endtask
    task sp_read(input [AW-1:0] a);
        begin
            @(negedge clk); en=1; we=0; addr=a; exp=model[a];
            @(posedge clk); #1 check(dout, exp, "sp_read");
        end
    endtask

    initial begin
        $dumpfile("tb_ram.vcd"); $dumpvars(0, tb_ram);
        en=0; we=0; addr=0; din=0; we2=0; re2=0; waddr=0; raddr=0; din2=0;

        // T1: fill every address with a pattern, read all back
        for (i=0; i<DEPTH; i=i+1) sp_write(i, (i*7+3) & 8'hFF);
        for (i=0; i<DEPTH; i=i+1) sp_read(i);
        $display("T1 full write/read-back of %0d words done", DEPTH);

        // T2: boundary addresses
        sp_write(0, 8'hA5); sp_write(DEPTH-1, 8'h5A);
        sp_read(0); sp_read(DEPTH-1);
        $display("T2 boundary addresses done");

        // T3: random back-to-back writes and reads (1000 ops)
        for (i=0; i<1000; i=i+1) begin
            if ($random & 1) sp_write($random, $random);
            else             sp_read($random);
        end
        $display("T3 1000 random back-to-back ops done");

        // T4: en=0 must hold dout and block writes
        sp_read(5);  exp = dout;
        @(negedge clk); en=0; we=1; addr=5; din=~exp;      // write attempt while disabled
        @(posedge clk); #1 check(dout, exp, "en0_hold");
        sp_read(5);                                        // model unchanged -> still old value
        $display("T4 enable gating done");

        // T5: read-during-write returns OLD data
        sp_write(9, 8'h11);
        @(negedge clk); en=1; we=1; addr=9; din=8'h22; exp=8'h11; model[9]=8'h22;
        @(posedge clk); #1 check(dout, exp, "rdw_old");
        sp_read(9);                                        // now new value 22
        $display("T5 read-during-write (old data) done");

        // T6: dual port - write one address while reading another, same cycle
        for (i=0; i<DEPTH; i=i+1) begin
            @(negedge clk); we2=1; re2=0; waddr=i; din2=i ^ 8'h3C; model2[i]=i ^ 8'h3C;
        end
        for (i=1; i<DEPTH; i=i+1) begin
            @(negedge clk); we2=1; waddr=i-1; din2=~model2[i-1]; model2[i-1]=~model2[i-1];
                            re2=1; raddr=i;   exp=model2[i];
            @(posedge clk); #1 check(dout2, exp, "sdp_rw");
        end
        @(negedge clk); we2=0; re2=0;
        $display("T6 dual-port simultaneous read/write done");

        $display("------------------------------------------");
        if (errors == 0) $display("PASS: %0d checks, 0 errors", checks);
        else             $display("FAIL: %0d errors out of %0d checks", errors, checks);
        $display("------------------------------------------");
        $finish;
    end
endmodule
