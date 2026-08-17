import ctrl_pckg::ctrl_t;
module inst_decoder (
    input  wire [15:0] i_inst,
    input  wire [9:0]  i_pc,
    input  wire [7:0]  i_rf_src_a_data,
    input  wire [7:0]  i_rf_src_b_data,
    input  wire [1:0]  i_flags,
    input  wire [9:0]  i_cstack_top_data,
    output ctrl_t      o_ctrl
);

    wire [3:0] rf_a_addr = i_inst[11:8];
    wire [3:0] rf_b_addr = i_inst[7:4];
    wire [3:0] rf_c_addr = i_inst[3:0];

    ctrl_t ctrl;

    always_comb begin
        ctrl = '0;
        case(i_inst[15:12])
            ctrl_pckg::NOP: ctrl = '0;
            ctrl_pckg::HLT: begin
                ctrl.pc_jmp = 1'b1;
                ctrl.brh_tgt = i_pc;
                end
            ctrl_pckg::ADD: begin
                ctrl.wb_en = 1'b1;
                ctrl.wb_sel = ctrl_pckg::WB_SEL_ALU;
                ctrl.wb_dest = rf_c_addr;
                ctrl.alu_func = ctrl_pckg::ALU_ADD;
                ctrl.alu_src1 = i_rf_src_a_data;
                ctrl.alu_src2 = i_rf_src_b_data;
                ctrl.set_flags = 1'b1;
                end
            ctrl_pckg::SUB: begin
                ctrl.wb_en = 1'b1;
                ctrl.wb_sel = ctrl_pckg::WB_SEL_ALU;
                ctrl.wb_dest = rf_c_addr;
                ctrl.alu_func = ctrl_pckg::ALU_SUB;
                ctrl.alu_src1 = i_rf_src_a_data;
                ctrl.alu_src2 = i_rf_src_b_data;
                ctrl.set_flags = 1'b1;
                end
            ctrl_pckg::NOR: begin
                ctrl.wb_en = 1'b1;
                ctrl.wb_sel = ctrl_pckg::WB_SEL_ALU;
                ctrl.wb_dest = rf_c_addr;
                ctrl.alu_func = ctrl_pckg::ALU_NOR;
                ctrl.alu_src1 = i_rf_src_a_data;
                ctrl.alu_src2 = i_rf_src_b_data;
                ctrl.set_flags = 1'b1;
                end
            ctrl_pckg::AND: begin
                ctrl.wb_en = 1'b1;
                ctrl.wb_sel = ctrl_pckg::WB_SEL_ALU;
                ctrl.wb_dest = rf_c_addr;
                ctrl.alu_func = ctrl_pckg::ALU_AND;
                ctrl.alu_src1 = i_rf_src_a_data;
                ctrl.alu_src2 = i_rf_src_b_data;
                ctrl.set_flags = 1'b1;
                end
            ctrl_pckg::XOR: begin
                ctrl.wb_en = 1'b1;
                ctrl.wb_sel = ctrl_pckg::WB_SEL_ALU;
                ctrl.wb_dest = rf_c_addr;
                ctrl.alu_func = ctrl_pckg::ALU_XOR;
                ctrl.alu_src1 = i_rf_src_a_data;
                ctrl.alu_src2 = i_rf_src_b_data;
                ctrl.set_flags = 1'b1;
                end
            ctrl_pckg::RSH: begin
                ctrl.wb_en = 1'b1;
                ctrl.wb_sel = ctrl_pckg::WB_SEL_ALU;
                ctrl.wb_dest = rf_c_addr;
                ctrl.alu_func = ctrl_pckg::ALU_RSH;
                ctrl.alu_src1 = i_rf_src_a_data;
                ctrl.alu_src2 = i_rf_src_b_data;
                end
            ctrl_pckg::LDI: begin
                ctrl.wb_en = 1'b1;
                ctrl.wb_sel = ctrl_pckg::WB_SEL_ALU;
                ctrl.wb_dest = rf_a_addr;
                ctrl.alu_func = ctrl_pckg::ALU_MVB;
                ctrl.alu_src1 = i_rf_src_a_data;
                ctrl.alu_src2 = i_inst[7:0];
                end
            ctrl_pckg::ADI: begin
                ctrl.wb_en = 1'b1;
                ctrl.wb_sel = ctrl_pckg::WB_SEL_ALU;
                ctrl.wb_dest = rf_a_addr;
                ctrl.alu_func = ctrl_pckg::ALU_ADD;
                ctrl.alu_src1 = i_rf_src_a_data;
                ctrl.alu_src2 = i_inst[7:0];
                ctrl.set_flags = 1'b1;
                end
            ctrl_pckg::JMP: begin
                ctrl.pc_jmp = 1'b1;
                ctrl.brh_tgt = i_inst[9:0];
                end
            ctrl_pckg::BRH: begin
                ctrl.pc_jmp = i_flags[i_inst[11]] ^^ i_inst[10];
                ctrl.brh_tgt = i_inst[9:0];
                end
            ctrl_pckg::CAL: begin
                ctrl.pc_jmp = 1'b1;
                ctrl.cstack_en = 1'b1;
                ctrl.cstack_mode = ctrl_pckg::CSTACK_PSH;
                ctrl.brh_tgt = i_inst[9:0];
                end
            ctrl_pckg::RET: begin
                ctrl.pc_jmp = 1'b1;
                ctrl.cstack_en = 1'b1;
                ctrl.cstack_mode = ctrl_pckg::CSTACK_POP;
                ctrl.brh_tgt = i_cstack_top_data;
                end
            ctrl_pckg::LOD: begin
                ctrl.wb_en = 1'b1;
                ctrl.wb_sel = ctrl_pckg::WB_SEL_MEM;
                ctrl.wb_dest = rf_b_addr;
                ctrl.alu_func = ctrl_pckg::ALU_ADD;
                ctrl.alu_src1 = i_rf_src_a_data;
                ctrl.alu_src2 = {{4{i_inst[3]}}, i_inst[3:0]};
                ctrl.mem_req = 1'b1;
                ctrl.mem_rw = 1'b0;
                end
            ctrl_pckg::STR: begin
                ctrl.alu_func = ctrl_pckg::ALU_ADD;
                ctrl.alu_src1 = i_rf_src_a_data;
                ctrl.alu_src2 = {{4{i_inst[3]}}, i_inst[3:0]};
                ctrl.mem_req = 1'b1;
                ctrl.mem_rw = 1'b1;
                end
            default: /**/;
        endcase
    end

    assign o_ctrl = ctrl;

endmodule : inst_decoder
