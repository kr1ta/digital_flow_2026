# processing_unit floorplan for NanGate45, Innovus Stylus Common UI.
# Run in a fresh Innovus session with the lab5 Makefile environment.
# This file imports the design itself. In the implementation flow, source it
# IN PLACE OF the original source/init/read_floorplan/global_net block.
# After sourcing, continue with user_preplace, user_place, CTS and routing.

foreach pu_ng45_required {FLOW_DIR ENV_DESIGN ENV_DESIGN_DIR ENV_LEF_FILES} {
    if {![info exists ::env($pu_ng45_required)] || $::env($pu_ng45_required) eq ""} {
        error "Missing Makefile setting: $pu_ng45_required"
    }
}
if {$::env(ENV_DESIGN) ne "processing_unit"} {
    error "This floorplan is for processing_unit; check ENV_DESIGN."
}
if {[string match -nocase *sg13g2* $::env(ENV_LEF_FILES)]} {
    error "Select the NanGate45 LEFs in ENV_LEF_FILES before running this file."
}

# 1. Procedures, new NanGate45 netlist, timing setup and power connections.
source $::env(FLOW_DIR)/steps.innovus.tcl
user_init_design
global_net

# 2. Original nominal die size and core margins, using the NanGate45 site.
# match_to_site allows Innovus to align the floorplan to legal site dimensions.
set_io_flow_flag 0
create_floorplan \
    -site FreePDK45_38x28_10R_NP_162NW_34O \
    -core_margins_by die \
    -match_to_site \
    -die_size 201.12 201.18 20.16 20.16 20.16 20.16

# Signal pins: original left-side, centered group and requested spacing.
set_db assign_pins_edit_in_batch true
edit_pin \
    -fix_overlap 1 -unit micron \
    -spread_direction clockwise -side Left \
    -layer metal3 -spread_type center -spacing 0.48 \
    -pin [get_db ports .name]
set_db assign_pins_edit_in_batch false

# 3. Original two-net ring topology on the bottom two metal layers.
# NanGate45 layer names are case-sensitive: metal1, metal2, ..., metal10.
set_db add_rings_target default
set_db add_rings_extend_over_row 0
set_db add_rings_ignore_rows 0
set_db add_rings_avoid_short 1
set_db add_rings_skip_shared_inner_ring none
set_db add_rings_stacked_via_top_layer metal10
set_db add_rings_stacked_via_bottom_layer metal1
set_db add_rings_via_using_exact_crossover_size 1
set_db add_rings_orthogonal_only true
set_db add_rings_skip_via_on_pin {standardcell}
set_db add_rings_skip_via_on_wire_shape {noshape}

add_rings \
    -nets {VDD VSS} -type core_rings -follow core \
    -layer {top metal1 bottom metal1 left metal2 right metal2} \
    -width {top 4 bottom 4 left 4 right 4} \
    -spacing {top 2 bottom 2 left 2 right 2} \
    -offset {top 4 bottom 4 left 4 right 4} \
    -center 0 -threshold 0 -jog_distance 0 \
    -snap_wire_center_to_grid none

# 4. Follow-pin power rails along the rows and connections to the rings.
set_db route_special_via_connect_to_shape {noshape}
route_special \
    -connect core_pin \
    -layer_change_range {metal1 metal10} \
    -block_pin_target nearest_target \
    -core_pin_target first_after_row_end \
    -allow_jogging 1 \
    -crossover_via_layer_range {metal1 metal10} \
    -nets {VDD VSS} -allow_layer_change 1 \
    -target_via_layer_range {metal1 metal10}

# 5. Original peripheral hard placement blockages, now explicitly named.
create_place_blockage -name PU_NG45_WEST \
    -rects {{0.0 0.0 16.16 201.18}} -type hard -no_cut_by_core
create_place_blockage -name PU_NG45_EAST \
    -rects {{184.96 0.0 201.12 201.18}} -type hard -no_cut_by_core
create_place_blockage -name PU_NG45_SOUTH \
    -rects {{16.16 0.0 184.96 16.16}} -type hard -no_cut_by_core
create_place_blockage -name PU_NG45_NORTH \
    -rects {{16.16 185.02 184.96 201.18}} -type hard -no_cut_by_core

# 6. Save the new floorplan, its power-routing companion, and a checkpoint.
set pu_ng45_fp_dir [file join $::env(ENV_DESIGN_DIR) floorplan]
set pu_ng45_fp_file [file join $pu_ng45_fp_dir processing_unit_45.fp]
file mkdir $pu_ng45_fp_dir ./db ./reports/floorplan_ng45

check_floorplan > ./reports/floorplan_ng45/check_floorplan.rpt
write_floorplan $pu_ng45_fp_file
write_db ./db/DB.processing_unit.floorplan_ng45.enc

puts "NanGate45 floorplan saved: $pu_ng45_fp_file"
puts "Continue with user_preplace, user_place, clock tree synthesis and routing."
gui_fit
