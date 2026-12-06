// ram_sp.v - Single-port synchronous RAM for Intel FPGAs (Quartus Prime Lite)
// Written so Quartus infers dedicated block RAM (M9K / M10K / M20K), not logic cells.
//
// Ports
//   clk   : clock (all operations on rising edge)
//   en    : port enable. 0 = RAM idle, dout holds its last value
//   we    : write enable. 1 = write din to mem[addr]
//   addr  : address, ADDR_WIDTH bits  (depth = 2**ADDR_WIDTH)
//   din   : write data, DATA_WIDTH bits
//   dout  : read data, DATA_WIDTH bits
//
// Timing
//   Read latency  = 1 clock. Data for addr presented at edge N is on dout after edge N.
//   Read-during-write (same port) = "old data": dout shows the value that was in
//   mem[addr] BEFORE the write. This matches the native M9K/M10K behaviour, so no
//   extra bypass logic is added.
//
// Optional init: set INIT_FILE to a $readmemh hex file name.
module ram_sp #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 10,          // 1024 words
    parameter INIT_FILE  = ""
)(
    input  wire                  clk,
    input  wire                  en,
    input  wire                  we,
    input  wire [ADDR_WIDTH-1:0] addr,
    input  wire [DATA_WIDTH-1:0] din,
    output reg  [DATA_WIDTH-1:0] dout
);
    localparam DEPTH = 1 << ADDR_WIDTH;

    // ramstyle tells Quartus to use embedded memory blocks.
    // "no_rw_check" removes read-during-write bypass logic.
    (* ramstyle = "no_rw_check" *) reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    initial begin
        if (INIT_FILE != "") $readmemh(INIT_FILE, mem);
    end

    always @(posedge clk) begin
        if (en) begin
            if (we) mem[addr] <= din;
            dout <= mem[addr];          // registered read -> maps into the RAM block
        end
    end
endmodule
