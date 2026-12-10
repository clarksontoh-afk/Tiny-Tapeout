`default_nettype none
module pulse_sync (
    input wire clk,
    input wire rst_n,
    input wire async_in,
    output wire pulse
);
    reg sync1, sync2, sync2_d;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sync1 <= 1'b0;
            sync2 <= 1'b0;
            sync2_d <= 1'b0;
        end else begin
            sync1 <= async_in;
            sync2 <= sync1;
            sync2_d <= sync2;
        end
    end
    assign pulse = sync2 & ~sync2_d;
endmodule
`default_nettype wire
