`default_nettype none
module statistics #(
    parameter integer WINDOW_LOG2 = 4
) (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        clear,
    input  wire        interval_valid,
    input  wire [23:0] interval_cycles,
    output reg  [23:0] average_cycles,
    output reg  [23:0] min_cycles,
    output reg  [23:0] max_cycles,
    output reg  [4:0]  sample_count
);
    reg [31:0] accumulator;
    reg [23:0] min_work;
    reg [23:0] max_work;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            accumulator   <= 32'd0;
            average_cycles <= 24'd0;
            min_cycles    <= 24'hffffff;
            max_cycles    <= 24'd0;
            min_work      <= 24'hffffff;
            max_work      <= 24'd0;
            sample_count  <= 5'd0;
        end else if (clear) begin
            accumulator   <= 32'd0;
            average_cycles <= 24'd0;
            min_cycles    <= 24'hffffff;
            max_cycles    <= 24'd0;
            min_work      <= 24'hffffff;
            max_work      <= 24'd0;
            sample_count  <= 5'd0;
        end else if (interval_valid) begin
            if (interval_cycles < min_work) min_work <= interval_cycles;
            if (interval_cycles > max_work) max_work <= interval_cycles;

            if (sample_count == ((1 << WINDOW_LOG2) - 1)) begin
                average_cycles <= (accumulator + interval_cycles) >> WINDOW_LOG2;
                min_cycles <= (interval_cycles < min_work) ? interval_cycles : min_work;
                max_cycles <= (interval_cycles > max_work) ? interval_cycles : max_work;
                accumulator <= 32'd0;
                sample_count <= 5'd0;
                min_work <= 24'hffffff;
                max_work <= 24'd0;
            end else begin
                accumulator <= accumulator + interval_cycles;
                sample_count <= sample_count + 1'b1;
            end
        end
    end
endmodule
`default_nettype wire
