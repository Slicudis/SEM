module cpu #(
    parameter     INPUT_CLK_FREQ = 100000000,
    parameter     CPU_CLOCK_FREQ = 5000000,
    parameter bit DEBUG_MODE = 0
)(
    input wire        i_clk,
    input wire        i_clk_en,
    input wire        i_sync_rst,

    output wire       o_inst_req,
    output wire [9:0] o_inst_addr,

    input wire [15:0] i_inst,

    output wire       o_data_req,
    output wire       o_data_rw,
    output wire [7:0] o_data_addr,
    output wire [7:0] o_data,
    
    input  wire [7:0] i_data

);
    // === CLK DIVIDER ===
    

    // === FRONTEND (FETCH) ===

    wire pc_write_en;
    wire [9:0] pc_write_data;

    reg [9:0] pc;

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            pc <= 10'b1111111111;
        end else if(i_clk_en) begin
            pc <= pc_write_en ? pc_write_data : (pc + 1);
        end
    end

    assign o_inst_req = i_clk_en;
    assign o_inst_addr = pc_write_en ? pc_write_data : (pc + 1);

    // === Backend (EXE + WB) ===

    wire data_req;
    wire data_rw;

    backend backend (
        .i_clk           (i_clk),
        .i_clk_en        (i_clk_en),
        .i_sync_rst      (i_sync_rst),
        .i_pc            (pc),
        .i_inst          (i_inst),
        .o_data_req      (data_req),
        .o_data_rw       (data_rw),
        .o_data_addr     (o_data_addr),
        .o_data          (o_data),
        .o_pc_write_en   (pc_write_en),
        .o_pc_write_data (pc_write_data),
        .i_data          (i_data)
    );

    assign o_data_req = data_req && i_clk_en;
    assign o_data_rw = data_rw && i_clk_en;

    generate
        if(DEBUG_MODE) begin
            always @(posedge i_clk) begin
                if(i_clk_en && (i_inst[15:12] == 1)) begin
                    $write("halted");
                    $finish();
                end
            end
        end
    endgenerate
    

endmodule : cpu
