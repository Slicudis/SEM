module cstack (
    input  wire       i_clk,
    input  wire       i_clk_en,
    input  wire       i_sync_rst,

    input  wire       i_en,
    input  wire       i_mode,
    input  wire [9:0] i_pc,

    output wire [9:0] o_cstack_top_data
    
);
    reg [3:0] cstack_ptr;
    reg [9:0] cstack [15:0];

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            cstack <= '{default:0};
        end
        if(i_clk_en && i_en) begin
            if(i_mode == ctrl_pckg::CSTACK_POP) begin
                cstack_ptr <= cstack_ptr - 1;
            end else begin
                cstack_ptr <= cstack_ptr + 1;
                cstack[cstack_ptr + 1] <= i_pc + 1;
            end
        end
    end

    assign o_cstack_top_data = cstack[cstack_ptr];

endmodule : cstack
