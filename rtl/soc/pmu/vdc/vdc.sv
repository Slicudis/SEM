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

    typedef enum logic [4:0] {
        IDLE=5'h1f,
        X_WRITE=5'd0,
        Y_WRITE=5'd1,
        PIXEL_SET=5'd2,
        PIXEL_RST=5'd3,
        LOAD_PIXEL=5'd4,
        VRAM_BUFFER_PUSH=5'd5,
        VRAM_BUFFER_RST=5'd6,
        CHAR_BUFFER_WRITE=5'd7,
        CHAR_BUFFER_PUSH=5'd8,
        CHAR_BUFFER_RST=5'd9,
        NUM_DISPLAY_WRITE=5'd10,
        NUM_DISPLAY_RST=5'd11,
        NUM_DISPLAY_SIGNED=5'd12,
        NUM_DISPLAY_UNSIGNED=5'd13
    } vdc_fsm_t;

    reg [4:0] vdc_fsm;
    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            vdc_fsm <= IDLE;
        end else if(i_clk_en) begin
            vdc_fsm <= vdc_fsm_next;
        end
    end

    logic [4:0] vdc_fsm_next;
    always_comb begin
        vdc_fsm_next = vdc_fsm;
        wdata_buffer_trigger = 0;
        x_set = 0;
        y_set = 0;
        vram_buffer_rst = 0;
        vram_buffer_write = 0;
        vram_buffer_input = 0;
        vram_buffer_buffer_trigger = 0;
        vram_write = 0;
        char_buffer_rst = 0;
        char_buffer_write = 0;
        char_disp_write = 0;
        num_disp_num_write = 0;
        num_disp_num_rst = 0;
        num_disp_sign_write = 0;
        num_disp_new_sign_mode = 0;
        case(vdc_fsm)
            IDLE: begin
                if(i_req) begin
                    vdc_fsm_next = {1'b0, i_opcode};
                    wdata_buffer_trigger = 1;
                end
                end
            X_WRITE: begin
                vdc_fsm_next = IDLE;
                x_set = 1;
                end
            Y_WRITE: begin
                vdc_fsm_next = IDLE;
                y_set = 1;
                end
            PIXEL_SET: begin
                vdc_fsm_next = IDLE;
                vram_buffer_write = 1;
                vram_buffer_input = 1;
                end
            PIXEL_RST: begin
                vdc_fsm_next = IDLE;
                vram_buffer_write = 1;
                vram_buffer_input = 0;
                end
            LOAD_PIXEL: begin
                vdc_fsm_next = IDLE;
                vram_buffer_buffer_trigger = 1;
                end
            VRAM_BUFFER_PUSH: begin
                if(vram_buffer_push_available && !frame_lock) begin
                    vdc_fsm_next = IDLE;
                    vram_write = 1;
                end
                end
            VRAM_BUFFER_RST: begin
                vdc_fsm_next = IDLE;
                vram_buffer_rst = 1;
                end
            CHAR_BUFFER_WRITE: begin
                vdc_fsm_next = IDLE;
                char_buffer_write = 1;
                end
            CHAR_BUFFER_PUSH: begin
                if(misc_buffer_push_available) begin
                    vdc_fsm_next = IDLE;
                    char_disp_write = 1;
                end
                end
            CHAR_BUFFER_RST: begin
                vdc_fsm_next = IDLE;
                char_buffer_rst = 1;
                end
            NUM_DISPLAY_WRITE: begin
                if(misc_buffer_push_available) begin
                    vdc_fsm_next = IDLE;
                    num_disp_num_write = 1;
                end
                end
            NUM_DISPLAY_RST: begin
                if(misc_buffer_push_available) begin
                    vdc_fsm_next = IDLE;
                    num_disp_num_rst = 1;
                end
                end
            NUM_DISPLAY_SIGNED: begin
                if(misc_buffer_push_available) begin
                    vdc_fsm_next = IDLE;
                    num_disp_sign_write = 1;
                    num_disp_new_sign_mode = 1;
                end
                end
            NUM_DISPLAY_UNSIGNED: begin
                if(misc_buffer_push_available) begin
                    vdc_fsm_next = IDLE;
                    num_disp_sign_write = 1;
                    num_disp_new_sign_mode = 0;
                end
                end
            default: /*Get stuck forever lol*/;
        endcase
    end

    //Wdata buffer

    logic wdata_buffer_trigger;
    reg [7:0] wdata_buffer;
    always_ff @(posedge i_clk) begin
        if(i_clk_en && wdata_buffer_trigger) begin
            wdata_buffer <= i_wdata; 
        end
    end

    //XY user vram buffer pointer registers

    logic x_set;
    logic y_set;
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

    logic vram_buffer_rst;
    logic vram_buffer_write;
    logic vram_buffer_input;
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

    logic vram_buffer_buffer_trigger;
    reg vram_buffer_buffer;

    always_ff @(posedge i_clk) begin
        if(i_clk_en && vram_buffer_buffer_trigger) begin
            vram_buffer_buffer <= vram_buffer[u_vram_buffer_x][u_vram_buffer_y];
        end
    end

    //VRAM

    logic vram_write;
    reg [31:0][31:0] vram;

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            vram <= '{default:0};
        end else if(i_clk_en && vram_write) begin
            vram <= vram_buffer;
        end
    end

    //Char buffer

    logic char_buffer_rst;
    logic char_buffer_write;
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

    logic char_disp_write;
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

    logic num_disp_num_write;
    logic num_disp_num_rst;
    logic num_disp_sign_write;
    logic num_disp_new_sign_mode;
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

    wire misc_buffer_push_available = (printer_y_ptr < 32);
    wire vram_buffer_push_available = ((printer_x_ptr == 33) && (printer_y_ptr == 0)) || (printer_y_ptr == 32);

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

    assign o_busy = vdc_fsm != IDLE;

    assign o_pixel_data = vram_buffer_buffer;

    assign o_uart_send_req = !i_uart_busy;
    assign o_uart_send_data = ascii_char_to_print;

    reg frame_lock;
    generate
        if(FRAME_LOCK) begin
            always_ff @(posedge i_clk) begin
                if(i_sync_rst) begin
                    frame_lock <= 0;
                end else if(i_clk_en) begin
                    if((vdc_fsm == VRAM_BUFFER_PUSH) && !frame_lock) begin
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

