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

@class System;
@class NWStaff;
@class NWSmartSlur;
@class NWNote;
/*******************************/
/*******************************/

@interface NWExtendedSlur : NWSlur
/*******************************/
{
	NWSmartSlur *mainSlur;
	SlurOffsetData offsetData;
	NWExtendedSlur *nextSlur;
	float offsetDataX4;
	float offsetDataX5;
	float offsetDataY4;
	float offsetDataY5;
}
/*******************************/
- (void)drawImage;
- (void)setMainSlur:(NWSmartSlur *)slur;
- (void)createSlurOnStaff:(NWStaff *)staff with:(float)pSize on:(int)vNum from:(NWSmartSlur *)slur;
- (id)findFirstNoteNotOnSystem:(System *)system using:(NSMutableArray *)imageList;
- (void)updateSlurCoords;
- (void)adjustToStaff;
- (void)adjustToSpine;
- (void)resetOffsets;
- (NSRect)getEraseRect;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)setOffsetData:(SlurOffsetData *)sData;
- (void)copyDataTo:(id)newObj;
- (void)buildGuido:(NSMutableString *)stream;
- (id)copyWithZone:(NSZone *)zone;
- (void)dealloc;
/*****************/
- (BOOL)allNotesUp:(NSMutableArray *)imageList;
- (BOOL)allNotesSameDirection:(NSMutableArray *)imageList;
- (void)calcCoords;
- (NSPoint)findHighestPoint:(NSMutableArray *)imageList :(float)y1Pos :(float)y2Pos;
- (NSPoint)findLowestPoint:(NSMutableArray *)imageList :(float)y1Pos :(float)y2Pos;
- (NWExtendedSlur *)nextSlur;
- (void)findStaffAssoc;
- (void)linkObjects:(ScoreView *)theScore :(NWSmartSlur *)mSlur;
- (BOOL)crossesPage;
- (void)doSlurCalc:(NWStaff *)staff :(NSMutableArray *)imageList;
- (void)doSlurCalcEnd:(NWStaff *)staff :(NSMutableArray *)imageList;
- (void)calcSingleCoords;
- (void)calcSingleCoords:(NWNote *)note;
- (void)buildSlurOnStaff:(NWStaff *)staff with:(float)pSize on:(int)vNum from:(NWSmartSlur *)slur;
- (void)limitImageList:(NSMutableArray *)imageList to:(System *)system;
- (System *)system;
- (void)checkNextSystem:(NWStaff *)staff;
- (SlurOffsetData *)offsetData;
- (void)fixOffsets:(NWExtendedSlur *)newImage;
- (void)fixOffsetsAndCoords:(NWExtendedSlur *)newImage;
- (id)checkCPAgainstRect:(NSRect)checkRect onPage:(int)whichPage;
- (NWSmartSlur *)mainSlur;
- (NSPoint)findLowestHead:(NSMutableArray *)imageList :(float)y1Pos :(float)y2Pos;
- (NSPoint)findHighestHead:(NSMutableArray *)imageList :(float)y1Pos :(float)y2Pos;
- (BOOL)allNotesSameDirectionExceptLast:(NSMutableArray *)imageList;
- (BOOL)onlyLastNoteUp:(NSMutableArray *)imageList;
/***********************/
- (void)calcMidPoint:(float)x1p :(float)y1p :(float)x2p :(float)y2p :(float)x3p :(float)y3p :(float *)newX4 :(float *)newY4 :(float *)newX5 :(float *)newY5 :(float)curve;
- (void)calcMidPointFrom:(NSPoint)p;
- (float)offsetDataY4;
- (float)offsetDataY5;
- (void)setOffsetDataY4:(float)off;
- (void)setOffsetDataY5:(float)off;
- (float)offsetDataX4;
- (float)offsetDataX5;
- (void)setOffsetDataX4:(float)off;
- (void)setOffsetDataX5:(float)off;
- (void)calculateAngleAndDistance;
- (float)calcDistanceFrom:(float) x1Pos :(float)y1Pos :(float)x2Pos :(float)y2Pos :(float)noteX :(float)noteY;
- (void)resetOffsetsSolo;
- (void)calcSingleCoordsNoReset;

/******** NEW ROUTINES FOR CROSS PAGE CHECKING... *********/
- (id)checkCPAgainstPt:(NSPoint)pt onPage:(int)whichPage;
- (id)localCheckCPAgainstRect:(NSRect)checkRect;
- (id)localCheckCPAgainstPt:(NSPoint)checkPoint;
/******** NEW ROUTINES FOR CROSS PAGE CHECKING... *********/


@end
