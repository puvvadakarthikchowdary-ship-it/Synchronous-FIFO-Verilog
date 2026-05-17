// ============================================================
// Project  : Design and Verification of Synchronous FIFO
// Author   : Puvvada Karthik Chowdary
// Tool     : ModelSim / GTKWave
// Description: Parameterized synchronous FIFO with circular
//              buffer, full/empty flags, RTL implementation
// ============================================================

module sync_fifo #(
    parameter DATA_WIDTH = 8,   // Data bus width
    parameter DEPTH      = 16,  // FIFO depth (must be power of 2)
    parameter ADDR_WIDTH = 4    // log2(DEPTH)
)(
    input                   clk,
    input                   rst_n,    // Active-low reset
    input                   wr_en,    // Write enable
    input                   rd_en,    // Read enable
    input  [DATA_WIDTH-1:0] wr_data,  // Write data
    output reg [DATA_WIDTH-1:0] rd_data, // Read data
    output                  full,     // FIFO full flag
    output                  empty,    // FIFO empty flag
    output [ADDR_WIDTH:0]   fill_level // Number of entries
);

    // Internal memory — circular buffer
    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    // Read and write pointers (extra bit for full/empty detection)
    reg [ADDR_WIDTH:0] wr_ptr;
    reg [ADDR_WIDTH:0] rd_ptr;

    // Full and empty logic
    assign full       = (wr_ptr[ADDR_WIDTH] != rd_ptr[ADDR_WIDTH]) &&
                        (wr_ptr[ADDR_WIDTH-1:0] == rd_ptr[ADDR_WIDTH-1:0]);
    assign empty      = (wr_ptr == rd_ptr);
    assign fill_level = wr_ptr - rd_ptr;

    // Write operation
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_ptr <= 0;
        end else if (wr_en && !full) begin
            mem[wr_ptr[ADDR_WIDTH-1:0]] <= wr_data;
            wr_ptr <= wr_ptr + 1;
        end
    end

    // Read operation
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rd_ptr  <= 0;
            rd_data <= 0;
        end else if (rd_en && !empty) begin
            rd_data <= mem[rd_ptr[ADDR_WIDTH-1:0]];
            rd_ptr  <= rd_ptr + 1;
        end
    end

endmodule
