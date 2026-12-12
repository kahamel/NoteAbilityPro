/* 
 * General purpose routines for parsing and writing standard Midifiles 
 * (level 0 and 1)
 * written by Lee Boynton 5-89
 *
 * modified by dana c. massie 6-89
 * modified by david jaffe 12-89 (bug fix in writing level-1 files)
 */

#include <string.h>
#include <stdio.h>
#include "midifile.h"


#define DEFAULT_QUANTASIZE (1000)
#define DEFAULT_TEMPO (120.0)
#define MF_PATCHCHANGE 192
#define CHANNELPRESSURE 208

static long quantasize = DEFAULT_QUANTASIZE; //size of quanta in microseconds

/*
 * reading
 */

static double read_tempo = DEFAULT_TEMPO; 	    // in beats per minute
static double read_time_scale;
static short current_read_track = -1;
static short read_format = 0;
static long current_read_time = 0;
static long read_division = 0;
static long current_read_pos = 0;
/**************************/

long KHReadData(NSData *s, unsigned char *buf, long size)
{
    NSRange range = {current_read_pos,size};
    if (current_read_pos >= [s length]) return 0;
    [s getBytes:buf range:range];
    current_read_pos += size;
    return size;
}
/***************************/
long KHWriteData(NSMutableData *s, char *buf, long size)
{
    [s appendBytes:buf length:size];
    return size;
}
enum { streamFrom_Start, streamFrom_Marker, streamFrom_End};
/***************************/
void SetMarker(NSMutableData *s, long offset, int where)
{
    fprintf(stderr, "ATTEMPT TO SET MARKER - NOT IMPLEMENTED\n");
}
/***************************/
long GetMarker(NSMutableData *s)
{
    return [s length];
}
/***************************/
/***************************/
/***************************/
static long calc_midievent_size(short status)
{
	status = status & 0xf0;
	if (status == MF_PATCHCHANGE) return 2; 
	else if (status == CHANNELPRESSURE) return 2; 
	else return 3;
}

static long readChunkType(NSData *s, char *buf)
{
    long count = KHReadData(s, (unsigned char *)buf,4);
    buf[4] = '\0';
    return (count == 4)? 1 : 0;
}

static long readLong(NSData *s, long *n)
{
    long count = KHReadData(s, (unsigned char *)n,4);
	*n = NSSwapBigLongToHost(*n);
    return (count == 4)? 1 : 0;
}

static long readShort(NSData *s, short *n)
{
   long count = KHReadData(s, (unsigned char *)n, 2);
	*n = NSSwapBigShortToHost(*n);

    return (count == 2)? 1 : 0;
}

static long readVariableQuantity(NSData *s, long *n)
{
    long m = 0;
    unsigned char temp;
    while (KHReadData(s, &temp, 1) > 0) {
		if (128 & temp)
		    m = (m<<7) + (temp & 127);
		else {
		    *n = (m<<7) + (temp & 127);
		    return 1;
		}
    }
    return 0;
}

static long readTrackHeader(NSData *s,midievent_t *event)
{
    char typebuf[8];
    long size;
    if (!readChunkType(s,typebuf)) return 0;
    if (strcmp(typebuf,"MTrk")) return 0;
    current_read_track++;
    current_read_time = 0;
    if (!readLong(s,&size)) return 0;
    if (event) {
	event->metaevent = 1;
	event->ndata = 3;
	event->data[0] = MIDI_METAEVENT_TRACK_CHANGE;
	event->data[1] = (current_read_track >> 8) & 0x7f;
	event->data[2] = current_read_track & 0xff;
    }
    return 1;
}

static long readMetaevent(NSData *s,midievent_t *event)
{
    unsigned char theByte;
    long rt;
    if (!KHReadData(s, &theByte,1)) return 0;
    if (theByte == 0x2F) { 		// end of track
        KHReadData(s, &theByte,1);
	return readTrackHeader(s,event);
    } else if (theByte == 0x51) { 	// tempo
	long temp;
	if (!readLong(s,&temp)) return 0;
	if ((temp >> 24) == 3)  { 
//		double n = (double)(temp & 0xffffff);
	    rt = 60000000.0 / (double)(temp & 0xffffff);
	    event->metaevent = 1;
	    event->ndata = 3;
	    event->data[0] = MIDI_METAEVENT_TEMPO_CHANGE;
	    event->data[1] = ((long)rt >> 8) & 0x7f;
	    event->data[2] = (long)rt & 0xff;
	    return 1;
	} else
	    return -1;
    } else {
	long n;
	readVariableQuantity(s,&n);
//	SetMarker(s, n, streamFrom_Marker);
    }
    return -1;
}

