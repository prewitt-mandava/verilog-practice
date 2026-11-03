module parameterized_counter #(parameter WIDTH = 27, parameter MAX = 99999999) (
    input wire clk,
    input rst,
    input en,
    output [WIDTH-1:0] count,
    output tc
); 
    reg [WIDTH-1:0] c; 

    assign tc = (c == MAX) & en;

    always @ (posedge clk or posedge rst) begin 
        if (rst) begin
            c <= {WIDTH{1'b0}};
        end else begin
            if (en & ~tc) begin
                c <= c + 1;
            end 
            else if (en & tc) begin
                c <= 0;
            end else begin 
                c <= c;
            end
        end
    end
    assign count = c;
endmodule