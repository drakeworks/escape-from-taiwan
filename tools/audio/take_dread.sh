#!/bin/bash
# WP-206: what the nights and the menu sound like, from the open packs (assets/open/sounds, sources in assets/licenses.json), levelled for the game:
#   tools/audio/take_dread.sh   -> assets/Audio/Music/{dread,menu}.ogg, assets/Audio/Ambience/far_{sirens,helicopter,storm}.ogg
# The far sounds are dulled (a low pass) and faded at both ends: they come over the roofs.
cd "$(dirname "$0")/../.."; I=assets/open/sounds; M=assets/Audio/Music; A=assets/Audio/Ambience
lvl () { ffmpeg -hide_banner -i "$1" -af "$2,ebur128" -f null - 2>&1 | awk '/Integrated loudness/{f=1} f&&/ I:/{print $2; exit}'; }
take () {   # in out filter target
  local g; g=$(python3 -c "print(round($4 - ($(lvl "$1" "$3")), 2))")
  ffmpeg -hide_banner -loglevel error -y -i "$1" -af "$3,volume=${g}dB,alimiter=limit=0.84:level=false" -ar 44100 -c:a libvorbis -q:a 4 "$2"; echo "$2 $(lvl "$2" anull) LUFS (${g} dB)"
}
D=$(ffprobe -v error -show_entries format=duration -of csv=p=0 $I/outbreak/sirens.ogg); H=$(ffprobe -v error -show_entries format=duration -of csv=p=0 $I/outbreak/helicopter.ogg); S=$(ffprobe -v error -show_entries format=duration -of csv=p=0 $I/weather/storm_and_siren.ogg)
far () { python3 -c "print('lowpass=f=$1:p=2,highpass=f=70,aecho=0.8:0.5:180|410:0.25|0.16,afade=t=in:d=5,afade=t=out:st=%.2f:d=7' % ($2 - 7))"; }
take $I/music/horror_loop.ogg $M/dread.ogg "highpass=f=30" -23
take $I/music/ambient_horror.ogg $M/menu.ogg "highpass=f=30" -23
take $I/outbreak/sirens.ogg $A/far_sirens.ogg "$(far 1500 $D)" -23
take $I/outbreak/helicopter.ogg $A/far_helicopter.ogg "$(far 1100 $H)" -22.5
take $I/weather/storm_and_siren.ogg $A/far_storm.ogg "$(far 1700 $S)" -22.5