#define SCALE_QUANTA(quanta) ((long)(0.5 + (read_time_scale * (double)quanta)))

/*
 * Exported routines
 */

long MIDIFileReadPreamble(NSData *s, short *level, short *track_count)
{
    char typebuf[8];
    long size;
    short fmt, tracks, div;
    current_read_pos = 0;
    if (!readChunkType(s,typebuf)) return 0;
    if (strcmp(typebuf,"MThd")) return 0;	// not a midifile
   	if (!readLong(s,&size)) return 0;
   	if (size != 6) return 0;			// bad header
	if (!readShort(s,&fmt)) return 0;
   	if (fmt < 0 || fmt > 1) return 0;	// must be level 0 or level 1
	if (!readShort(s,&tracks)) return 0;
    if (!readShort(s,&div)) return 0;
    *track_count = fmt? tracks-1 : 1;
    *level = read_format = fmt;
    read_tempo = 120.0;
    read_division = div;
    current_read_track = -1;
    read_time_scale = 60000000.0 / (double)(read_division * quantasize);
    return 1;
}

long MIDIFileReadEvent(NSData *s, midievent_t *event)
// return 0 when EOS is reached, return 1 otherwise
{
    static unsigned char running_status, the_byte;
    long delta_time;
    if (current_read_track < 0 && !readTrackHeader(s,0)) return 0;
    while (1) {
	long quanta_time;
	if (!readVariableQuantity(s,&delta_time)) return 0;
	current_read_time += delta_time;
	quanta_time = SCALE_QUANTA(current_read_time);
	if (! KHReadData(s, &the_byte,1)) return 0;
	if (the_byte == 255) {
	    long temp = readMetaevent(s,event);
	    if (temp >= 0) {
		if (temp) event->quanta = quanta_time;
		return temp;
	    }
	} else {
	    short data = 0;
	    if (the_byte & 128)
		running_status = the_byte;
	    else
		data = 1;
	    event->metaevent = 0;
	    event->quanta = quanta_time;
	    event->ndata = calc_midievent_size(running_status);
	    event->data[0] = running_status;
	    if (event->ndata > 1) {
		if (data) event->data[1] = the_byte;
		else if (!KHReadData(s, &event->data[1],1)) return 0;
		if (event->ndata > 2)
		    if (!KHReadData(s, &event->data[2],1)) return 0;
	    }
	    return 1;
	}
    }
}

/*
 * writing
 */

static double write_tempo = DEFAULT_TEMPO; 	    // in beats per minute
static double write_time_scale;
static short current_write_track = -1;
static long last_write_time = 0;
static short write_division = 0;
//static short write_format = 0;
static long current_write_count = 0;

static long writeByte(NSMutableData *s, unsigned char n)
{
    long foo = KHWriteData(s, (char *)&n, (long)1);
    current_write_count += foo;
    return foo;
}

static long writeShort(NSMutableData *s, short n)
{
    long foo = KHWriteData(s, (char *)&n,(long)2);
    current_write_count += foo;
    return (foo == 2)? 1 : 0;
}

static long writeLong(NSMutableData *s, long n)
{
    long foo = KHWriteData(s, (char *)&n,4);
    current_write_count += foo;
    return (foo == 4)? 1 : 0;
}

static long writeChunkType(NSMutableData *s, char *buf)
{
    long foo = KHWriteData(s, buf,4);
    current_write_count += foo;
    return (foo == 4)? 1 : 0;
}

static long writeText(NSMutableData *s, char *buf)
{
    long size = strlen(buf);
    long foo = KHWriteData(s, buf,size);
    current_write_count += foo;
    return (foo == size)? 1 : 0;
}

static long writeVariableQuantity(NSMutableData *s, long n)
{
    if (n >= (1 << 28) && !writeByte(s,(((n>>28)&15)|128) )) return 0;
    if (n >= (1 << 21) && !writeByte(s,(((n>>21)&127)|128) )) return 0;
    if (n >= (1 << 14) && !writeByte(s,(((n>>14)&127)|128) )) return 0;
    if (n >= (1 << 7) && !writeByte(s,(((n>>7)&127)|128) )) return 0;
    return writeByte(s,(n&127));
}

