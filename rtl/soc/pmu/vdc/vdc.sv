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

    //Char display

    wire [7:0] char_display_vals [9:0];

    char_display char_display_instance (
        .i_clk               (i_clk),
        .i_clk_en            (i_clk_en),
        .i_sync_rst          (i_sync_rst),
        .i_char_buffer_rst   (ctrl.char_buffer_rst),
        .i_char_buffer_write (ctrl.char_buffer_write),
        .i_char_disp_write   (ctrl.char_disp_write),
        .i_wdata_buffer      (wdata_buffer),
        .o_char_display_vals (char_display_vals)
    );

    //Number display

    wire [7:0] num_display_vals [3:0];

    num_display num_display (
        .i_clk              (i_clk),
        .i_clk_en           (i_clk_en),
        .i_sync_rst         (i_sync_rst),
        .i_num_write        (ctrl.num_disp_num_write),
        .i_num_rst          (ctrl.num_disp_num_rst),
        .i_sign_write       (ctrl.num_disp_sign_write),
        .i_new_sign_mode    (ctrl.num_disp_new_sign_mode),
        .i_wdata_buffer     (wdata_buffer),
        .o_num_display_vals (num_display_vals)
    );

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
            ascii_char_to_print = char_display_vals[printer_x_ptr[3:0]];
            if(printer_x_ptr >= 10) ascii_char_to_print = " ";
            if(printer_x_ptr >= 28) ascii_char_to_print = num_display_vals[printer_x_ptr[1:0]];
        end

        if(printer_x_ptr == 32) ascii_char_to_print = "\n";
        if(printer_x_ptr == 33) ascii_char_to_print = "\r";

        if((printer_y_ptr == 0) && (printer_x_ptr == 31)) ascii_char_to_print = 8'h1b;
        if((printer_y_ptr == 0) && (printer_x_ptr == 32)) ascii_char_to_print = "[";
        if((printer_y_ptr == 0) && (printer_x_ptr == 33)) ascii_char_to_print = "H";

    end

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

    assign o_busy = vdc_fsm_val != IDLE;

    assign o_pixel_data = vram_buffer_buffer;
    assign o_uart_send_req = !i_uart_busy;
    assign o_uart_send_data = ascii_char_to_print;

    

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

