`default_nettype none
module beat_error (
    input wire clk,
    input wire rst_n,
    input wire clear,
    input wire interval_valid,
    input wire [23:0] interval_cycles,
    output reg [23:0] beat_error_cycles,
    output reg beat_error_valid
);
    reg [23:0] previous_interval;
    reg have_previous_interval;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            previous_interval <= 24'd0;
            have_previous_interval <= 1'b0;
            beat_error_cycles <= 24'd0;
            beat_error_valid <= 1'b0;
        end else if (clear) begin
            previous_interval <= 24'd0;
            have_previous_interval <= 1'b0;
            beat_error_cycles <= 24'd0;
            beat_error_valid <= 1'b0;
        end else begin
            beat_error_valid <= 1'b0;
            if (interval_valid) begin
                if (have_previous_interval) begin
                    if (interval_cycles >= previous_interval)
                        beat_error_cycles <= interval_cycles - previous_interval;
                    else
                        beat_error_cycles <= previous_interval - interval_cycles;
                    beat_error_valid <= 1'b1;
                end
                previous_interval <= interval_cycles;
                have_previous_interval <= 1'b1;
            end
        end
    end
endmodule
`default_nettype wire