long MIDIFileBeginWriting(NSMutableData *s, short level, char *sequenceName)
{
//    int i=6;
    short lev = level, div = 1024, ntracks = 1;
    if (!writeChunkType(s,"MThd")) return 0;
    if (!writeLong(s,6)) return 0;		// THIS IS THE LENGTH OF THE TRACK
    if (!writeShort(s,lev)) return 0;
    if (!writeShort(s,ntracks)) return 0;
    if (!writeShort(s,div)) return 0;
    write_tempo = 120.0;
    write_division = div;
    current_write_track = -1;
    write_time_scale = 60000000.0 / (double)(write_division * quantasize);
    return MIDIFileBeginWritingTrack(s,sequenceName);
	return 1;
}

long MIDIFileEndWriting(NSMutableData *s)
{
    NSRange range = {10,2};// position of nTracks data
    short ntracks = current_write_track+1;
    if (!current_write_track) {
	long foo = MIDIFileEndWritingTrack(s);
	if (!foo) return 0;
    }
//	SetMarker(s, 10,streamFrom_Start);
//    if (WriteData(s, (char *)&ntracks,2) != 2) return 0;
//	SetMarker(s, 0,streamFrom_End);
    [s replaceBytesInRange:range withBytes:(char *)&ntracks];
    return 1;
}

long MIDIFileBeginWritingTrack(NSMutableData *s, char *trackName)
{
	if (!current_write_track) MIDIFileEndWritingTrack(s);
    if (!writeChunkType(s,"MTrk")) return 0;
    if (!writeLong(s,0)) return 0;
    current_write_count = 0;
    current_write_track++;
    last_write_time = 0;
    if (trackName) {
	long i = strlen(trackName);
	if (i) {
	    if (!writeByte(s,0)) return 0;
	    if (!writeByte(s,0xff)) return 0;
	    if (!writeByte(s,0x03)) return 0;
	    if (!writeByte(s, i)) return 0;
	    if (!writeText(s,trackName)) return 0;
	}
    }
    return 1;
}
long MIDIFileEndWritingTrack(NSMutableData *s)
{
    NSRange range = {0,4};
    range.location = [s length] - (current_write_count+4);
    if (!writeLong(s,0x00ff2f00)) return 0;
//	SetMarker(s, -(current_write_count+4),streamFrom_Marker);
//   if (WriteData(s, (char *)&current_write_count,4) != 4) return 0;  // WRITE THE COUNT 
//	SetMarker(s, current_write_count,streamFrom_Marker);
    [s replaceBytesInRange:range withBytes:(char *)&current_write_count];
    return 1;
}

long MIDIFileWriteTempo(NSMutableData *s, long beats_per_minute)
{
    long n;
    write_tempo = beats_per_minute;
    n = (long)(0.5 + (60000000.0 / write_tempo));
    write_time_scale = (double)(write_division * quantasize) / (double)n;
    n &= 0x00ffffff;
    n |= 0x03000000;
    
    if (!writeByte(s,0)) return 0;
    if (!writeShort(s,0xff51)) return 0;
	if (!writeLong(s,n)) return 0;
    return 1;
}

long MIDIFileWriteEvent(NSMutableData *s, midievent_t *event)
{
    short i;
    long this_time = (long)(0.5 + (write_time_scale * event->quanta));
    long delta_time = this_time - last_write_time;
    last_write_time = this_time;
    if (!writeVariableQuantity(s,delta_time)) return 0;
    for (i=0; i<event->ndata; i++)
	if (!writeByte(s,event->data[i])) return 0;
    return 1;
}

/*
 * Generic routines
 */

long MIDISetQuantaSize(long usec)
{
    quantasize = usec;
    if (read_division) {
	double n = 60000000.0 / read_tempo;
	read_time_scale = n / (double)(read_division * quantasize);
    }
    if (write_division) {
	double n = 60000000.0 / write_tempo;
	write_time_scale = n / (double)(write_division * quantasize);
    }
    return usec;
}

long MIDIGetQuantaSize()
{
    return quantasize;
}



