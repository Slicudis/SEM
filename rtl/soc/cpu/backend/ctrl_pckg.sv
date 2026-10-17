package ctrl_pckg;

    typedef enum logic [3:0] {
        NOP=4'h0,
        HLT=4'h1,
        ADD=4'h2,
        SUB=4'h3,
        NOR=4'h4,
        AND=4'h5,
        XOR=4'h6,
        RSH=4'h7,
        LDI=4'h8,
        ADI=4'h9,
        JMP=4'ha,
        BRH=4'hb,
        CAL=4'hc,
        RET=4'hd,
        LOD=4'he,
        STR=4'hf
    } opcode_t;

    typedef enum logic [2:0] {
        ALU_ADD=3'h0,
        ALU_SUB=3'h1,
        ALU_NOR=3'h2,
        ALU_AND=3'h3,
        ALU_XOR=3'h4,
        ALU_RSH=3'h5,
        ALU_MVB=3'h6
    } alu_func_t;

    typedef enum logic {
        WB_SEL_ALU=1'b0,
        WB_SEL_MEM=1'b1
    } wb_sel_t;

    typedef enum logic {
        CSTACK_PSH=1'b0,
        CSTACK_POP=1'b1
    } cstack_mode_t;

    typedef struct packed {
        logic         wb_en;
        wb_sel_t      wb_sel; 
        logic [3:0]   wb_dest;
        alu_func_t    alu_func;
        logic [7:0]   alu_src1;
        logic [7:0]   alu_src2;
        logic         set_flags;
        logic         pc_jmp;
        logic [9:0]   brh_tgt;
        logic         cstack_en;
        cstack_mode_t cstack_mode;
        logic         mem_req;
        logic         mem_rw;
    } ctrl_t;

    typedef struct packed {
        reg        wb_en;
        wb_sel_t   wb_sel;
        reg [3:0]  wb_dest;
        reg [7:0]  alu_result;
        reg [9:0]  debug_commit_pc;
    } wb_buffer_t;

endpackage : ctrl_pckg
