module num_display (
    input  wire       i_clk,
    input  wire       i_clk_en,
    input  wire       i_sync_rst,

    input  wire       i_num_write,
    input  wire       i_num_rst,
    input  wire       i_sign_write,
    input  wire       i_new_sign_mode,
    input  wire [7:0] i_wdata_buffer,

    output wire [7:0] o_num_display_vals [3:0]

);

    wire [7:0] bcd_lut_idx = (num_disp_val[7] && signed_mode) ? -num_disp_val : num_disp_val;
    wire [11:0] bcd_num_disp_input = bcd_lut_pckg::BCD_LUT[bcd_lut_idx];

    //wire num_disp_num_write = ctrl.num_disp_num_write;
    //wire num_disp_num_rst = ctrl.num_disp_num_rst;
    //wire num_disp_sign_write = ctrl.num_disp_num_rst;
    //wire num_disp_new_sign_mode = ctrl.num_disp_new_sign_mode;

    reg [7:0] num_disp_val;
    reg [7:0] num_display [3:0];
    reg signed_mode;

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            num_disp_val <= 0;
        end else if(i_clk_en) begin
            if(i_num_rst) begin
                num_disp_val <= 0;
            end else if(i_num_write) begin
                num_disp_val <= i_wdata_buffer;
            end
            if(i_sign_write) begin
                signed_mode <= i_new_sign_mode;
            end
        end
    end

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            num_display <= '{"0", "0", "0", " "};
        end else if(i_clk_en) begin
            if(i_num_rst) begin
                num_display <= '{"0", "0", "0", " "};
            end else begin
                num_display[0] <= num_disp_val[7] ? "-" : "+";
                num_display[1] <= {4'h3, bcd_num_disp_input[11:8]};
                num_display[2] <= {4'h3, bcd_num_disp_input[7:4]};
                num_display[3] <= {4'h3, bcd_num_disp_input[3:0]};
            end
        end
    end

    assign o_num_display_vals = num_display;

endmodule : num_display
