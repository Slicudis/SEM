module uart_test_mod2(
    input wire i_clk_50mhz,
    input wire i_rx,
    output wire o_tx
);

    //* === CLOCK SETUP ===

    wire clk; //100 MHz
    wire clk_en;

    reg initial_reset = 1'b1;
    wire sync_rst = clk_en && initial_reset;

    always_ff @(posedge clk) begin
        if(clk_en) begin
            initial_reset <= 1'b0;
        end
    end

    pll pll (
        .inclk0 (i_clk_50mhz),
        .c0     (clk),
        .locked (clk_en)
    );

    //* === UART setup ===

    localparam BAUDRATE = 9600;

    wire rec_data_available;
    wire [7:0] rec_data;

    wire uart_send_busy;
    wire uart_send_req = read_req_buffer;

    uart_receiver #(
        .CLK_FREQ(100000000),
        .BAUD_RATE(BAUDRATE),
        .BADDRWIDTH(4),
        .SAMPLE_EXP(2)
    ) uart_receiver_instance (
        .i_clk(clk),
        .i_clk_en(clk_en),
        .i_sync_rst(sync_rst),
        .o_data_available(rec_data_available),
        .o_data(rec_data),
        .i_read_req(!uart_send_busy && rec_data_available),
        .i_uart_rx(i_rx)
    );

    reg read_req_buffer;
    always_ff @(posedge clk) begin
        if(sync_rst) begin
            read_req_buffer <= 0;
        end else if(clk_en) begin
            read_req_buffer <= !uart_send_busy && rec_data_available;
        end
    end

    uart_transmitter #(
        .CLK_FREQ(100000000),
        .BAUD_RATE(BAUDRATE)
    ) uart_instance (
        .i_clk(clk),
        .i_clk_en(clk_en),
        .i_sync_rst(sync_rst),
        .o_send_busy(uart_send_busy),
        .i_send_req(uart_send_req),
        .i_send_data(rec_data),
        .o_uart_tx(o_tx)
    );

endmodule : uart_test_mod2