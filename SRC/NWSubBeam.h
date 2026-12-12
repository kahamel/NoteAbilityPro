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

/************ 
CONTENTS OF FILE:
		Class definitions for NWSubBeam (subclass of Object)
*************/
/*********************************************************************/
/*******************************/
/*******************************/
@class NWBeam;
@class ScoreView;

@interface NWSubBeam: NSObject
/*******************************/
/*******************************/
{
	id		startNote;			// start note of subBeam
	id		endNote;				// end note of subBeam
	id		masterBeam;			// pointer back to main beam
	int		numBeams;			// number of beams to be drawn
	int		direction;			// direction of beam
	int		saveStartNote;		// saved ID of start note
	int		saveEndNote;		// saved ID of end note
	int		shortBeamDirection; // short beam direction (NONE, LEFT, RIGHT)
	float	x1;					// x1 position
	float	y1;					// y1 position
	float	x2;					// x2 position
	float	y2;					// y2 position
	int		featherType;		// type of feather beaming....
}
/*******************************/
- (void)drawImage;
- (void)drawBeams;
- (void)drawShortBeam;
- (void)setBeamDirection:(int)dir;
- (void)setMasterBeam:(NWBeam *)mBeam;
- (void)setStartNote:(id)sNote;
- (void)setEndNote:(id)eNote;
- (void)setNumBeams:(int)nBeams;
- (void)setShortBeamDirection:(int)bDir;
- (id)startNote;
- (id)endNote;
- (int)numBeams;
- (int)direction;
- (int)shortBeamDirection;
- (void)calcDirection;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)nWGraceBeam:(NSMutableData *)outStream;
- (void)findStartEndNotes;
- (void)findStartEndNotesFrom:(NSMutableArray *)pasteList;
- (void)findStartEndNotesFrom:(NSMutableArray *)pasteList andScore:(ScoreView *)theScore;
- (void)setSaveNotes:(int)sN :(int)eN;
- (void)setSBCoords:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)y2Pos;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (float)beamHeight;
- (void)checkEndBeamDraw;
- (void)drawFeatherBeams;
- (void)clearFeatherBeams;
- (void)setFeatherType:(int)fType;
- (int)featherType;
- (NWBeam *)masterBeam;
- (BOOL)isShortBeam;

@end
