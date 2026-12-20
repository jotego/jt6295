bind jt6295_ctrl jt6295_ctrl_properties u_properties(.*);

module jt6295_ctrl_properties(
    input clk, rst, wrom, rom_ok, pull, cmd, negedge_wrn,
    input [6:0] phrase,
    input [2:0] st,
    input [3:0] start, ack, att, ch, new_att,
    input [7:0] rom_data,
    input [9:0] rom_addr,
    input [17:0] start_addr, stop_addr
);

reg valid = 0;
reg [39:0] bytes;
reg [6:0] request;
wire launch = st==7 && pull && start==0 && ack==0;
reg [3:0] channels, gain;
wire accept = !wrom && rom_ok;

always @(posedge clk) begin
    valid <= 1;
    if(!valid) assume(rst);
    if(cmd && negedge_wrn) request <= phrase;
    if(launch) begin
        channels <= ch;
        gain <= new_att;
    end
    if(st>=1 && st<=5 && accept) bytes <= {bytes[31:0],rom_data};
    if(valid && !$past(rst)) begin
        if($past(launch)) begin
            assert(st==0 && rom_addr=={$past(request),3'b0});
        end
        if(st>=1 && st<=6) assert(rom_addr[2:0]==st-1'b1);
        if($past(st)!=7) begin
            if($past(accept)) assert(st==$past(st)+1'b1);
            assert(rom_addr[9:3]==$past(rom_addr[9:3]));
            if(!$past(accept)) begin
                assert(st==$past(st));
                assert(rom_addr==$past(rom_addr));
            end
        end
        if($past(st==6 && accept)) begin
            assert(start==channels && att==gain);
            assert(start_addr==bytes[33:16]);
            assert(stop_addr=={bytes[9:0],$past(rom_data)});
            cover(start!=0 && stop_addr>start_addr);
        end else begin
            assert({start_addr,stop_addr,att}==$past({start_addr,stop_addr,att}));
            assert(start==($past(start) & ~$past(ack)));
        end
        cover(st==7 && pull && start!=0);
        cover(st==6 && !rom_ok && channels!=0);
    end
end

endmodule
