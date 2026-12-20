bind jt6295_adpcm jt6295_adpcm_properties u_properties(.*);

module jt6295_adpcm_properties(
    input clk, rst, en_V, sign_V,
    input [5:0] delta_idx_I,
    input [11:0] qn_V,
    input signed [11:0] snd_out, snd_V
);

wire signed [14:0] sample = {{3{snd_out[11]}},snd_out};
wire signed [14:0] magnitude = {3'b0,qn_V};
wire signed [14:0] sum = sign_V ? sample-magnitude : sample+magnitude;
reg valid = 0;

always @(posedge clk) begin
    valid <= 1;
    if(!valid) assume(rst);
    if(valid && !rst) begin
        assert(delta_idx_I<=48);
        if(!en_V) assert(snd_V==0);
        else if(sum>2047) assert(snd_V==2047);
        else if(sum< -2048) assert(snd_V== -2048);
        else assert(snd_V==sum);
        cover(en_V && sum>4095);
        cover(en_V && sum< -4096);
    end
end

endmodule
