//TODO: Make the thing look nicer by making a control lines struct package and modules for each thing.

module vdc #(
    parameter bit DEBUG_MODE = 0,
    parameter bit FRAME_LOCK = 1
)(
    input wire        i_clk,
    input wire        i_clk_en,
    input wire        i_sync_rst,
    
    output wire       o_busy,
    input  wire       i_req,
    input  wire [3:0] i_opcode,
    input  wire [7:0] i_wdata,

    output wire       o_pixel_data,

    input  wire       i_uart_busy,
    output wire       o_uart_send_req,
    output wire [7:0] o_uart_send_data
);

    reg frame_lock;
    wire misc_buffer_push_available;
    wire vram_buffer_push_available;

    vdc_ctrl_pckg::vdc_ctrl_t ctrl;
    wire [4:0] vdc_fsm_val;

    vdc_fsm vdc_fsm (
        .i_clk                        (i_clk),
        .i_clk_en                     (i_clk_en),
        .i_sync_rst                   (i_sync_rst),
        .i_req                        (i_req),
        .i_opcode                     (i_opcode),
        .i_vram_buffer_push_available (vram_buffer_push_available),
        .i_misc_buffer_push_available (misc_buffer_push_available),
        .i_frame_lock                 (frame_lock),
        .o_ctrl                       (ctrl),
        .o_vdc_fsm_val                (vdc_fsm_val)
    );

    //Wdata buffer

    reg [7:0] wdata_buffer;
    always_ff @(posedge i_clk) begin
        if(i_clk_en && ctrl.wdata_buffer_trigger) begin
            wdata_buffer <= i_wdata; 
        end
    end

    //XY user vram buffer pointer registers

    wire x_set = ctrl.x_set;
    wire  y_set = ctrl.y_set;

    reg [4:0] u_vram_buffer_x;
    reg [4:0] u_vram_buffer_y;

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            u_vram_buffer_x <= 0;
            u_vram_buffer_y <= 0;
        end else if(i_clk_en) begin
            if(x_set) u_vram_buffer_x <= wdata_buffer[4:0];
            if(y_set) u_vram_buffer_y <= wdata_buffer[4:0];
        end
    end

    //User VRAM buffer   

    wire vram_buffer_rst = ctrl.vram_buffer_rst;
    wire vram_buffer_write = ctrl.vram_buffer_write;
    wire vram_buffer_input = ctrl.vram_buffer_input;
    reg [31:0][31:0] vram_buffer;

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            vram_buffer <= '{default: 0};
        end else if(i_clk_en) begin
            if(vram_buffer_rst) begin
                vram_buffer <= '{default: 0};
            end else if(vram_buffer_write) begin
                vram_buffer[u_vram_buffer_x][u_vram_buffer_y] <= vram_buffer_input;
            end
        end
    end

    wire vram_buffer_buffer_trigger = ctrl.vram_buffer_buffer_trigger;
    reg vram_buffer_buffer;

    always_ff @(posedge i_clk) begin
        if(i_clk_en && vram_buffer_buffer_trigger) begin
            vram_buffer_buffer <= vram_buffer[u_vram_buffer_x][u_vram_buffer_y];
        end
    end

    //VRAM

    wire vram_write = ctrl.vram_write;
    reg [31:0][31:0] vram;

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            vram <= '{default:0};
        end else if(i_clk_en && vram_write) begin
            vram <= vram_buffer;
        end
    end

    //Char buffer

    wire char_buffer_rst = ctrl.char_buffer_rst;
    wire char_buffer_write = ctrl.char_buffer_write;
    reg [3:0] char_buffer_ptr;
    reg [7:0] char_buffer [9:0];

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            char_buffer <= '{default:" "};
        end else if(i_clk_en) begin
            if(char_buffer_rst) begin
                char_buffer <= '{default:" "};
                char_buffer_ptr <= 0;
            end else if(char_buffer_write) begin
                char_buffer[char_buffer_ptr] <= bpu2char_ascii_lut_pckg::lut[wdata_buffer[4:0]];
                char_buffer_ptr <= (char_buffer_ptr == 9) ? 0 : (char_buffer_ptr + 1);
            end
        end
    end

    //Char display

    wire char_disp_write = ctrl.char_disp_write;
    reg [7:0] char_display [9:0];

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            char_display <= '{default:" "};
        end else if(i_clk_en && char_disp_write) begin
            char_display <= char_buffer;
        end
    end

    //Number display

    wire [7:0] bcd_lut_idx = (num_disp_val[7] && signed_mode) ? -num_disp_val : num_disp_val;
    wire [11:0] bcd_num_disp_input = bcd_lut_pckg::BCD_LUT[bcd_lut_idx];

    wire num_disp_num_write = ctrl.num_disp_num_write;
    wire num_disp_num_rst = ctrl.num_disp_num_rst;
    wire num_disp_sign_write = ctrl.num_disp_num_rst;
    wire num_disp_new_sign_mode = ctrl.num_disp_new_sign_mode;
    reg [7:0] num_disp_val;
    reg [7:0] num_display [3:0];
    reg signed_mode;

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            num_disp_val <= 0;
        end else if(i_clk_en) begin
            if(num_disp_num_rst) begin
                num_disp_val <= 0;
            end else if(num_disp_num_write) begin
                num_disp_val <= wdata_buffer;
            end
            if(num_disp_sign_write) begin
                signed_mode <= num_disp_new_sign_mode;
            end
        end
    end

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            num_display <= '{"0", "0", "0", " "};
        end else if(i_clk_en) begin
            if(num_disp_num_rst) begin
                num_display <= '{"0", "0", "0", " "};
            end else begin
                num_display[0] <= num_disp_val[7] ? "-" : "+";
                num_display[1] <= {4'h3, bcd_num_disp_input[11:8]};
                num_display[2] <= {4'h3, bcd_num_disp_input[7:4]};
                num_display[3] <= {4'h3, bcd_num_disp_input[3:0]};
            end
        end
    end

    //Video printer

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

    assign misc_buffer_push_available = (printer_y_ptr < 32);
    assign vram_buffer_push_available = ((printer_x_ptr == 33) && (printer_y_ptr == 0)) || (printer_y_ptr == 32);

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
        ascii_char_to_print = vram[printer_x_ptr[4:0]][printer_y_ptr[4:0]] ? "#" : " ";

        if(printer_y_ptr == 32) begin
            ascii_char_to_print = char_display[printer_x_ptr[3:0]];
            if(printer_x_ptr >= 10) ascii_char_to_print = " ";
            if(printer_x_ptr >= 28) ascii_char_to_print = num_display[printer_x_ptr[1:0]];
        end

        if(printer_x_ptr == 32) ascii_char_to_print = "\n";
        if(printer_x_ptr == 33) ascii_char_to_print = "\r";

        if((printer_y_ptr == 0) && (printer_x_ptr == 31)) ascii_char_to_print = 8'h1b;
        if((printer_y_ptr == 0) && (printer_x_ptr == 32)) ascii_char_to_print = "[";
        if((printer_y_ptr == 0) && (printer_x_ptr == 33)) ascii_char_to_print = "H";

    end

    assign o_busy = vdc_fsm_val != IDLE;

    assign o_pixel_data = vram_buffer_buffer;

    assign o_uart_send_req = !i_uart_busy;
    assign o_uart_send_data = ascii_char_to_print;

    //Frame lock logic
    generate
        if(FRAME_LOCK) begin
            always_ff @(posedge i_clk) begin
                if(i_sync_rst) begin
                    frame_lock <= 0;
                end else if(i_clk_en) begin
                    if((vdc_fsm_val == VRAM_BUFFER_PUSH) && !frame_lock) begin
                        frame_lock <= 1;
                    end else if((printer_x_ptr == 33) && (printer_y_ptr == 0) && !i_uart_busy) begin
                        frame_lock <= 0;
                    end
                end
            end
        end
    endgenerate

    //Debug mode shenanigans

    generate
        if(DEBUG_MODE) begin
            always_ff @(posedge i_clk) begin
                if(i_clk_en && o_uart_send_req) begin
                    //$write("%c", o_uart_send_data);
                end
            end
        end
    endgenerate
    

endmodule : vdc

