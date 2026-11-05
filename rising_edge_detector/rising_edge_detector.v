module rising_edge_detector (
    input clk,
    input rst,
    input in,
    output pulse
);
    reg tap0, tap1;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            tap0 <= 1'b0;
            tap1 <= 1'b0;
        end else begin 
            tap0 <= in;
            tap1 <= tap0;
        end
    end

    assign pulse = ~tap1 & tap0;
endmodule