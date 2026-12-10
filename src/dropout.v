`default_nettype none
module dropout #(
    parameter [23:0] TOLERANCE_CYCLES = 24'd250000
) (
    input wire clk,
    input wire rst_n,
    input wire clear,
    input wire measurement_started,
    input wire interval_valid,
    input wire [23:0] interval_cycles,
    input wire [23:0] age_cycles,
    input wire [23:0] expected_cycles,
    output reg dropout_flag,
    output reg abnormal_flag
);
    wire [24:0] high_limit = {1'b0, expected_cycles} + {1'b0, TOLERANCE_CYCLES};
    wire [23:0] low_limit = expected_cycles - TOLERANCE_CYCLES;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            dropout_flag <= 1'b0;
            abnormal_flag <= 1'b0;
        end else if (clear) begin
            dropout_flag <= 1'b0;
            abnormal_flag <= 1'b0;
        end else begin
            if (measurement_started && ({1'b0, age_cycles} > high_limit))
                dropout_flag <= 1'b1;
            if (interval_valid &&
                ((interval_cycles < low_limit) ||
                 ({1'b0, interval_cycles} > high_limit)))
                abnormal_flag <= 1'b1;
        end
    end
endmodule
`default_nettype wire
