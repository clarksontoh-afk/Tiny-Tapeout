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
    localparam [1:0] TX_IDLE = 2'd0, TX_LAUNCH = 2'd1, TX_WAIT = 2'd2;

    wire watch_pulse;
    wire [23:0] expected_cycles, age_cycles, interval_cycles;
    wire config_valid, interval_valid, measurement_started;
    wire [23:0] beat_error_cycles, average_cycles, min_cycles, max_cycles;
    wire beat_error_valid, stats_valid, dropout_flag, abnormal_flag;
    wire [7:0] status_byte;
    wire uart_tx, uart_busy, uart_done;
    reg measurement_valid;
    reg tx_req_d;
    reg [1:0] tx_state;
    reg [2:0] packet_index;
    reg [23:0] packet_interval, packet_beat_error;
    reg [7:0] packet_status;
    reg [7:0] uart_data;
    reg uart_start;

    wire clear_measurement = ui_in[2] | ~ui_in[1] | ~ena;

    pulse_sync u_pulse_sync (
        .clk(clk), .rst_n(rst_n), .async_in(ui_in[0]), .pulse(watch_pulse)
    );

    beat_rate u_beat_rate (
        .bph_sel(ui_in[5:3]),
        .expected_cycles(expected_cycles),
        .config_valid(config_valid)
    );

    timestamp u_timestamp (
        .clk(clk), .rst_n(rst_n), .clear(clear_measurement),
        .pulse(watch_pulse & ui_in[1] & ena),
        .age_cycles(age_cycles), .interval_cycles(interval_cycles),
        .interval_valid(interval_valid), .measurement_started(measurement_started)
    );

    beat_error u_beat_error (
        .clk(clk), .rst_n(rst_n), .clear(clear_measurement),
        .interval_valid(interval_valid), .interval_cycles(interval_cycles),
        .beat_error_cycles(beat_error_cycles), .beat_error_valid(beat_error_valid)
    );

    statistics u_statistics (
        .clk(clk), .rst_n(rst_n), .clear(clear_measurement),
        .interval_valid(interval_valid), .interval_cycles(interval_cycles),
        .average_cycles(average_cycles), .min_cycles(min_cycles),
        .max_cycles(max_cycles), .stats_valid(stats_valid)
    );

    dropout u_dropout (
        .clk(clk), .rst_n(rst_n), .clear(clear_measurement),
        .measurement_started(measurement_started),
        .interval_valid(interval_valid), .interval_cycles(interval_cycles),
        .age_cycles(age_cycles), .expected_cycles(expected_cycles),
        .dropout_flag(dropout_flag), .abnormal_flag(abnormal_flag)
    );

    uart #(.CLOCK_HZ(CLOCK_HZ), .BAUD(115200)) u_uart (
        .clk(clk), .rst_n(rst_n), .start(uart_start),
        .data_in(uart_data), .tx(uart_tx), .busy(uart_busy), .done(uart_done)
    );

    assign status_byte = {4'b0000, abnormal_flag, dropout_flag,
                          beat_error_valid, config_valid};

    always @* begin
        case (packet_index)
            3'd0: uart_data = 8'hA5;
            3'd1: uart_data = packet_interval[23:16];
            3'd2: uart_data = packet_interval[15:8];
            3'd3: uart_data = packet_interval[7:0];
            3'd4: uart_data = packet_beat_error[23:16];
            3'd5: uart_data = packet_beat_error[15:8];
            3'd6: uart_data = packet_beat_error[7:0];
            default: uart_data = packet_status;
        endcase
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            measurement_valid <= 1'b0;
            tx_req_d <= 1'b0;
            tx_state <= TX_IDLE;
            packet_index <= 3'd0;
            packet_interval <= 24'd0;
            packet_beat_error <= 24'd0;
            packet_status <= 8'd0;
            uart_start <= 1'b0;
        end else begin
            uart_start <= 1'b0;
            tx_req_d <= ui_in[6];

            if (clear_measurement)
                measurement_valid <= 1'b0;
            else if (interval_valid)
                measurement_valid <= 1'b1;

            case (tx_state)
                TX_IDLE: begin
                    if (ui_in[6] && !tx_req_d && !uart_busy && measurement_valid) begin
                        packet_interval <= interval_cycles;
                        packet_beat_error <= beat_error_cycles;
                        packet_status <= status_byte;
                        packet_index <= 3'd0;
                        tx_state <= TX_LAUNCH;
                    end
                end
                TX_LAUNCH: begin
                    if (!uart_busy) begin
                        uart_start <= 1'b1;
                        tx_state <= TX_WAIT;
                    end
                end
                TX_WAIT: begin
                    if (uart_done) begin
                        if (packet_index == 3'd7) begin
                            tx_state <= TX_IDLE;
                            packet_index <= 3'd0;
                        end else begin
                            packet_index <= packet_index + 1'b1;
                            tx_state <= TX_LAUNCH;
                        end
                    end
                end
                default: tx_state <= TX_IDLE;
            endcase
        end
    end

    assign uo_out[0] = uart_tx;
    assign uo_out[1] = measurement_valid;
    assign uo_out[2] = dropout_flag;
    assign uo_out[3] = beat_error_valid;
    assign uo_out[4] = abnormal_flag;
    assign uo_out[5] = ena & rst_n;
    assign uo_out[6] = stats_valid;
    assign uo_out[7] = ~config_valid;

    assign uio_out = 8'b0;
    assign uio_oe = 8'b0;

    wire unused_inputs = ^uio_in;
    wire unused_diag = ui_in[7];
endmodule
`default_nettype wire
