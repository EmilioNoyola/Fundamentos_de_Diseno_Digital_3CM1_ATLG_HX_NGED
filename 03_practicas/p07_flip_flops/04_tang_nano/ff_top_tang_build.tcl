set_device GW1NR-LV9QN88PC6/I5 -device_version C
add_file ../01_quartus/sr_ffp.v
add_file ../01_quartus/d_ffp.v
add_file ../01_quartus/t_ffp.v
add_file ../01_quartus/jk_ffn.v
add_file ff_top_tang.v
add_file ff_top_tang.cst
set_option -top_module ff_top_tang
set_option -output_base_name ff_top_tang
set_option -verilog_std v2001
run all
