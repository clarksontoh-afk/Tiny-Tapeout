`default_nettype none
module dropout #(
    parameter [23:0] TOLERANCE_CYCLES = 24'd250000
) (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        clear,
    input  wire        interval_valid,
    input  wire [23:0] interval_cycles,
    input  wire [23:0] expected_cycles,
    input  wire [23:0] age_cycles,
    output reg         dropout_flag,
    output reg         abnormal_flag
);
    wire [24:0] timeout_limit = {1'b0, expected_cycles} + {1'b0, TOLERANCE_CYCLES};

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            dropout_flag <= 1'b0;
            abnormal_flag <= 1'b0;
        end else if (clear) begin
            dropout_flag <= 1'b0;
            abnormal_flag <= 1'b0;
        end else begin
            if (age_cycles > timeout_limit[23:0])
                dropout_flag <= 1'b1;
            if (interval_valid) begin
                if ((interval_cycles < (expected_cycles - TOLERANCE_CYCLES)) ||
                    (interval_cycles > (expected_cycles + TOLERANCE_CYCLES)))
                    abnormal_flag <= 1'b1;
            end
        end
    end
endmodule
`default_nettype wire
