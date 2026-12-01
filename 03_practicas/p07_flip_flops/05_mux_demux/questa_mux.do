configure wave -signalnamewidth 1
configure wave -timelineunits ns
add wave -divider MUX
add wave -radix binary /tb_mux_demux/i
add wave -radix binary /tb_mux_demux/sel
add wave /tb_mux_demux/y
add wave -divider DEMUX
add wave -radix binary /tb_mux_demux/yd
add wave {/tb_mux_demux/yd[3]}
add wave {/tb_mux_demux/yd[2]}
add wave {/tb_mux_demux/yd[1]}
add wave {/tb_mux_demux/yd[0]}
run 80 ns
wave zoom full
