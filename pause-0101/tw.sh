# tw.sh name test way
export V=v26 OWN=pilots KW_MS=580000 CUT=500 KITEWAKE_WHO="$3"; ./v.sh test_pilots_twelve.gd:$2 590 60 > keep/tw_$1.txt 2>&1; grep -a "TWELVE\|FAIL\|ERROR\|TIME" keep/tw_$1.txt
