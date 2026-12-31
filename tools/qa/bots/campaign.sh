#!/bin/bash
# The mission bots (WP-197): New Game to each of the five endings, as a player would, with saves and loads all the way.
#   tools/qa/bots/campaign.sh [out dir] [ways out...]     GODOT=godot  BOT_LIN=protect|witness|give_up
# Its own data folder (BOT_DATA, default /tmp/eft_campaign), so it can run beside other tests; about 50 minutes on one
# core. A later act starts from the save the one before left there, so BOT_FROM=<mission> with one script plays on from
# that mission (the acts' logs name them). BOT_IN_PLACE=1 puts back the old way of loading: the bot must then stop at
# the first load from past a story moment (its self-check). BOT_SPAWN=1: with everybody else who walks the streets.
cd "$(dirname "$0")/../../.."
G=${GODOT:-godot}; O=${1:-/tmp/eft_campaign_out}; shift
W=("$@"); [ ${#W[@]} = 0 ] && W=(ship freighter boat plane stay)
. tools/qa/data_folder.sh; use_data_folder "${BOT_DATA:-/tmp/eft_campaign}"; mkdir -p "$O"
bad=0
play() {   # <script> <log>
	timeout 4000 "$G" --headless --fixed-fps 60 --path . res://tools/qa/test_runner.tscn -- "res://tools/qa/bots/$1.gd" > "$O/$2.log" 2>&1
	grep -hE "^BOT (PROBLEM|NO MISSION|ENDING|Act)" "$O/$2.log"
	grep -q "TEST PASS" "$O/$2.log" || { bad=1; echo "FAIL $2 ($O/$2.log)"; }
}
play acts_1_2 acts_1_2
play act_3 act_3
for r in "${W[@]}"; do BOT_ROUTE=$r play act_4 "act_4_$r"; done
[ $bad = 0 ] && echo "CAMPAIGN PASS" || echo "CAMPAIGN FAIL"
exit $bad
