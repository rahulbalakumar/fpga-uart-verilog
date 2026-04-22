module seg7_decoder(
    input wire [3:0] digit,
    output reg [6:0] seg
);

always @(*) begin
    case(digit)
    4'd0: seg = 7'b0111111;
    4'd1: seg = 7'b0000110;
    4'd2: seg = 7'b1011011;
    4'd3: seg = 7'b1001111;
    4'd4: seg = 7'b1100110;
    4'd5: seg = 7'b1101101;
    4'd6: seg = 7'b1111101;
    4'd7: seg = 7'b1000111;
    4'd8: seg = 7'b1111111;
    4'd9: seg = 7'b1101111;
    4'd10: seg = 7'b1110111;
    4'd11: seg = 7'b1111100;
    4'd12: seg = 7'b0111001;
    4'd13: seg = 7'b1011110;
    4'd14: seg = 7'b1111011;
    4'd15: seg = 7'b1110001;

    default: seg = 7'b0000000;
    endcase
end
endmodule