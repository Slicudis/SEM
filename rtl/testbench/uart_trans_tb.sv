module uart_trans_tb(
    input wire clk,
    input wire clk_en,
    input wire sync_rst
);

    int cycles;

    logic       i_send_req = 0;
    logic [7:0] i_send_data =  8'b00000000;

    always_ff @(posedge clk) begin
        cycles <= cycles + 1;
        if(cycles == 5)      i_send_req <= 1;
        //else if(cycles == 6) i_send_req <= 0;
    end

    wire o_send_busy;
    wire o_uart_tx;

    uart_transmitter #(
        .CLK_FREQ(2),
        .BAUD_RATE(1)
    ) uart_instance (
        .i_clk(clk),
        .i_clk_en(clk_en),
        .i_sync_rst(sync_rst),
        .o_send_busy(o_send_busy),
        .i_send_req(i_send_req),
        .i_send_data(i_send_data),
        .o_uart_tx(o_uart_tx)
    );

endmodule : uart_trans_tb