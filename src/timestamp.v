`default_nettype none
module timestamp (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        clear,
    input  wire        pulse,
    output reg  [23:0] age_cycles,
    output reg  [23:0] interval_cycles,
    output reg         interval_valid
);
    reg have_previous;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            age_cycles      <= 24'd0;
            interval_cycles <= 24'd0;
            interval_valid  <= 1'b0;
            have_previous   <= 1'b0;
        end else if (clear) begin
            age_cycles      <= 24'd0;
            interval_cycles <= 24'd0;
            interval_valid  <= 1'b0;
            have_previous   <= 1'b0;
        end else begin
            interval_valid <= 1'b0;
            if (pulse) begin
                if (have_previous) begin
                    interval_cycles <= age_cycles;
                    interval_valid  <= 1'b1;
                end
                age_cycles    <= 24'd0;
                have_previous <= 1'b1;
            end else if (&age_cycles) begin
                age_cycles <= age_cycles; // saturate instead of wrapping
            end else begin
                age_cycles <= age_cycles + 24'd1;
            end
        end
    end
endmodule
`default_nettype wire
