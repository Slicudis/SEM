//This is the toplevel file I am using for quartus.
module toplevel (
    input  wire i_clk_50mhz,
    input  wire i_rst_button_n,
    input  wire i_rx,
    output wire o_tx
);

    //* === CLOCK SETUP ===

    wire clk; //80 MHz
    wire clk_en;

    reg initial_reset = 1'b1;
    wire sync_rst = (clk_en && initial_reset) || (clk_en && rst_button_buffer1 && rst_button_buffer2);

    always_ff @(posedge clk) begin
        if(clk_en) begin
            initial_reset <= 1'b0;
        end
    end

    pll1228khz pll1228khz (
        .inclk0 (i_clk_50mhz),
        .c0     (clk),
        .locked (clk_en)
    );

    //* === RST button SETUP ===

    reg rst_button_buffer1 = 0;
    reg rst_button_buffer2 = 0;


    always_ff @(posedge clk) begin
        rst_button_buffer1 <= !i_rst_button_n;
        rst_button_buffer2 <= rst_button_buffer1;
    end

    //* === SOC SETUP ===

    soc #(
        .BAUD_RATE (76800),
        .CLK_FREQ  (1228800)
    ) soc_instance (
        .i_clk      (clk),
        .i_clk_en   (clk_en),
        .i_sync_rst (sync_rst),
        .i_rx       (i_rx),
        .o_tx       (o_tx)
    );

endmodule : toplevel