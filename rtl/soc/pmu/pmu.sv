module pmu #(
    parameter     UART_BAUDRATE = 9600,
    parameter     CLOCK_FREQ = 100_000_000,
    parameter bit DEBUG_MODE = 0
)(
    input  wire       i_clk,
    input  wire       i_clk_en,
    input  wire       i_sync_rst,

    //MMIO interface

    input  wire       i_req,
    input  wire       i_rw,
    input  wire [3:0] i_opcode,
    input  wire [7:0] i_wdata,

    output wire       o_busy,
    output wire [7:0] o_data,

    //UART interface

    input  wire       i_uart_rx,
    output wire       o_uart_tx

);

    wire [7:0] decoded_controller;

    wire       data_rdy_notif; //! UNUSED for now
    wire [7:0] raw_received_byte; //! UNUSED for now

    controller_driver #(
        .UART_BAUDRATE (UART_BAUDRATE),
        .CLOCK_FREQ    (CLOCK_FREQ)
    ) controller_driver (
        .i_clk                (i_clk),
        .i_clk_en             (i_clk_en),
        .i_sync_rst           (i_sync_rst),
        .i_req                (i_req && req_tgt[0]),
        .o_decoded_controller (decoded_controller),
        .o_data_rdy_notif     (data_rdy_notif),
        .o_raw_byte           (raw_received_byte),
        .i_uart_rx            (i_uart_rx)
    );

    wire pixel_data;
    
    wire       uart_trans_busy;
    wire       uart_trans_send_req;
    wire [7:0] uart_trans_send_data;

    wire vdc_req = i_req && (i_opcode != 4'hf) && (i_rw ^^ (i_opcode == 4'h4));

    vdc #(
        .DEBUG_MODE(DEBUG_MODE)
    ) vdc_instance (
        .i_clk            (i_clk),
        .i_clk_en         (i_clk_en),
        .i_sync_rst       (i_sync_rst),
        .o_busy           (o_busy),
        .i_req            (vdc_req),
        .i_opcode         (i_opcode),
        .i_wdata          (i_wdata),
        .o_pixel_data     (pixel_data),
        .i_uart_busy      (uart_trans_busy),
        .o_uart_send_req  (uart_trans_send_req),
        .o_uart_send_data (uart_trans_send_data)
    );

    uart_transmitter #(
        .CLK_FREQ  (CLOCK_FREQ),
        .BAUD_RATE (UART_BAUDRATE)
    ) uart_transmitter (
        .i_clk       (i_clk),
        .i_clk_en    (i_clk_en),
        .i_sync_rst  (i_sync_rst),
        .o_send_busy (uart_trans_busy),
        .i_send_req  (uart_trans_send_req),
        .i_send_data (uart_trans_send_data),
        .o_uart_tx   (o_uart_tx)
    );

    reg [1:0] req_tgt;

    always_ff @(posedge i_clk) begin
        if(i_clk_en && i_req && !o_busy) begin
            req_tgt[0] <= (i_opcode == 4'hf);
            req_tgt[1] <= (i_opcode == 4'h4);
        end
    end

    assign o_data = req_tgt[0] ? decoded_controller : {7'h0, pixel_data && req_tgt[1]};

    logic debug_illegal_req;

    always_comb begin
        debug_illegal_req = 0;
        if(i_req) begin
            if(i_rw) begin
                if(i_opcode == 4'h4) debug_illegal_req = 1;
                if(i_opcode == 4'hf) debug_illegal_req = 1;
            end else begin
                debug_illegal_req = 1;
                if(i_opcode == 4'h4) debug_illegal_req = 0;
                if(i_opcode == 4'hf) debug_illegal_req = 0;
            end
        end
    end

endmodule : pmu
