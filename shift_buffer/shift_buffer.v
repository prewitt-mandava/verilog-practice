module shift_buffer(
    input clk,
    input en,
    input rst_n,
    input [7:0] x_in,
    output reg [7:0] tap0, tap1, tap2, tap3
);

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        tap0 <= 8'b00000000;
        tap1 <= 8'b00000000;
        tap2 <= 8'b00000000;
        tap3 <= 8'b00000000;
    end else begin
        if(en) begin
            tap0 <= x_in;
            tap1 <= tap0;
            tap2 <= tap1;
            tap3 <= tap2;
        end
    end
end

endmodule