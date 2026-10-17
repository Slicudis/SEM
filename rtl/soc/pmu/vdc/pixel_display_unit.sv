module pixel_display_unit (
    input  wire              i_clk,
    input  wire              i_clk_en,
    input  wire              i_sync_rst,

    input  wire              i_x_set,
    input  wire              i_y_set,
    input  wire              i_vram_buffer_rst,
    input  wire              i_vram_buffer_write,
    input  wire              i_vram_buffer_input,
    input  wire              i_vram_buffer_buffer_trigger,
    input  wire              i_vram_write,
    input  wire [7:0]        i_wdata_buffer,

    output wire [31:0][31:0] o_vram_vals,
    output wire              o_vram_buffer_buffer

);

    reg [4:0] u_vram_buffer_x;
    reg [4:0] u_vram_buffer_y;

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            u_vram_buffer_x <= 0;
            u_vram_buffer_y <= 0;
        end else if(i_clk_en) begin
            if(i_x_set) u_vram_buffer_x <= i_wdata_buffer[4:0];
            if(i_y_set) u_vram_buffer_y <= i_wdata_buffer[4:0];
        end
    end

    //User VRAM buffer   

    reg [31:0][31:0] vram_buffer;

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            vram_buffer <= '{default: 0};
        end else if(i_clk_en) begin
            if(i_vram_buffer_rst) begin
                vram_buffer <= '{default: 0};
            end else if(i_vram_buffer_write) begin
                vram_buffer[u_vram_buffer_x][u_vram_buffer_y] <= i_vram_buffer_input;
            end
        end
    end

    reg vram_buffer_buffer;

    always_ff @(posedge i_clk) begin
        if(i_clk_en && i_vram_buffer_buffer_trigger) begin
            vram_buffer_buffer <= vram_buffer[u_vram_buffer_x][u_vram_buffer_y];
        end
    end

    //VRAM

    reg [31:0][31:0] vram;

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            vram <= '{default:0};
        end else if(i_clk_en && i_vram_write) begin
            vram <= vram_buffer;
        end
    end

    assign o_vram_vals = vram;
    assign o_vram_buffer_buffer = vram_buffer_buffer;

endmodule : pixel_display_unit
