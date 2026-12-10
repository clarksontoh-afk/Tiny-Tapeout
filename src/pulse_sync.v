`default_nettype none
module pulse_sync (
    input  wire clk,
    input  wire rst_n,
    input  wire async_in,
    output reg  pulse
);
    reg sync_ff1;
    reg sync_ff2;
    reg sync_d;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sync_ff1 <= 1'b0;
            sync_ff2 <= 1'b0;
            sync_d   <= 1'b0;
            pulse    <= 1'b0;
        end else begin
            sync_ff1 <= async_in;
            sync_ff2 <= sync_ff1;
            sync_d   <= sync_ff2;
            pulse    <= sync_ff2 & ~sync_d;
        end
    end
endmodule
`default_nettype wire
