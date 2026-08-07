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

    //Writeback stage structures

    ctrl_pckg::wb_buffer_t wb_buffer;

    wire wb_sel_mem = (wb_buffer.wb_sel == ctrl_pckg::WB_SEL_MEM);
    wire [7:0] wb_data = wb_sel_mem ? i_data : wb_buffer.alu_result;

    //Execute stage structures

    wire [3:0] rf_a_addr = i_inst[11:8];
    wire [3:0] rf_b_addr = i_inst[7:4];
    wire [3:0] rf_c_addr = i_inst[3:0];

    reg [7:0] regfile [15:0];

    wire       forward_a_valid = (wb_buffer.wb_en && (wb_buffer.wb_dest == rf_a_addr));
    wire [7:0] forwarded_a     = forward_a_valid ? wb_data : regfile[rf_a_addr];
    wire [7:0] rf_src_a_data   = (rf_a_addr == 4'h0) ? 8'h0 : forwarded_a;

    wire       forward_b_valid = (wb_buffer.wb_en && (wb_buffer.wb_dest == rf_b_addr));
    wire [7:0] forwarded_b     = forward_b_valid ? wb_data : regfile[rf_b_addr];
    wire [7:0] rf_src_b_data   = (rf_b_addr == 4'h0) ? 8'h0 : forwarded_b;

    reg [3:0] cstack_ptr;
    reg [9:0] cstack [15:0];

    reg [1:0] flags;
    
    ctrl_pckg::ctrl_t ctrl; //Decoded instruction

    //Instruction decode logic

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
                ctrl.alu_src1 = rf_src_a_data;
                ctrl.alu_src2 = rf_src_b_data;
                ctrl.set_flags = 1'b1;
                end
            ctrl_pckg::SUB: begin
                ctrl.wb_en = 1'b1;
                ctrl.wb_sel = ctrl_pckg::WB_SEL_ALU;
                ctrl.wb_dest = rf_c_addr;
                ctrl.alu_func = ctrl_pckg::ALU_SUB;
                ctrl.alu_src1 = rf_src_a_data;
                ctrl.alu_src2 = rf_src_b_data;
                ctrl.set_flags = 1'b1;
                end
            ctrl_pckg::NOR: begin
                ctrl.wb_en = 1'b1;
                ctrl.wb_sel = ctrl_pckg::WB_SEL_ALU;
                ctrl.wb_dest = rf_c_addr;
                ctrl.alu_func = ctrl_pckg::ALU_NOR;
                ctrl.alu_src1 = rf_src_a_data;
                ctrl.alu_src2 = rf_src_b_data;
                ctrl.set_flags = 1'b1;
                end
            ctrl_pckg::AND: begin
                ctrl.wb_en = 1'b1;
                ctrl.wb_sel = ctrl_pckg::WB_SEL_ALU;
                ctrl.wb_dest = rf_c_addr;
                ctrl.alu_func = ctrl_pckg::ALU_AND;
                ctrl.alu_src1 = rf_src_a_data;
                ctrl.alu_src2 = rf_src_b_data;
                ctrl.set_flags = 1'b1;
                end
            ctrl_pckg::XOR: begin
                ctrl.wb_en = 1'b1;
                ctrl.wb_sel = ctrl_pckg::WB_SEL_ALU;
                ctrl.wb_dest = rf_c_addr;
                ctrl.alu_func = ctrl_pckg::ALU_XOR;
                ctrl.alu_src1 = rf_src_a_data;
                ctrl.alu_src2 = rf_src_b_data;
                ctrl.set_flags = 1'b1;
                end
            ctrl_pckg::RSH: begin
                ctrl.wb_en = 1'b1;
                ctrl.wb_sel = ctrl_pckg::WB_SEL_ALU;
                ctrl.wb_dest = rf_c_addr;
                ctrl.alu_func = ctrl_pckg::ALU_RSH;
                ctrl.alu_src1 = rf_src_a_data;
                ctrl.alu_src2 = rf_src_b_data;
                end
            ctrl_pckg::LDI: begin
                ctrl.wb_en = 1'b1;
                ctrl.wb_sel = ctrl_pckg::WB_SEL_ALU;
                ctrl.wb_dest = rf_a_addr;
                ctrl.alu_func = ctrl_pckg::ALU_MVB;
                ctrl.alu_src1 = rf_src_a_data;
                ctrl.alu_src2 = i_inst[7:0];
                end
            ctrl_pckg::ADI: begin
                ctrl.wb_en = 1'b1;
                ctrl.wb_sel = ctrl_pckg::WB_SEL_ALU;
                ctrl.wb_dest = rf_a_addr;
                ctrl.alu_func = ctrl_pckg::ALU_ADD;
                ctrl.alu_src1 = rf_src_a_data;
                ctrl.alu_src2 = i_inst[7:0];
                ctrl.set_flags = 1'b1;
                end
            ctrl_pckg::JMP: begin
                ctrl.pc_jmp = 1'b1;
                ctrl.brh_tgt = i_inst[9:0];
                end
            ctrl_pckg::BRH: begin
                ctrl.pc_jmp = flags[i_inst[11]] ^^ i_inst[10];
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
                ctrl.brh_tgt = cstack[cstack_ptr];
                end
            ctrl_pckg::LOD: begin
                ctrl.wb_en = 1'b1;
                ctrl.wb_sel = ctrl_pckg::WB_SEL_MEM;
                ctrl.wb_dest = rf_b_addr;
                ctrl.alu_func = ctrl_pckg::ALU_ADD;
                ctrl.alu_src1 = rf_src_a_data;
                ctrl.alu_src2 = {{4{i_inst[3]}}, i_inst[3:0]};
                ctrl.mem_req = 1'b1;
                ctrl.mem_rw = 1'b0;
                end
            ctrl_pckg::STR: begin
                ctrl.alu_func = ctrl_pckg::ALU_ADD;
                ctrl.alu_src1 = rf_src_a_data;
                ctrl.alu_src2 = {{4{i_inst[3]}}, i_inst[3:0]};
                ctrl.mem_req = 1'b1;
                ctrl.mem_rw = 1'b1;
                end
            default: /**/;
        endcase
        if(i_sync_rst) ctrl = '0;
    end

    //ALU & Flags

    wire [7:0] alu_src1 = ctrl.alu_src1;
    wire [7:0] alu_src2 = ctrl.alu_src2;

    logic       alu_carry;
    logic [7:0] alu_result;
    always_comb begin
        case(ctrl.alu_func)
            ctrl_pckg::ALU_ADD: {alu_carry, alu_result} = {1'b0, alu_src1} + {1'b0, alu_src2};
            ctrl_pckg::ALU_SUB: {alu_carry, alu_result} = {1'b0, alu_src1} + {1'b0, ~alu_src2} + 1;
            ctrl_pckg::ALU_NOR: {alu_carry, alu_result} = {1'b0, ~(alu_src1 | alu_src2)};
            ctrl_pckg::ALU_AND: {alu_carry, alu_result} = {1'b0, alu_src1 & alu_src2};
            ctrl_pckg::ALU_XOR: {alu_carry, alu_result} = {1'b0, alu_src1 ^ alu_src2};
            ctrl_pckg::ALU_RSH: {alu_carry, alu_result} = {1'b0, alu_src1 >> 1};
            ctrl_pckg::ALU_MVB: {alu_carry, alu_result} = {1'b0, alu_src2};
            default: {alu_carry, alu_result} = 'x;
        endcase
    end

    wire alu_zero = ~(|alu_result);

    always_ff @(posedge i_clk) begin
        if(i_clk_en && ctrl.set_flags) begin
            flags <= {alu_carry, alu_zero};
        end
    end

    //Call stack

    always_ff @(posedge i_clk) begin
        if(i_sync_rst) begin
            cstack <= '{default:0};
        end
        if(i_clk_en && ctrl.cstack_en) begin
            if(ctrl.cstack_mode == ctrl_pckg::CSTACK_POP) begin
                cstack_ptr <= cstack_ptr - 1;
            end else begin
                cstack_ptr <= cstack_ptr + 1;
                cstack[cstack_ptr + 1] <= i_pc + 1;
            end
        end
    end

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
