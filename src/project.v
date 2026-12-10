`default_nettype none
module tt_um_CLARKSON_TIME (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);
    localparam integer CLOCK_HZ = 25175000;

    wire watch_pulse;
    wire [23:0] expected_cycles;
    wire config_valid;
    wire [23:0] age_cycles;
    wire [23:0] interval_cycles;
    wire interval_valid;
    wire [23:0] beat_error_cycles;
    wire beat_error_valid;
    wire [23:0] average_cycles;
    wire [23:0] min_cycles;
    wire [23:0] max_cycles;
    wire [4:0] sample_count;
    wire dropout_flag;
    wire abnormal_flag;

    reg measurement_valid;
    reg [1:0] tx_state;
    reg [3:0] packet_index;
    reg tx_req_d;
    reg [7:0] tx_byte;
    wire uart_tx;
    wire uart_busy;
    reg uart_start;

    pulse_sync u_sync (
        .clk(clk), .rst_n(rst_n), .async_in(ui_in[0]), .pulse(watch_pulse)
    );

    beat_rate #(.CLOCK_HZ(CLOCK_HZ)) u_rate (
        .bph_sel(ui_in[5:3]),
        .expected_cycles(expected_cycles),
        .config_valid(config_valid)
    );

    timestamp u_timestamp (
        .clk(clk), .rst_n(rst_n), .clear(ui_in[2] | ~ui_in[1]),
        .pulse(watch_pulse & ui_in[1] & ena),
        .age_cycles(age_cycles),
        .interval_cycles(interval_cycles),
        .interval_valid(interval_valid)
    );

    beat_error u_beat_error (
        .clk(clk), .rst_n(rst_n), .clear(ui_in[2] | ~ui_in[1]),
        .interval_valid(interval_valid),
        .interval_cycles(interval_cycles),
        .beat_error_cycles(beat_error_cycles),
        .beat_error_valid(beat_error_valid)
    );

    statistics u_statistics (
        .clk(clk), .rst_n(rst_n), .clear(ui_in[2] | ~ui_in[1]),
        .interval_valid(interval_valid),
        .interval_cycles(interval_cycles),
        .average_cycles(average_cycles),
        .min_cycles(min_cycles),
        .max_cycles(max_cycles),
        .sample_count(sample_count)
    );

    dropout u_dropout (
        .clk(clk), .rst_n(rst_n), .clear(ui_in[2] | ~ui_in[1]),
        .interval_valid(interval_valid),
        .interval_cycles(interval_cycles),
        .expected_cycles(expected_cycles),
        .age_cycles(age_cycles),
        .dropout_flag(dropout_flag),
        .abnormal_flag(abnormal_flag)
    );

    uart #(.CLOCK_HZ(CLOCK_HZ), .BAUD(115200)) u_uart (
        .clk(clk), .rst_n(rst_n), .start(uart_start),
        .data_in(tx_byte), .tx(uart_tx), .busy(uart_busy)
    );

    // UART packet: A5, interval[23:16], interval[15:8], interval[7:0],
    // beat_error[23:16], beat_error[15:8], beat_error[7:0], status.
    always @* begin
        case (packet_index)
            4'd0: tx_byte = 8'hA5;
            4'd1: tx_byte = interval_cycles[23:16];
            4'd2: tx_byte = interval_cycles[15:8];
            4'd3: tx_byte = interval_cycles[7:0];
            4'd4: tx_byte = beat_error_cycles[23:16];
            4'd5: tx_byte = beat_error_cycles[15:8];
            4'd6: tx_byte = beat_error_cycles[7:0];
            default: tx_byte = {4'b0000, abnormal_flag, dropout_flag,
                                beat_error_valid, config_valid};
        endcase
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            measurement_valid <= 1'b0;
            tx_state <= 2'd0;
            packet_index <= 4'd0;
            tx_req_d <= 1'b0;
            uart_start <= 1'b0;
        end else begin
            uart_start <= 1'b0;
            if (ui_in[2] || !ui_in[1])
                measurement_valid <= 1'b0;
            else if (interval_valid)
                measurement_valid <= 1'b1;

            tx_req_d <= ui_in[6];
            case (tx_state)
                2'd0: begin // idle
                    if (ui_in[6] && !tx_req_d && !uart_busy) begin
                        packet_index <= 4'd0;
                        tx_state <= 2'd1;
                    end
                end
                2'd1: begin // issue one-cycle start request; packet_index remains stable
                    uart_start <= 1'b1;
                    tx_state <= 2'd2;
                end
                2'd2: begin // wait until UART accepts the byte
                    if (uart_busy)
                        tx_state <= 2'd3;
                end
                2'd3: begin // wait until this byte has completed
                    if (!uart_busy) begin
                        if (packet_index == 4'd7) begin
                            packet_index <= 4'd0;
                            tx_state <= 2'd0;
                        end else begin
                            packet_index <= packet_index + 1'b1;
                            tx_state <= 2'd1;
                        end
                    end
                end
                default: tx_state <= 2'd0;
            endcase
        end
    end

    assign uo_out[0] = uart_tx;
    assign uo_out[1] = measurement_valid;
    assign uo_out[2] = dropout_flag;
    assign uo_out[3] = beat_error_valid;
    assign uo_out[4] = abnormal_flag;
    assign uo_out[5] = ena & rst_n;
    assign uo_out[6] = (sample_count == 0) & measurement_valid;
    assign uo_out[7] = ~config_valid;

    assign uio_out = 8'b0;
    assign uio_oe  = 8'b0;

    wire _unused = &{1'b0, uio_in, average_cycles, min_cycles,
                     max_cycles, age_cycles[23:0]};
endmodule
`default_nettype wire
