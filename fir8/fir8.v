module fir8 #(parameter TAPS = 8,
    parameter BIT_WIDTH = 8
    )(
    input clk,
    input rst_n,
    input en,
    input signed [BIT_WIDTH-1:0] x_in,
    output signed [18:0] out
);
    integer i; integer j;
    reg signed [BIT_WIDTH-1:0] shift_reg [0:TAPS-1];
    reg signed [18:0] acc;
    wire signed [BIT_WIDTH-1:0] h[0:TAPS-1];

    assign h[0] = 8'sd16;
    assign h[1] = 8'sd16;
    assign h[2] = 8'sd16;
    assign h[3] = 8'sd16;
    assign h[4] = 8'sd16;
    assign h[5] = 8'sd16;
    assign h[6] = 8'sd16;
    assign h[7] = 8'sd16;


    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i<TAPS; i = i+1) begin
                shift_reg[i] <= 8'b0;
            end
        end else begin
            if (en) begin
                shift_reg[0] <= x_in;
                for (i = 1; i<TAPS; i = i+1) begin
                    shift_reg[i] <= shift_reg[i-1];
                end
            end
        end
    end

    always @(*) begin
        acc = 0;
        for (j = 0; j < TAPS; j = j+1) begin
            acc = acc + h[j] * shift_reg[j];
        end
    end

    assign out = acc;

endmodule