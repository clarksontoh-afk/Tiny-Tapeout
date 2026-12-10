`default_nettype none
module beat_rate #(
    parameter integer CLOCK_HZ = 25175000
) (
    input  wire [2:0] bph_sel,
    output reg  [23:0] expected_cycles,
    output reg         config_valid
);
    // BPH means alternating escapement impulses per hour.
    // Expected interval = CLOCK_HZ * 3600 / BPH.
    always @* begin
        config_valid = 1'b1;
        case (bph_sel)
            3'd0: expected_cycles = 24'd5035000; // 18,000 BPH
            3'd1: expected_cycles = 24'd4577272; // 19,800 BPH, rounded
            3'd2: expected_cycles = 24'd4195833; // 21,600 BPH, rounded
            3'd3: expected_cycles = 24'd3596428; // 25,200 BPH, rounded
            3'd4: expected_cycles = 24'd3146875; // 28,800 BPH
            3'd5: expected_cycles = 24'd2517500; // 36,000 BPH
            default: begin
                expected_cycles = 24'd3146875;
                config_valid = 1'b0;
            end
        endcase
    end
endmodule
`default_nettype wire
