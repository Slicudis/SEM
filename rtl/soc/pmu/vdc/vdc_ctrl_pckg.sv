package vdc_ctrl_pckg;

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

    typedef struct packed {
        logic wdata_buffer_trigger;
        logic x_set;
        logic y_set;
        logic vram_buffer_rst;
        logic vram_buffer_write;
        logic vram_buffer_input;
        logic vram_buffer_buffer_trigger;
        logic vram_write;
        logic char_buffer_rst;
        logic char_buffer_write;
        logic char_disp_write;
        logic num_disp_num_write;
        logic num_disp_num_rst;
        logic num_disp_sign_write;
        logic num_disp_new_sign_mode;
    } vdc_ctrl_t;

endpackage : vdc_ctrl_pckg
