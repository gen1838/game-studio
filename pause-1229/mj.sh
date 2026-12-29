# mj.sh id : one traced fight and the table
export KITEWAKE_TRACE=1; H=0 ./maud.sh t "${2:-right beginner}" 1; unset KITEWAKE_TRACE;  H=0 ./maud.sh a "${3:-right clumsy,right beginner,right expert,up beginner,low beginner,laps beginner}" 6
