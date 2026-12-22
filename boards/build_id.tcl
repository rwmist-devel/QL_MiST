# Writes build_id.v (BUILD_DATE, yymmdd) into the project folder of the board
set buildDate [clock format [clock seconds] -format %y%m%d]
set f [open "build_id.v" "w"]
puts $f "`define BUILD_DATE \"$buildDate\""
close $f
post_message "build_id.v: $buildDate"
