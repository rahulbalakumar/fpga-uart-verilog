module uart_top(
    input wire CLOCK_50,
    input wire [1:0] KEY,
    input wire [3:0] SW,
    output wire [6:0] HEX0,
    output wire [6:0] HEX1,
    output wire txd, 
    input wire rxd     
);

    wire [7:0] tx_data;
    wire tx_valid_wire;
    wire tx_ready;
    wire tx_busy;

    wire [7:0] rx_data;
    wire rx_valid;
    wire rx_ready;
    wire rx_busy;

    wire frame_error;
    wire overrun_error;

    // Edge detection for button
    reg key_prev;
    reg tx_valid_reg;

    always @(posedge CLOCK_50) begin
        key_prev <= KEY[0];
        if (key_prev == 1 && KEY[0] == 0)
            tx_valid_reg <= 1;
        else
            tx_valid_reg <= 0;
    end

    uart uart_inst(
        .clk(CLOCK_50),
        .rst(~KEY[1]),
        .s_axis_tdata(tx_data),
        .s_axis_tvalid(tx_valid_reg),
        .s_axis_tready(tx_ready),
        .txd(txd),
        .rxd(rxd),
        .tx_busy(tx_busy),
        .rx_busy(rx_busy),
        .rx_overrun_error(overrun_error),
        .rx_frame_error(frame_error),
        .prescale(16'd5208),
        .m_axis_tdata(rx_data),
        .m_axis_tvalid(rx_valid),
        .m_axis_tready(rx_ready)
    );

    // 7 segment decoders
    seg7_decoder dec0(
        .digit(rx_data[3:0]),
        .seg(HEX0)
    );

    seg7_decoder dec1(
        .digit(rx_data[7:4]),
        .seg(HEX1)
    );

    assign tx_data  = {4'b0000, SW};
    assign rx_ready = 1'b1;

endmodule