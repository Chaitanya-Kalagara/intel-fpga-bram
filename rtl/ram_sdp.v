// ram_sdp.v - Simple dual-port RAM (one write port, one read port, one clock)
// for Intel FPGAs (Quartus Prime Lite). Infers M9K / M10K / M20K block RAM.
//
// Write port: we, waddr, din.   Read port: re, raddr, dout (1-clock latency).
// Read and write can use different addresses in the same clock cycle.
// Read-during-write to the SAME address returns the OLD data (native block RAM).
module ram_sdp #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 10,
    parameter INIT_FILE  = ""
)(
    input  wire                  clk,
    input  wire                  we,
    input  wire [ADDR_WIDTH-1:0] waddr,
    input  wire [DATA_WIDTH-1:0] din,
    input  wire                  re,
    input  wire [ADDR_WIDTH-1:0] raddr,
    output reg  [DATA_WIDTH-1:0] dout
);
    localparam DEPTH = 1 << ADDR_WIDTH;
    (* ramstyle = "no_rw_check" *) reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    initial begin
        if (INIT_FILE != "") $readmemh(INIT_FILE, mem);
    end

    always @(posedge clk) begin
        if (we) mem[waddr] <= din;
        if (re) dout <= mem[raddr];
    end
endmodule
