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
/*********************************************************************/
#import "RoutineCodes.h"
/*******************************/
typedef char staffLabel[STAFF_LABEL_SIZE];
typedef char gTag[256];
/*******************************/
typedef struct {
	float pageWidth;
	float pageHeight;
	float lMargin;
	float rMargin;
	float bMargin;
	float tMargin;
} GuidoPageData;
/*******************************/
typedef char nWNum[4];
/*******************************/
typedef struct PercussionMap {
        int channel;
        int bank;
        int set;
        int reserved;
        int active;
        int data[PERCUSSION_DATA_SIZE];
} PercussionMap;
/*******************************/
typedef struct durElement
{
	float baseDur;
	int	dots;
	int	tuplet;
	int	inTimeOf;
} durElement;
/*******************************/
typedef durElement durData[NUM_DUR_ELEMENTS];
/*******************************/
typedef struct noteData{
	int 	keyNum;
	int		velocity;
	float	duration;
	int 	measure;
	int		gStaffNum;
	int		voiceOnStaff;
	float	beatPos;
	int 	tuplet;
	int 	inTimeOf;
	int		headType;
	int 	tremolo;	
	int 	tremOffset;
	BOOL	slash;
	id		artic;
} noteData;
/*******************************/
typedef struct setupBlock {
	int		numBeats;
	int		typeBeats;
	int		systemsPerPage;
	int		stavesPerSystem;
	int		measuresPerSystem;
	int		barlineType;
	int		braceType;
	int		pages;
	float		staffSpacing;
	float		systemSpacing;
	float		tMargin;
	float		bMargin;
	float		rMargin;
	float		lMargin;
	float		pageWidth;
	float		pageHeight;
	float		ptSize;
	id			keySigTypes;
	id			clefTypes;
} setupBlock;
/*******************************/
typedef struct customBlock {
	char			entireSystem;
	char			eachStaff;
	staffLabel 	firstLabels[NEW_MAX_STAVES];
	staffLabel	secondLabels[NEW_MAX_STAVES];
	int			braceType[NEW_MAX_BRACES];
	int			barlineType[NEW_MAX_BARLINES];
	int			braceData[NEW_MAX_BRACEDATA];
	int			barlineData[NEW_MAX_BARLINEDATA];
} customBlock;
/*******************************/
typedef struct customBlockExtra {
	char			indentFirstSystem;
	char			useAbbreviatedLabels;
	staffLabel 	thirdLabels[NEW_MAX_STAVES];
	staffLabel	fourthLabels[NEW_MAX_STAVES];
} customBlockExtra;

typedef float CustomSpacing[NEW_MAX_STAFF_SPACING];

/*******************************/
#define MAX_PLAYBACK_MEASURES 4096
typedef int perfList[MAX_PLAYBACK_MEASURES];
typedef struct MNStructure {
	int	which;
	int	every;
	int	style;
	int	location;
	int	barline;
	int	distance;
	int	horOffset;
	int type;
} MNStructure;

typedef char QTString[QT_NAME_LENGTH];
typedef char BoolArray[MAX_STAVES];

typedef struct {
    unsigned char bankSelectMSB;
    unsigned char bankSelectLSB;
    unsigned char programChange;
} MIDIInstrument;

typedef struct {
    unsigned int bankData;
    unsigned char programChange;
} MIDIInstrumentKH;

typedef struct extendedDataStruct {
	unsigned char	pitch;
	unsigned char	velocity;
	unsigned char	channel;
	int				duration;
	float			pitchFraction;
	float			panLR;
	float			panFB;
	float			panBT;
	float			c2M;
	float			c2M2;
	float			stretchFactor;
	int				grainSize;
	int				extra1;
	int				extra2;
	float			extraF1;
	float			extraF2;
} extendedDataStruct;

typedef struct SlurOffsetData {
	float		x1;
	float		y1;
	float		x2;
	float		y2;
	float		x3;
	float		y3;
} SlurOffsetData;

#define DLS_FILE_VERSION_1 'ORC1'
#define DLS_DEFAULT_MODULES 6

typedef struct {
	int version;
	int numModules;
	NSMutableArray *orchArray;
} DLSOrchStruct;


#define NUM_CUSTOM_ACCS 7
typedef struct {
	int accType;
	int accPitch;
} CustomAcc;

typedef CustomAcc CustomAccArray[NUM_CUSTOM_ACCS];

#define NUM_CUSTOM_STAFF_LINES 19
#define CUSTOM_STAFF_1 19
#define CUSTOM_STAFF_2 20
#define STAFF_VERSION_1 'STF1'
#define HEAD_VERSION_1 'HD01'

typedef BOOL CustomLines[NUM_CUSTOM_STAFF_LINES];

#define CUSTOM_KEYSIG_VERSION_1 'CKS1'

typedef struct _BPFGap { 
    float indentStart;
    float indentWidth;
} BPFGap;

typedef struct {
	int dataCount;
	NSMutableArray *nameList;
	NSMutableArray *codeList;
	NSMutableArray *typeList;
} GFWDStruct;

typedef struct _NetworkNote {
	float pitch;
    int velocity;
    float duration;
    int staff;  // 0 indexed
    int voiceOnStaff;	// 0 indexed
	float beatPos;  // assume 4 / 4
	int noteID;
} NetworkNote;

typedef struct _NoteFormat {
	int noteHead;
	float size;
	int isFilled;
	BOOL hasParenthesis;
} NoteFormat;

#define gfwdDataArraySize 10
typedef NSString* GFWDDataArray[gfwdDataArraySize];

typedef struct _GDLine {
	float durStart;
	float durEnd;
	int type;
	int start;
	int end;
	int dx1;
	int dy1;
	int dx2;
	int dy2;
} GDLine;

typedef struct PrintInfoStruct {
	int orientation;
	float paperWidth;
	float paperHeight;
	float scaleValue;
    int layoutType;
    float topMargin;
    float leftMargin;
} PrintInfoStruct;

typedef struct StemOffset {
	int horizontal;
	int vertical;
} StemOffset;

typedef int OrnamentStruct[8];

#define NOTE_ARRAY_SIZE 512
#define NO_QT_NOTE_ARRAY_SIZE 128
typedef unsigned int ChannelNoteArray[NUMCHANS+1][NOTE_ARRAY_SIZE];
typedef unsigned int NoQTChannelNoteArray[NUMCHANS+1][NO_QT_NOTE_ARRAY_SIZE];

