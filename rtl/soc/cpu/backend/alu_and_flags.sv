module alu_and_flags (
    input  wire       i_clk,
    input  wire       i_clk_en,

    input  wire [7:0] i_src1,
    input  wire [7:0] i_src2,
    input  wire [2:0] i_func,

    output wire [7:0] o_result,

    input  wire       i_set_flags,
    output wire [1:0] o_flags
);

    wire sub_mode = (i_func == ctrl_pckg::ALU_SUB);
    wire [8:0]  add_sub_result = {1'b0, i_src1} + {1'b0, i_src2 ^ {8{sub_mode}}} + {7'b0, sub_mode}; 

    logic       carry;
    logic [7:0] result;
    always_comb begin
        case(i_func)
            ctrl_pckg::ALU_ADD: {carry, result} = add_sub_result;
            ctrl_pckg::ALU_SUB: {carry, result} = add_sub_result;
            ctrl_pckg::ALU_NOR: {carry, result} = {1'b0, ~(i_src1 | i_src2)};
            ctrl_pckg::ALU_AND: {carry, result} = {1'b0, i_src1 & i_src2};
            ctrl_pckg::ALU_XOR: {carry, result} = {1'b0, i_src1 ^ i_src2};
            ctrl_pckg::ALU_RSH: {carry, result} = {1'b0, i_src1 >> 1};
            ctrl_pckg::ALU_MVB: {carry, result} = {1'b0, i_src2};
            default:            {carry, result}     = 'x;
        endcase
    end

    reg [1:0] flags;
    always_ff @(posedge i_clk) begin
        if(i_clk_en && i_set_flags) begin
            flags <= {carry, ~(|result)};
        end
    end

    assign o_result = result;
    assign o_flags = flags;


endmodule : alu_and_flags