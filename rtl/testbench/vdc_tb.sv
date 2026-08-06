`include "bcd_lut_pckg.sv"
`include "bpu2char_ascii_lut_pckg.sv"
module vdc_tb (
    input wire clk,
    input wire clk_en,
    input wire sync_rst
);

    wire o_busy;

    logic i_req;
    logic [3:0] i_opcode;
    logic [7:0] i_wdata;

    wire o_pixel_data;

    wire o_uart_send_req;
    wire [7:0] o_uart_send_data;

    int timer;
    always_ff @(posedge clk) begin
        if(sync_rst) timer <= 0;
        else if(!o_busy) timer <= timer + 1;
    end

    always_comb begin
        i_req = 0;
        i_opcode = 0;
        i_wdata = 0;
        if(timer == 4) begin
            i_req = 1;
            i_opcode = 0; //SET X
            i_wdata = 12; //SET X TO 12
        end else if(timer == 5) begin
            i_req = 1;
            i_opcode = 1; //SET Y
            i_wdata = 12; //SET Y TO 12
        end else if(timer == 6) begin
            i_req = 1;
            i_opcode = 2; //SET PIXEL
        end else if(timer == 7) begin
            i_req = 1;
            i_opcode = 5; //PUSH SCREEN BUFFER
        end else if(timer == 8) begin
            i_req = 1;
            i_opcode = 7; //WRITE CHAR BUFFER
            i_wdata = 7; //H
        end else if(timer == 9) begin
            i_req = 1;
            i_opcode = 7; //WRITE CHAR BUFFER
            i_wdata = 5; //E
        end else if(timer == 10) begin
            i_req = 1;
            i_opcode = 7; //WRITE CHAR BUFFER
            i_wdata = 11; //L
        end else if(timer == 11) begin
            i_req = 1;
            i_opcode = 7; //WRITE CHAR BUFFER
            i_wdata = 11; //L
        end else if(timer == 12) begin
            i_req = 1;
            i_opcode = 7; //WRITE CHAR BUFFER
            i_wdata = 14; //O
        end else if(timer == 13) begin
            i_req = 1;
            i_opcode = 7; //WRITE CHAR BUFFER
            i_wdata = 17; //R
        end else if(timer == 14) begin
            i_req = 1;
            i_opcode = 7; //WRITE CHAR BUFFER
            i_wdata = 4; //D
        end else if(timer == 15) begin
            i_req = 1;
            i_opcode = 8; //PUSH CHAR BUFFER
        end else if(timer == 16) begin
            i_req = 1;
            i_opcode = 10; //NUM DISP WRITE
            i_wdata = 67; //SIXSEVENNNNNNN
        end
    end

    longint uart_stall_cntr;
    logic i_uart_busy;
    logic [7:0] send_data_buffer;
    always_ff @(posedge clk) begin
        if(sync_rst) begin
            uart_stall_cntr <= 0;
            i_uart_busy <= 0;
        end else begin
            if(!i_uart_busy) begin
                if(o_uart_send_req) begin
                    i_uart_busy <= 1;
                    uart_stall_cntr <= 0;
                    send_data_buffer <= o_uart_send_data;
                end
            end else if(uart_stall_cntr < ((10**6)/(30*33*33))) begin
                uart_stall_cntr <= uart_stall_cntr + 1;
            end else begin
                uart_stall_cntr <= 0;
                i_uart_busy <= 0;
                //$write("%c", send_data_buffer);
            end
        end
    end
    

    vdc #(
        .DEBUG_MODE(1)
    ) vdc_instance (
        .i_clk(clk),
        .i_clk_en(clk_en),
        .i_sync_rst(sync_rst),
        .o_busy(o_busy),
        .i_req(i_req),
        .i_opcode(i_opcode),
        .i_wdata(i_wdata),
        .o_pixel_data(o_pixel_data),
        .i_uart_busy(i_uart_busy),
        .o_uart_send_req(o_uart_send_req),
        .o_uart_send_data(o_uart_send_data)
    );

endmodule