module char_display_unit (
    input  wire       i_clk,
    input  wire       i_clk_en,
    input  wire       i_sync_rst,

    input  wire       i_char_buffer_rst,
    input  wire       i_char_buffer_write,
    input  wire       i_char_disp_write,
    input  wire [7:0] i_wdata_buffer,

    output wire [7:0] o_char_display_vals [9:0]
    
);

    reg [3:0] char_buffer_ptr;
    reg [7:0] char_buffer [9:0];

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            char_buffer <= '{default:" "};
        end else if(i_clk_en) begin
            if(i_char_buffer_rst) begin
                char_buffer <= '{default:" "};
                char_buffer_ptr <= 0;
            end else if(i_char_buffer_write) begin
                char_buffer[char_buffer_ptr] <= bpu2char_ascii_lut_pckg::lut[i_wdata_buffer[4:0]];
                char_buffer_ptr <= (char_buffer_ptr == 9) ? 0 : (char_buffer_ptr + 1);
            end
        end
    end

    //Char display

    reg [7:0] char_display [9:0];

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            char_display <= '{default:" "};
        end else if(i_clk_en && i_char_disp_write) begin
            char_display <= char_buffer;
        end
    end

    assign o_char_display_vals = char_display;

endmodule : char_display_unit