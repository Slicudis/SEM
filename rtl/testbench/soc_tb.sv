`include "bcd_lut_pckg.sv"
`include "vdc_ctrl_pckg.sv"

`include "bpu2char_ascii_lut_pckg.sv"
`include "ctrl_pckg.sv"

module soc_tb (
    input wire clk,
    input wire clk_en,
    input wire sync_rst
);

    reg i_clk = 0;
    always_ff @(edge clk) begin
        i_clk <= !i_clk; 
    end

    reg i_clk_en = 0;
    always_ff @(posedge i_clk) begin
        i_clk_en <= clk_en;
        cycle <= cycle + 1;
    end

    wire i_rx = 1;
    wire o_tx;

    int cycle = 0;

    initial begin
        $write("%c[2J%c[H", 8'h1B, 8'h1B); // ESC[2J ESC[H : clear screen, home cursor
    end

    soc #(
        .CLK_FREQ   (1024),
        .BAUD_RATE  (1024/8)
    ) soc (
        .i_clk      (i_clk),
        .i_clk_en   (i_clk_en),
        .i_sync_rst (sync_rst),
        .i_rx       (i_rx),
        .o_tx       (o_tx)
    );

endmodule : soc_tb
