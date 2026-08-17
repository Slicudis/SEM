module backend #(
    parameter bit DEBUG_MODE = 0
)(
    input  wire        i_clk,
    input  wire        i_clk_en,
    input  wire        i_sync_rst,
    
    input  wire [9:0]  i_pc,
    input  wire [15:0] i_inst,
    
    output wire        o_data_req,
    output wire        o_data_rw,
    output wire [7:0]  o_data_addr,
    output wire [7:0]  o_data,

    output wire        o_pc_write_en,
    output wire [9:0]  o_pc_write_data,

    input  wire [7:0]  i_data
);
    //(I had to declare things here because otherwise Verilator fucking complains)
    //Writeback stage structures

    ctrl_pckg::wb_buffer_t wb_buffer;

    wire wb_sel_mem = (wb_buffer.wb_sel == ctrl_pckg::WB_SEL_MEM);
    wire [7:0] wb_data = wb_sel_mem ? i_data : wb_buffer.alu_result;

    //Execute stage structures

    wire [3:0] rf_a_addr = i_inst[11:8];
    wire [3:0] rf_b_addr = i_inst[7:4];

    reg [7:0]  regfile [15:0];

    wire       forward_a_valid = (wb_buffer.wb_en && (wb_buffer.wb_dest == rf_a_addr));
    wire [7:0] forwarded_a     = forward_a_valid ? wb_data : regfile[rf_a_addr];
    wire [7:0] rf_src_a_data   = (rf_a_addr == 4'h0) ? 8'h0 : forwarded_a;

    wire       forward_b_valid = (wb_buffer.wb_en && (wb_buffer.wb_dest == rf_b_addr));
    wire [7:0] forwarded_b     = forward_b_valid ? wb_data : regfile[rf_b_addr];
    wire [7:0] rf_src_b_data   = (rf_b_addr == 4'h0) ? 8'h0 : forwarded_b;

    wire [9:0] cstack_top_data;

    wire [1:0] flags;

    //Instruction decode logic

    ctrl_pckg::ctrl_t ctrl; //Control lines and stuff
    inst_decoder inst_decoder (
        .i_inst            (i_inst),
        .i_pc              (i_pc),
        .i_rf_src_a_data   (rf_src_a_data),
        .i_rf_src_b_data   (rf_src_b_data),
        .i_flags           (flags),
        .i_cstack_top_data (cstack_top_data),
        .o_ctrl            (ctrl)
    );

    //ALU & Flags

    wire [7:0] alu_result;

    alu_and_flags alu_and_flags (
        .i_clk       (i_clk),
        .i_clk_en    (i_clk_en),
        .i_src1      (ctrl.alu_src1),
        .i_src2      (ctrl.alu_src2),
        .i_func      (ctrl.alu_func),
        .o_result    (alu_result),
        .i_set_flags (ctrl.set_flags),
        .o_flags     (flags)
    );

    //Call stack

    cstack cstack (
        .i_clk             (i_clk),
        .i_clk_en          (i_clk_en),
        .i_sync_rst        (i_sync_rst),
        .i_en              (ctrl.cstack_en),
        .i_mode            (ctrl.cstack_mode),
        .i_pc              (i_pc),
        .o_cstack_top_data (cstack_top_data)
    );

    //Writeback

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            wb_buffer.wb_en <= 1'b0;
        end else if(i_clk_en) begin
            wb_buffer.wb_en <= ctrl.wb_en;
            wb_buffer.wb_sel <= ctrl.wb_sel;
            wb_buffer.wb_dest <= ctrl.wb_dest;
            wb_buffer.alu_result <= alu_result;
            wb_buffer.debug_commit_pc <= i_pc;
        end
    end

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            regfile <= '{default:8'h0};
        end else if(i_clk_en && wb_buffer.wb_en) begin
            regfile[wb_buffer.wb_dest] <= wb_data;
        end
    end

    //Memory and jump ports

    assign o_data_req = ctrl.mem_req;
    assign o_data_rw = ctrl.mem_rw;
    assign o_data_addr = alu_result;
    assign o_data = rf_src_b_data;

    assign o_pc_write_en = ctrl.pc_jmp && !i_sync_rst;
    assign o_pc_write_data = ctrl.brh_tgt;

endmodule : backend
