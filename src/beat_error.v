`default_nettype none
module beat_error (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        clear,
    input  wire        interval_valid,
    input  wire [23:0] interval_cycles,
    output reg  [23:0] beat_error_cycles,
    output reg         beat_error_valid
);
    reg [23:0] first_interval;
    reg        have_first;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            first_interval    <= 24'd0;
            have_first        <= 1'b0;
            beat_error_cycles <= 24'd0;
            beat_error_valid  <= 1'b0;
        end else if (clear) begin
            first_interval    <= 24'd0;
            have_first        <= 1'b0;
            beat_error_cycles <= 24'd0;
            beat_error_valid  <= 1'b0;
        end else begin
            beat_error_valid <= 1'b0;
            if (interval_valid) begin
                if (!have_first) begin
                    first_interval <= interval_cycles;
                    have_first <= 1'b1;
                end else begin
                    if (interval_cycles >= first_interval)
                        beat_error_cycles <= interval_cycles - first_interval;
                    else
                        beat_error_cycles <= first_interval - interval_cycles;
                    beat_error_valid <= 1'b1;
                    first_interval <= interval_cycles;
                end
            end
        end
    end
endmodule
`default_nettype wire
