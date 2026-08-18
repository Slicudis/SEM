module video_printer (
    input  wire i_clk,
    input  wire i_clk_en,
    input  wire i_sync_rst,

    input  wire              i_uart_busy,
    input  wire [31:0][31:0] i_vram_vals,
    input  wire [7:0]        i_char_display_vals [9:0],
    input  wire [7:0]        i_num_display_vals [3:0],
    input  wire [4:0]        i_vdc_fsm_val,

    output wire              o_misc_buffer_push_available,
    output wire              o_vram_buffer_push_available,
    output wire              o_frame_lock,

    output wire              o_uart_send_req,
    output wire [7:0]        o_uart_send_data
    
);

    reg [5:0] printer_x_ptr;
    reg [5:0] printer_y_ptr;

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            printer_x_ptr <= 0;
            printer_y_ptr <= 32;
        end else if(i_clk_en) begin
            if(!i_uart_busy) begin
                printer_x_ptr <= (printer_x_ptr == 33) ? 0 : (printer_x_ptr + 1);
                if(printer_x_ptr == 33) printer_y_ptr <= (printer_y_ptr == 0) ? 32 : (printer_y_ptr - 1);
            end
        end
    end

    assign o_misc_buffer_push_available = (printer_y_ptr < 32);
    assign o_vram_buffer_push_available = ((printer_x_ptr == 33) && (printer_y_ptr == 0)) || (printer_y_ptr == 32);

    /*
        (char display)         (number display)  
        XXXXXXXXXX                  -000  (MISC displays)
        ################################  (pixel display row 0)
        ################################  (pixel display row 1)
        ...
        ################################  (pixel display row 31)
    */

    logic [7:0] ascii_char_to_print;
    always_comb begin
        ascii_char_to_print = i_vram_vals[printer_x_ptr[4:0]][printer_y_ptr[4:0]] ? "#" : " ";

        if(printer_y_ptr == 32) begin
            ascii_char_to_print = i_char_display_vals[printer_x_ptr[3:0]];
            if(printer_x_ptr >= 10) ascii_char_to_print = " ";
            if(printer_x_ptr >= 28) ascii_char_to_print = i_num_display_vals[printer_x_ptr[1:0]];
        end

        if(printer_x_ptr == 32) ascii_char_to_print = "\n";
        if(printer_x_ptr == 33) ascii_char_to_print = "\r";

        if((printer_y_ptr == 0) && (printer_x_ptr == 31)) ascii_char_to_print = 8'h1b;
        if((printer_y_ptr == 0) && (printer_x_ptr == 32)) ascii_char_to_print = "[";
        if((printer_y_ptr == 0) && (printer_x_ptr == 33)) ascii_char_to_print = "H";

    end

    //Frame lock logic
    
    reg frame_lock;
    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            frame_lock <= 0;
        end else if(i_clk_en) begin
            if((i_vdc_fsm_val == VRAM_BUFFER_PUSH) && !frame_lock) begin
                frame_lock <= 1;
            end else if((printer_x_ptr == 33) && (printer_y_ptr == 0) && !i_uart_busy) begin
                frame_lock <= 0;
            end
        end
    end

    assign o_uart_send_req = !i_uart_busy;
    assign o_uart_send_data = ascii_char_to_print;
    assign o_frame_lock = frame_lock;

endmodule : video_printer
