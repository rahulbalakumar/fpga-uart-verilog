`timescale 1ns/1ps

module uart_tb;
    reg clk;
    reg rst;
    reg [7:0] s_axis_tdata;
    reg s_axis_tvalid;
    reg m_axis_tready;
    reg [15:0] prescale;

    wire s_axis_tready;
    wire [7:0] m_axis_tdata;
    wire m_axis_tvalid;
    wire txd;
    wire tx_busy,rx_busy,rx_overrun_error,rx_frame_error;


    uart #(.DATA_WIDTH(8)) uart_inst(
        .clk(clk),
        .rst(rst),
        .s_axis_tdata(s_axis_tdata),
        .s_axis_tvalid(s_axis_tvalid),
        .s_axis_tready(s_axis_tready),
        .m_axis_tdata(m_axis_tdata),
        .m_axis_tvalid(m_axis_tvalid),
        .m_axis_tready(m_axis_tready),
        .txd(txd),
        .rxd(txd),
        .tx_busy(tx_busy),
        .rx_busy(rx_busy),
        .rx_overrun_error(rx_overrun_error),
        .rx_frame_error(rx_frame_error),
        .prescale(prescale)
    );

    always #10 clk = ~clk;

    initial begin
        $dumpfile("uart_wave.vcd");
        $dumpvars(0, uart_tb);        

        clk = 1'b0;
        rst = 1'b1;
        s_axis_tdata = 8'b00000000;
        s_axis_tvalid = 1'b0;
        m_axis_tready = 1'b1;
        prescale = 16'd5208;  // correct baud rate
        #60;

        rst = 0;

        #60;


        s_axis_tdata = 8'b10101010;
        s_axis_tvalid = 1'b1;

        #20;

        s_axis_tvalid = 1'b0;

        #8332800;  // correct wait time

        
        $display("Expected: %b, Got: %b", s_axis_tdata, m_axis_tdata);
        $finish;
    end

   



endmodule
