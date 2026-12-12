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
#ifndef _midifile_h_
#define _midifile_h_


//#include "NWTypes.h"
//#include <streams.h>

/*
 * The event record that is used to communicate with this midifile module.
 * If the metaevent flag is set, then
 */
typedef struct {
    long quanta;			// time (in ticks)
    unsigned short metaevent:1;	// set if the event is a midifile metaevent
    unsigned short ndata:7;	// number of bytes of data
    unsigned char data[3];	// array of data
} midievent_t;

/*
 * Only the two following metaevents are supported; data[0] contains one
 * of the following codes if the metaevent flag is set. The metaevents are
 * provided for reading. Separate functions exist to write metaevents.
 */

#define MIDI_METAEVENT_TEMPO_CHANGE 0
/*
 * Tempo change metaevent: data[1] and data[2] contain high and low order bits,
 * respectively, containing an integer number of beats per minute.
 */

#define MIDI_METAEVENT_TRACK_CHANGE 1
/*
 * Track change metaevent: data[1] and data[2] contain high and low order bits,
 * respectively, containing the track number. These events can only encountered
 * when reading a level-1 file.
 */

long MIDISetQuantaSize(long usec);
long MIDIGetQuantaSize(void);
/*
 * Set/get the quanta size, specified in microseconds. The default value
 * is 1000 (one millisecond quanta). All routines for reading and writing
 * specify time in terms of this size quanta.
 */


/*****************
 *
 * Reading - a typical sequence is:
 *
 *	if (MIDIFileReadPreamble(myStream,&myLevel,&myTrackcount)) {
 *		(while (MIDIFileReadEvent(myStream,&myEvent)) {
 *			processEvent(&myEvent); 
 *		}
 *	}
 */
 
long MIDIFileReadPreamble(NSData *s, short *level, short *track_count);
/*
 * Read the header of the specified file, and return the midifile level 
 * (format) of the file, and the total number of tracks, in the respective 
 * parameters. The return value will be non-zero if all is well; any error
 * causes zero to be returned.
 */

long MIDIFileReadEvent(NSData *s, midievent_t *event);
/*
 * Read the next event in the current track. Return nonzero if successful;
 * zero if an error or end-of-stream occurred.
 */

/****************
 *
 * Writing - a typical sequence is:
 *
 *	if (MIDIFileBeginWriting(myStream,1,myTitle)) {
 *		MIDIFileWriteTempo(myStream,myTempo)
 *		for (i=0; i<myTrackCount; i++) {
 *			MIDIFileBeginWritingTrack(myStream,myTrackName[i]);
 *			while (getMyNextEvent(&theEvent))
 *				MIDIFileWriteEvent(myStream,&theEvent);
 *			MIDIFileEndWritingTrack(myStream);
 *		}
 *		MIDIFileEndWriting(myStream);
 *	}
 *
 * Or, for a level zero file:
 *
 *	if (MIDIFileBeginWriting(myStream,0,myTitle)) {
 *		MIDIFileWriteTempo(myStream,myTempo)
 *		while (getMyNextEvent(&theEvent))
 *			MIDIFileWriteEvent(myStream,&theEvent);
 *		MIDIFileEndWriting(myStream);
 *	}
 */

long MIDIFileBeginWriting(NSMutableData *s, short level, char *sequenceName);
/*
 * Writes the preamble and opens track zero for writing. In level 1 files,
 * track zero is used by convention for timing information (tempo,time
 * signature, click track). To begin the first track in this case, first
 * call MIDIFileBeginWritingTrack.
 * MIDIFileBeginWriting must be balanced by a call to MIDIFileEndWriting.
 */

long MIDIFileEndWriting(NSMutableData *s);
/*
 * Terminates writing to the stream. After this call, the stream may
 * be closed.
 */

long MIDIFileBeginWritingTrack(NSMutableData *s, char *trackName);
long MIDIFileEndWritingTrack(NSMutableData *s);
/*
 * These two functions must be called in a level 1 file to bracket each
 * chunk of track data (except track 0, which is special).
 */

long MIDIFileWriteTempo(NSMutableData *s, long beats_per_minute);
/*
 * Writes the 'set tempo' metaevent to the stream. This may be just after
 * a call to MIDIFileBeginWriting, in which it goes into the special track
 * zero, or it may be called within any track. By convention, however, tempo
 * changes should go in track zero.
 */

long MIDIFileWriteEvent(NSMutableData *s, midievent_t *event);
/*
 * Writes the arbitrary event to stream. Returns zero if it fails.
 */


#endif
