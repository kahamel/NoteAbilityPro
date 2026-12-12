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
/* NoteWriter Definitions */

#define	CurrentNWVersion	2
#define	DefaultPointSize	24
#define	ScreenPointSize		32
#define	NWHalfSpace		4

#define	DefaultBufferSize	2000
#define	StdArraySize		40
#define	NW_INCH			96
#define	MAX_STAVES		40
#define	Cmajor			3
#define NW_C_MAJOR		3
#define	NW_LAST_FLAT_KEY	10
#define	OSRectL			23
#define	OSRectT			8
#define	OSRectR			411			
#define	OSRectB			387

#define	SDRectL			38
#define	SDRectT			1
#define	SDRectR			72			
#define	SDRectB			45

#define	GlobalDataSize		366
#define PageDataSize		356
#define PageOffsetSize		4
#define	TPrintSize		120
#define	ImageSize		16

#define FIRST_PAGE_OFFSET	840
#define EACH_PAGE_OFFSET	350

#define NW_DATA_SIZE		16
#define EXTRA_SPACE		512
#define	NW_HALF_INCH		48
#define NWGRIDSIZE 		4 
#define NAGRIDSIZE 		3

#define NW_CBRACE 		-1
#define NW_BLBRACE 		0
#define NW_BRACE		1
enum {NW_NOCLEF,NW_TREBLE,NW_ALTO,NW_TENOR,NW_BASS};


//typedef unsigned char Boolean;

//typedef unsigned char Str255[256];

/*typedef struct Point {
	short v;
	short h;
} Point;

typedef struct Rect {
	short top;
	short left;
	short bottom;
	short right;
} Rect;
*/
typedef struct GlobalFileData	/* totals 366 bytes */
	{
	short	StaffPosition[StdArraySize+1];
	short	BraceData[StdArraySize];
	short	CRPos;
	short	Indent;
	short	StaffWidth;
	short	TotalStaves;
	short	PageWidth;
	short	PageHeight;
	Rect	OutsideRect;
	Rect	ScrollDisplay;
	short	Dummy;
	short	MSVersion;
	short	StartStaff;
	short	EndStaff;
	short	KeySignature;
	short	ClefData[StdArraySize+1];
	short	BraceType[StdArraySize+1];
	short	MaxPages;
	} GlobalFileData;

typedef struct SizeData
{
    long dataSize;
    short nImages;
} SizeData;
	
typedef struct PageFileData
	{
	short	StaffPosition[41];
	short	BraceData[StdArraySize];
	short	CRPos;
	short	Indent;
	short	StaffWidth;
	short	TotalStaves;
	short	PageWidth;
	short	PageHeight;
	Rect	OutsideRect;
	Rect	ScrollDisplay;
	short	GuideListH[StdArraySize];
	short	GuideListV[StdArraySize];
        short	MaxData1;
        short	MaxData;
	short	SegmentSize;
	} PageFileData;

typedef struct PageOffsetData	/* totals 4 bytes */
	{
	short		PGlobalTop;
	short		PGlobalLeft;
	} PageOffsetData;

typedef	union DSSpec {
	short		Value;
	char	Bytes[2];
	} DSSpec;
	
typedef	union MouseLoc {
	Point	Loc;
	char	Bytes[4];
	} MouseLoc;
	
typedef	struct NoteWriterImage {
	short	RoutineCode;
	DSSpec	DSSpecial;
	MouseLoc Mouse1,Mouse2,Mouse3;
	} NoteWriterImage, * NoteWriterImagePtr;

typedef short PrintRecord[60];
/****************************/
enum {NW_RIGHT_JUSTIFY = -1, NW_LEFT_JUSTIFY, NW_CENTRE_JUSTIFY};
#define NW_TEXT 4
#define NA_TEXT 3
#define NW_TEXT_ADJUST NW_TEXT / NA_TEXT
/****************************/
#define NW_TIMES 20
#define NW_HELVETICA 21
#define NW_COURIER 22
#define NW_SYMBOL 22
#define NW_SONATA 242
#define NW_PLAIN 0
#define NW_BOLD 256
#define NW_ITALIC 512
#define NW_BOLDITALIC 768
/****************************/
#define NW_MAXTEXT 1024
/****************************/
#define NWBEAM_DRAWS_UP -6
#define NWBEAM_DRAWS_DOWN 6
#define UP 1
#define DOWN -1
#define NWTIE_MIN 11
#define NWTIE_DIV 8
#define NWTIE_ADD 2
#define HALF 2
#define NW_TEXTSRC  1
#define NWTRUE 1
#define NWFALSE 0
#define NWTEXT_ADJUST 0.25
#define NWBEAM_OFFSET 4



