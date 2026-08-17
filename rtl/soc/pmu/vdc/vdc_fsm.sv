import vdc_ctrl_pckg::*;
module vdc_fsm (
    input wire        i_clk,
    input wire        i_clk_en,
    input wire        i_sync_rst,
    
    input  wire       i_req,
    input  wire [3:0] i_opcode,
    input  wire       i_vram_buffer_push_available,
    input  wire       i_misc_buffer_push_available,
    input  wire       i_frame_lock,

    output vdc_ctrl_t o_ctrl,
    output wire [4:0] o_vdc_fsm_val
);

    vdc_ctrl_t ctrl;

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
        ctrl = 0;
        case(vdc_fsm)
            IDLE: begin
                if(i_req) begin
                    vdc_fsm_next = {1'b0, i_opcode};
                    ctrl.wdata_buffer_trigger = 1;
                end
                end
            X_WRITE: begin
                vdc_fsm_next = IDLE;
                ctrl.x_set = 1;
                end
            Y_WRITE: begin
                vdc_fsm_next = IDLE;
                ctrl.y_set = 1;
                end
            PIXEL_SET: begin
                vdc_fsm_next = IDLE;
                ctrl.vram_buffer_write = 1;
                ctrl.vram_buffer_input = 1;
                end
            PIXEL_RST: begin
                vdc_fsm_next = IDLE;
                ctrl.vram_buffer_write = 1;
                ctrl.vram_buffer_input = 0;
                end
            LOAD_PIXEL: begin
                vdc_fsm_next = IDLE;
                ctrl.vram_buffer_buffer_trigger = 1;
                end
            VRAM_BUFFER_PUSH: begin
                if(i_vram_buffer_push_available && !i_frame_lock) begin
                    vdc_fsm_next = IDLE;
                    ctrl.vram_write = 1;
                end
                end
            VRAM_BUFFER_RST: begin
                vdc_fsm_next = IDLE;
                ctrl.vram_buffer_rst = 1;
                end
            CHAR_BUFFER_WRITE: begin
                vdc_fsm_next = IDLE;
                ctrl.char_buffer_write = 1;
                end
            CHAR_BUFFER_PUSH: begin
                if(i_misc_buffer_push_available) begin
                    vdc_fsm_next = IDLE;
                    ctrl.char_disp_write = 1;
                end
                end
            CHAR_BUFFER_RST: begin
                vdc_fsm_next = IDLE;
                ctrl.char_buffer_rst = 1;
                end
            NUM_DISPLAY_WRITE: begin
                if(i_misc_buffer_push_available) begin
                    vdc_fsm_next = IDLE;
                    ctrl.num_disp_num_write = 1;
                end
                end
            NUM_DISPLAY_RST: begin
                if(i_misc_buffer_push_available) begin
                    vdc_fsm_next = IDLE;
                    ctrl.num_disp_num_rst = 1;
                end
                end
            NUM_DISPLAY_SIGNED: begin
                if(i_misc_buffer_push_available) begin
                    vdc_fsm_next = IDLE;
                    ctrl.num_disp_sign_write = 1;
                    ctrl.num_disp_new_sign_mode = 1;
                end
                end
            NUM_DISPLAY_UNSIGNED: begin
                if(i_misc_buffer_push_available) begin
                    vdc_fsm_next = IDLE;
                    ctrl.num_disp_sign_write = 1;
                    ctrl.num_disp_new_sign_mode = 0;
                end
                end
            default: /*Get stuck forever lol*/;
        endcase
    end

    assign o_ctrl = ctrl;
    assign o_vdc_fsm_val = vdc_fsm;

endmodule : vdc_fsm
