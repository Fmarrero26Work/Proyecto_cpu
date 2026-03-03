module reg_file(
    input clk,
    input rst,
    input [4:0] read_in_reg1,
    input [4:0] read_in_reg2,
    input [4:0] write_reg,       
    input [31:0] write_data,
    input write_enable,
    output [31:0] read_ou_data1,
    output [31:0] read_ou_data2
);

    reg [31:0] registers [31:0];
    integer i;

    assign read_ou_data1 = (read_in_reg1 == 0) ? 32'b0 : registers[read_in_reg1];
    assign read_ou_data2 = (read_in_reg2 == 0) ? 32'b0 : registers[read_in_reg2];

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1)
                registers[i] <= 32'b0;            
        end else if (write_enable && write_reg != 0) begin
            registers[write_reg] <= write_data;
        end
    end
    
endmodule