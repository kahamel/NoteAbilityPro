/********************************
* NoteAbilityPro Music Notation Software
* Copyright (C) 1992-2026 Keith A. Hamel
*
* This program is free software: you can redistribute it and/or modify
* it under the terms of the GNU General Public License as published by
* the Free Software Foundation, either version 3 of the License, or
* (at your option) any later version.
*
* This program is distributed in the hope that it will be useful,
* but WITHOUT ANY WARRANTY; without even the implied warranty of
* MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
* GNU General Public License for more details.
*
* You should have received a copy of the GNU General Public License
* along with this program.  If not, see <https://gnu.org>.
********************************/
#define mymax(a, b) ((a) > (b) ? (a) : (b))

#define A_MIDI_PORT @"midi0"
#define B_MIDI_PORT @"midi1"
#define DEFAULT_MIDI_PORT  [B_MIDI_PORT cString] 
#define NOTEON	144
#define NOTEOFF	128
#define CONTROL_CHANGE 176
#define ALL_NOTES_OFF 123
#define FIRST_CHECK_CHANNEL 2
#define LOW_NOTE 16
#define HIGH_NOTE 108

#define NUM_PITCHES 128
#define CLICK_CHANNEL 16
#define MIDI_IN_CHANNEL 1
#define NUM_MIDI_CHANNELS 16
#define ADJUST_VALUE	10000.0
#define MILLISECOND 1000
#define MIDI_MAX_AMP 127
#define MIDI_HALF_AMP 64
#define MAXDUR 300.0
#define SECONDS 60.0
#define START_TIME 0.0
#define NO_WAIT	0.0
#define DEFAULT_TEMPO 120
#define DEFAULT_BEATS 4
#define DEFAULT_SIZE 1.0
#define METRO_LENGTH .10
#define METRO_STRONG_PITCH	84
#define METRO_WEAK_PITCH	96
#define METRO_VEL 64
#define METRO_QUIET_VEL 48
#define NUM_TS 20
#define NUM_TS_COLUMNS 4
#define NUM_TS_ROWS 5
#define TRACKS 16		// changed so as not to overwrite click track
#define MAX_SEQ_STAVES 16
#define OCTAVE 12
#define OCTAVE_OFFSET 2
#define STEPS_IN_OCTAVE 7
#define MIDDLE_C 60
#define NUM_BYTES 3 

enum {STATUS_BYTE = 0, NOTE_BYTE,VEL_BYTE};
enum {SINGLE = 1,DOUBLE,TRIPLE};
enum {MIDI_OFF = 0, RECORD_MIDI, PLAY_MIDI, PLAY_SCORE};
enum {MEASURE_FORM = 0,BEAT_FORM};
enum {STAFF1_FORM = 0,STAFF2_FORM, SPLIT_FORM};
/****************************************/
typedef	struct trackData{
	int	staff1;
	int staff2;
	int split;
	int sDir;
} trackData;
