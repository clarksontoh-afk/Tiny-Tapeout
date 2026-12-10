`default_nettype none
module uart #(
    parameter integer CLOCK_HZ = 25175000,
    parameter integer BAUD = 115200
) (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       start,
    input  wire [7:0] data_in,
    output reg        tx,
    output reg        busy
);
    localparam integer DIVISOR = CLOCK_HZ / BAUD;
    reg [15:0] baud_count;
    reg [3:0] bit_index;
    reg [9:0] frame;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            tx <= 1'b1;
            busy <= 1'b0;
            baud_count <= 16'd0;
            bit_index <= 4'd0;
            frame <= 10'h3ff;
        end else begin
            if (!busy) begin
                tx <= 1'b1;
                baud_count <= 16'd0;
                if (start) begin
                    frame <= {1'b1, data_in, 1'b0};
                    busy <= 1'b1;
                    bit_index <= 4'd0;
                    tx <= 1'b0;
                end
            end else if (baud_count == DIVISOR - 1) begin
                baud_count <= 16'd0;
                bit_index <= bit_index + 1'b1;
                if (bit_index == 4'd9) begin
                    busy <= 1'b0;
                    tx <= 1'b1;
                end else begin
                    tx <= frame[bit_index + 1'b1];
                end
            end else begin
                baud_count <= baud_count + 1'b1;
            end
        end
    end
endmodule
`default_nettype wire
