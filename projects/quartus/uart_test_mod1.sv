module uart_test_mod1(
    input wire i_clk_50mhz,
    input wire i_push_button,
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

    
    localparam string DATASTR = "Hello world from the DE0-Nano!\r\n";

    wire [7:0] test_data [DATASTR.len()];

    genvar i;
    generate
        for(i = 0; i < DATASTR.len(); i++) begin : GenStr
            assign test_data[i] = DATASTR.getc(i);
        end
    endgenerate
    
    reg [$clog2(DATASTR.len())-1:0] data_ptr = 0;

    wire uart_send_busy;
    wire uart_send_req = !uart_send_busy;

    always_ff @(posedge clk) begin
        if(clk_en && uart_send_req) begin
            data_ptr <= (data_ptr == DATASTR.len()-1) ? 0 : (data_ptr + 1);
        end 
    end

    //always_ff @(posedge clk or posedge !i_push_button) begin
    //    if(!i_push_button) uart_send_req <= 1;
    //    else uart_send_req <= 0;
    //end

    uart_transmitter #(
        .CLK_FREQ(100000000),
        .BAUD_RATE(9600)
    ) uart_instance (
        .i_clk(clk),
        .i_clk_en(clk_en),
        .i_sync_rst(sync_rst),
        .o_send_busy(uart_send_busy),
        .i_send_req(uart_send_req),
        .i_send_data(test_data[data_ptr]),
        .o_uart_tx(o_tx)
    );


endmodule : uart_test_mod1