set_message -limit 20 
sxclDesign design /home/krita/Desktop/digital_flow_2026/lab5/run/voltus.dynamic/out/dynamic_power
design rUseSfeDefParser  1
design rSuppressStdout  1
design calLef /home/krita/Desktop/digital_flow_2026/lab5/run/voltus.dynamic/out/dynamic_power/voltus_dummy.lef
design calDef voltus_dummy.def
sxclPowerMeter ChipPwr design
create_result_json -dir {/home/krita/Desktop/digital_flow_2026/lab5/run/voltus.dynamic/out/dynamic_power}