`default_nettype none
module statistics (
    input wire clk,
    input wire rst_n,
    input wire clear,
    input wire interval_valid,
    input wire [23:0] interval_cycles,
    output reg [23:0] average_cycles,
    output reg [23:0] min_cycles,
    output reg [23:0] max_cycles,
    output reg stats_valid
);
    // Average over 16 intervals. 16 * max interval (5,035,000)
    // fits in 27 bits; use 28 bits for margin.
    reg [27:0] sum;
    reg [3:0] count;
    reg [23:0] min_work, max_work;
    wire [23:0] next_min = (interval_cycles < min_work) ? interval_cycles : min_work;
    wire [23:0] next_max = (interval_cycles > max_work) ? interval_cycles : max_work;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sum <= 28'd0;
            count <= 4'd0;
            min_work <= 24'hffffff;
            max_work <= 24'd0;
            average_cycles <= 24'd0;
            min_cycles <= 24'd0;
            max_cycles <= 24'd0;
            stats_valid <= 1'b0;
        end else if (clear) begin
            sum <= 28'd0;
            count <= 4'd0;
            min_work <= 24'hffffff;
            max_work <= 24'd0;
            average_cycles <= 24'd0;
            min_cycles <= 24'd0;
            max_cycles <= 24'd0;
            stats_valid <= 1'b0;
        end else if (interval_valid) begin
            if (count == 4'd15) begin
                average_cycles <= (sum + interval_cycles) >> 4;
                min_cycles <= next_min;
                max_cycles <= next_max;
                stats_valid <= 1'b1;
                sum <= 28'd0;
                count <= 4'd0;
                min_work <= 24'hffffff;
                max_work <= 24'd0;
            end else begin
                sum <= sum + interval_cycles;
                count <= count + 1'b1;
                min_work <= next_min;
                max_work <= next_max;
            end
        end
    end
endmodule
`default_nettype wire
