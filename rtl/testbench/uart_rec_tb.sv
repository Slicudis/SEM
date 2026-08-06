module uart_rec_tb(
    input wire clk,
    input wire clk_en,
    input wire sync_rst   
);

    int cycles;

    logic       trans_i_send_req = 0;
    logic [7:0] trans_i_send_data =  8'b00101000;

    always_ff @(posedge clk) begin
        cycles <= cycles + 1;
        if(cycles == 5)      trans_i_send_req <= 1;
        else if(cycles == 6) trans_i_send_req <= 0;
    end

    wire trans_o_send_busy;
    wire trans_o_uart_tx;

    uart_transmitter #(
        .CLK_FREQ(1024),
        .BAUD_RATE(128)
    ) uart_instance (
        .i_clk(clk),
        .i_clk_en(clk_en),
        .i_sync_rst(sync_rst),
        .o_send_busy(trans_o_send_busy),
        .i_send_req(trans_i_send_req),
        .i_send_data(trans_i_send_data),
        .o_uart_tx(trans_o_uart_tx)
    );

    wire o_data_available;
    wire [7:0] o_data;
    wire i_reception_ack = 0;

    uart_receiver #(
        .CLK_FREQ(1024),
        .BAUD_RATE(128),
        .BADDRWIDTH(6),
        .SAMPLE_EXP(2)
    ) uart_receiver_instance (
        .i_clk(clk),
        .i_clk_en(clk_en),
        .i_sync_rst(sync_rst),
        .o_data_available(o_data_available),
        .o_data(o_data),
        .i_read_req(i_reception_ack),
        .i_uart_rx(trans_o_uart_tx)
    );

endmodule : uart_rec_tb