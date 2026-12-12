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
@class NWNoteWriterMultiBeam;
@class ScoreView;

@interface NWNoteWriterSubBeam: NSObject
/*******************************/
/*******************************/
{
	NWNoteWriterMultiBeam	*masterBeam;			// pointer back to main beam
	int		numBeams;			// number of beams to be drawn
	int		direction;			// direction of beam
	float	x1;					// x1 position
	float	y1;					// y1 position
	float	x2;					// x2 position
	float	y2;					// y2 position
	NSPoint	deltaPos1;			// save offsets
	NSPoint deltaPos2;			// save offsets
}
/*******************************/
- (void)drawImage;
- (void)drawBeams;
- (void)setBeamDirection:(int)dir;
- (void)setMasterBeam:(NWNoteWriterMultiBeam *)mBeam;
- (void)setNumBeams:(int)nBeams;
- (int)numBeams;
- (int)direction;
- (void)calcDirection;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)nWGraceBeam:(NSMutableData *)outStream;
- (void)setSBCoords:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)y2Pos;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (float)beamHeight;
- (NWNoteWriterMultiBeam *)masterBeam;
- (void)setx1:(float)xPos;
- (void)setx2:(float)xPos;
- (void)sety1:(float)xPos;
- (void)sety2:(float)xPos;
- (NSRect)getControlRect1;
- (float)x1;
- (float)x2;
- (float)y1;
- (float)y2;
- (void)recalcPos:(float)x1Pos :(float)y1Pos;
- (void)setDeltaPos1:(NSPoint)pos;
- (void)setDeltaPos2:(NSPoint)pos;
- (void)calcDeltaPosFrom:(float)x1Pos :(float)y1Pos;


@end
