//TODO: Make the thing look nicer by making a control lines struct package and modules for each thing.

module vdc #(
    parameter bit DEBUG_MODE = 0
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

    wire frame_lock;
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

    //VRAM

    wire [31:0][31:0] vram_vals;
    wire              vram_buffer_buffer;

    vram vram (
        .i_clk                        (i_clk),
        .i_clk_en                     (i_clk_en),
        .i_sync_rst                   (i_sync_rst),
        .i_x_set                      (ctrl.x_set),
        .i_y_set                      (ctrl.y_set),
        .i_vram_buffer_rst            (ctrl.vram_buffer_rst),
        .i_vram_buffer_write          (ctrl.vram_buffer_write),
        .i_vram_buffer_input          (ctrl.vram_buffer_input),
        .i_vram_buffer_buffer_trigger (ctrl.vram_buffer_buffer_trigger),
        .i_vram_write                 (ctrl.vram_write),
        .i_wdata_buffer               (wdata_buffer),
        .o_vram_vals                  (vram_vals),
        .o_vram_buffer_buffer         (vram_buffer_buffer)
    );

    //Char display

    wire [7:0] char_display_vals [9:0];

    char_display char_display (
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

    video_printer video_printer (
        .i_clk                        (i_clk),
        .i_clk_en                     (i_clk_en),
        .i_sync_rst                   (i_sync_rst),
        .i_uart_busy                  (i_uart_busy),
        .i_vram_vals                  (vram_vals),
        .i_char_display_vals          (char_display_vals),
        .i_num_display_vals           (num_display_vals),
        .i_vdc_fsm_val                (vdc_fsm_val),
        .o_misc_buffer_push_available (misc_buffer_push_available),
        .o_vram_buffer_push_available (vram_buffer_push_available),
        .o_frame_lock                 (frame_lock),
        .o_uart_send_req              (o_uart_send_req),
        .o_uart_send_data             (o_uart_send_data)
    );

    assign o_busy = vdc_fsm_val != IDLE;

    assign o_pixel_data = vram_buffer_buffer;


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

