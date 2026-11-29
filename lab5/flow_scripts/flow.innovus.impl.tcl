#  ___       _ _
# |_ _|_ __ (_) |_
#  | || '_ \| | __|
#  | || | | | | |_
# |___|_| |_|_|\__|

source $::env(FLOW_DIR)/steps.innovus.tcl


source $::env(FLOW_DIR)/floorplan.processing_unit.ng45.tcl

user_preplace
user_place
user_clock_tree_synthesis
user_route

user_extract_rc

user_write_def
user_write_spef


gui_show
gui_fit


