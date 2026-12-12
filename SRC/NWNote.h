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
		Class definitions for NWNote (subclass of NWImage)
*************/
/*********************************************************************/
/*******************************/
/*******************************/
#import "NWAll.h"
#ifdef SMART_SLUR
	#import "NWSmartSlur.h"
#endif

@class GFWDData;
@class NWTremoloBeam;
@class NWBeam;

@interface NWNote : NWImage
/*******************************/
{
	BOOL accOn;
	BOOL isBeamed;
	BOOL isFirstNote;
	BOOL startsTie;
	BOOL endsTie;
	BOOL drawsTuplet;
	BOOL hasArticulation;
	BOOL accForce;
	BOOL hasSlash;
	int clef;
	int direction;
	int keyNote;
	int accidental;
	int accPos;
	int tuplet;
	int inTimeOf;
	int shiftFlag;
	int dotted;
	int tieDirection;
	int forceDirection;
	int tiedToID;
	int headType;
	int dotHor;
	int dotVert;
	int tremolo;
	int tremOffset;
	float noteDuration;

	id chord;
	NWNote *tiedTo;
	NWNote *tiedFrom;
	NWTuplet *tupletImage;
	NWArticulation *articulation;
	BOOL ledgersOn;
	int lastSteps;
	int tieHeight;
	int tieYOffset;
	int tieStartXOffset;
	int tieEndXOffset;
	BOOL stemOn;
	NWBeam *wasInBeam;
	BOOL accBracket;
	BOOL isMuted;
	char velocity;
	float relDur;
	BOOL noteBracket;
	int tieYOffset2;
	BOOL isFicta;
        int transInterval;
        id glissTo;
        id glissFrom;
        BOOL startsGliss;
   		BOOL endsGliss;
        int glissType;
        int glissToID;
        int glissStartOffset;
        int glissEndOffset;
        BOOL hasFermata;
        NWFermata *fermata;
        BOOL dottedTie;
		BOOL isExtendedNote;	// 215
		ExtendedData *extendedData; /// 215
		BOOL manualDot;  //216
#ifdef SMART_SLUR
		BOOL hasSlur;
		NWSmartSlur *slurObject;
		int saveID;
		NWSmartSlur *wasInSlur;
#endif
		int	glissLineType;			// 249
		BOOL hasAntescofoData;		// 250
		NSString *antescofoData;	// 250
		NWTuplet *tupletImage2;		// 251
		BOOL drawsTuplet2;			// 251
		int tuplet2;				// 251
		int inTimeOf2;				// 251
		int	fivosID;				// 273	
		BOOL drawsDuration;			// 276
		float xBarEnd;				// 276
		float yBarEnd;				// 276
		int measureNum2;			// 276
		BOOL isGFWDNote;			// 279
		BOOL isMainGFWDNote;		// 279
		GFWDData *gfwdData;			// 279
		NWTremoloBeam *tremoloBeam;	// 284
		BOOL startsTremoloBeam;		// 284
		BOOL endsTremoloBeam;		// 284
		id tremoloBeamTo;			// 284
		id tremoloBeamFrom;			// 284
		int tremoloBeamToID;		// 284
		BOOL accAdjusted;			// 292
		int beamFlag;				// 300
		int tremYOffset;			// 301
		int tremYOffset2;			// 301
		int tremStartXOffset;		// 301
		int tremEndXOffset;			// 301
        int conTimbreID;            // 325
        int tuningValue;            // 352
        __strong NWBeam *beam;
}
//@property (strong, nonatomic) NWBeam *beam;  // moved this down here to stop deallocs happening.

/*******************************/
- (void)drawBeamFlag;
- (void)addBeamFlagLeft;
- (void)addBeamFlagRight;
- (int)beamFlag;
- (void)setBeamFlag:(int)val;
- (void)clearBeamFlag;

- (int)accidental;
- (BOOL)accOn;
- (BOOL)accForce;
- (int)accPos;
- (void)accidentalFromKeyNum;
- (void)addAccidental;
- (void)addArticulationImage:(id)articImage;
- (void)addArticulationSoft:(id)articImage;
- (void)addDot;
- (float)addDuration;
- (void)addVelocity:(int)addValue;
- (void)adjustStem;
- (void)adjustTremoloOffset:(int)whichDir;
- (void)adjustToNewPoint:(NSPoint)pos;
- (void)adjustToNewPoint2:(NSPoint)pos;
- (void)adjustToPitch;
- (void)adjustToStaff;
- (void)restrainMove:(NSPoint *)newPos;
- (void)afterMove;
- (void)alterY2:(int)addSteps;
- (int)applyKeySig:(int)index :(int)keySig;
- (id)articulation;
- (NWBeam *)beam;
- (float)bottom;
- (float)beamNotePos;
- (void)calcAcc;
- (void)calcAccidental:(int)keySig;
- (float)calcDefaultStem;
- (void)calcFlipStem;
- (void)calcKeyNote:(int)keySig;
- (int)calcNWAcc;
- (int)calcNWAccPos;
- (void)calcOffsets;
- (void)calcTremoloFrom:(int)maxTrem;
- (void)calcValuesInMove;
- (float)centreNote;
- (void)changeAccidentalTo:(int)whichAcc;
- (void)changeDirection;
- (void)checkOtherAccidentals;
- (void)checkSlash;
- (void)checkStemFlip:(int)newDir;
- (id)chord;
- (void)chooseStemDirection;
- (int)clef;
- (void)copyDataFrom:(id)theImage;
- (float)connectedDuration;
- (int)direction;
- (int)dotted;
- (void)drawDots;
- (void)drawEighth;
- (void)drawHalf;
- (void)drawHead:(float)xPos :(float)yPos;
- (void)drawImage;
- (void)drawInChord;
- (void)drawLedgers;
- (void)drawNoteHeadAndStem;
- (void)drawOneTwentyEighth;
- (void)drawQuarter;
- (void)drawShortTie;
- (void)drawSlash;
- (void)drawSixteenth;
- (void)drawSixtyFourth;
- (BOOL)drawsTuplet;
- (void)drawThirtySecond;
- (void)drawTie;
- (void)drawTremolo;
- (void)drawWhole;
- (void)drawDoubleWhole;
- (float)endBeatPos;
- (float)noteDuration;
- (BOOL)endsTie;
- (void)findTies;
- (void)flipStem;
- (void)flipTie;
- (int)forceDirection;
- (void)freeArticulation;
- (float)fullDuration;
- (float)furthestY1;
- (NSRect)getEraseRect;
- (float)getNoteWidth;
- (BOOL)hasArticulation;
- (BOOL)hasSlash;
- (int)headType;
- (int)inTimeOf;
- (BOOL)isFirstNote;
- (BOOL)isLastNote;
- (BOOL)isBeamed;
- (BOOL)stemOn;
- (int)keyNote;
- (float)leftEdge;
- (void)linkObjects:(ScoreView *)theScore;
- (int)minimumSteps;
- (void)newKeyNote;
- (float)noteWidth;
- (int)nWOrigNoteType;
- (void)nWShortTie:(NSMutableData *)outStream;
- (void)nWTie:(NSMutableData *)outStream;
- (int)pitchFromAccidental;
- (BOOL)onLine;
- (void)recalcStem;
- (void)recalcDuration;
- (void)removeArticulation;
- (void)removeDot;
- (float)rightEdge;
- (void)setAccForce:(BOOL)yesOrNo;
- (void)setAccidental:(int)acc;
- (void)setAccOn:(BOOL)yesOrNo;
- (void)setAccPos:(int)newPos;
- (void)setArticulation:(id)articImage;
- (void)setBeam:(NWBeam *)theBeam;
- (void)setChord:(id)theChord;
- (void)setClef:(int)cType;
- (void)setDataFromChord:(id)theChord;
- (void)setDefaultStem;
- (void)setStemDirection:(int)dir;
- (void)setDirectionFromChord:(int)dir;
- (void)setNADuration:(float)dur;
- (void)setDotted:(int)numDots;
- (void)setDrawsTuplet:(BOOL)yesOrNo;
- (void)setEndsTie:(BOOL)val;
- (void)setForceDirection:(int)newDirection;
- (void)setForceDirectionFromChord:(int)dir;
- (void)setHeadType:(int)newType;
- (void)setInTimeOf:(int)inTime;
- (void)setIsBeamed:(BOOL)val;
- (void)setIsFirstNote:(BOOL)val;
- (void)setKeyNote:(int)kNote;
- (void)setRhythm:(int)newRhythm;
- (void)setShiftFlag:(int)shiftPos;
- (void)setHasSlash:(BOOL)yesOrNo;
- (void)setLastSteps;
- (void)setStartsTie:(BOOL)val;
- (void)setTieDirection:(int)newDirection;
- (void)setTiedFrom:(NWNote *)note;
- (void)setTiedTo:(NWNote *)note;
- (void)setTremOffset:(int)tremOffValue;
- (void)setTremolo:(int)tremValue;
- (void)setTupletImage:(NWTuplet *)theImage;
- (void)setTupletValue:(int)theTuplet;
- (void)setWasInBeam:(NWBeam *)oldBeam;
- (void)setx1:(float)x1Pos;
- (float)slurBottom;
- (float)slurTop;
- (void)shiftAcc:(int)leftOrRight;
- (void)shiftDotPos:(int)whichDir;
- (int)shiftFlag;
- (BOOL)startsTie;
- (int)stemHeightInSteps;
- (float)stemPos;
- (NWNote *)tiedFrom;
- (int)tieDirection;
- (NWNote *)tiedTo;
- (int)tiedToID;
- (void)toggleLedgers;
- (void)toggleStems;
- (float)top;
- (int)totalSteps;
- (int)tremOffset;
- (int)tremolo;
- (int)tuplet;
- (NWTuplet *)tupletImage;
- (NWBeam *)wasInBeam;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)writeNWInChord:(NSMutableData *)outStream;
- (void)alterTieHeight:(int)addHeight;
- (void)alterTieYOffset:(int)addOffset;
- (void)alterTieStartX:(int)addOffset;
- (void)alterTieEndX:(int)addOffset;
- (int)tieHeight;
- (int)tieYOffset;
- (int)tieStartXOffset;
- (int)tieEndXOffset;
- (BOOL)accBracket;
- (void)toggleAccBracket;
- (BOOL)noteBracket;
- (void)toggleNoteBracket;
- (void)setNoteVelocity:(int)newVel;
- (void)setRelDuration:(float)newRelDur;
- (int)velocity;
- (float)midiDuration;
- (float)relDur;
- (void)setIsMuted:(BOOL)yesOrNo;
- (BOOL)isMuted;
- (void)saveXPos;
- (int) dotHor;
- (int) dotVert;
- (void)setDotHor:(int)newHor;
- (void)setDotVert:(int)newVert;
- (void)reinstateTuplet:(NWTuplet *)newTuplet;
- (void)setTremoloValue:(int)trem;
- (void)drawNoteBracket; 
- (void)shiftTieHeight:(int)addHeight;
- (void)alterTieYOffset2:(int)addOffset;
- (int)tieYOffset2;
- (void)toggleFicta;
- (void)setFicta:(BOOL)yesOrNo;
- (void)drawFictaAcc;
- (void)drawNormalAcc;
- (int)getKeySigAccidental;

- (void)setHasArticulation:(BOOL)yesOrNo;
- (void)setTiedToID:(int)newID;
- (void)setLedgersOn:(BOOL)yesOrNo;
- (void)setLastSteps:(int)lSteps;
- (void)setTieHeight:(int)tH;
- (void)setTieYOffset:(int)tY;
- (void)setTieStartXOffset:(int)tX;
- (void)setTieEndXOffset:(int)tX;
- (void)setAccBracket:(BOOL)yesOrNo;
- (void)setNoteBracket:(BOOL)yesOrNo;
- (void)setTieYOffset2:(int)tY;
- (int)accFromKeyNum;

- (void)passArticulation:(id)articImage;

- (void)buildGuido:(NSMutableString *)stream;
- (void)buildGuidoTrem:(NSMutableString *)stream;
- (int)getDenominator:(float)dur;
- (int)getNumerator:(float)dur;
- (void)buildSal:(NSMutableString *)stream;
- (void)calcGuidoDuration:(int *)num :(int *)denom :(int)dots;
- (NSRect)getTieEraseRect;
- (float)hHeadWidth;
- (void)drawStem:(float)x1Pos :(float)y1Pos :(float)height;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)setTransInterval:(int)tVal;
- (void)addTransInterval:(int)tVal;
- (int)transInterval;
- (void)rotateAccidental:(int)dir;

- (void)setGlissTo:(id)image;
- (void)setGlissFrom:(id)image;
- (void)setStartsGliss:(BOOL)yesOrNo;
- (void)setEndsGliss:(BOOL)yesOrNo;
- (int)glissToID;
- (void)setGlissToID:(int)newID;
- (void)findGlisses;
- (void)setGlissType:(int)gType;
- (int)glissType;
- (void)drawGliss;
- (float)accStartX;
- (NSRect)getGlissToEraseRect;
- (NSRect)getGlissFromEraseRect;
- (void)drawShortGliss:(float)startSteps;
- (id)glissTo;
- (id)glissFrom;
- (BOOL)startsGliss;
- (BOOL)endsGliss;
- (int)glissEndOffset;
- (int)glissStartOffset;
- (void)setGlissStartOffset:(int)newOff;
- (void)setGlissEndOffset:(int)newOff;
- (void)incrementGlissStart:(int)plusOrMinus;
- (void)incrementGlissEnd:(int)plusOrMinus;
// 1.932
- (void)addFermata:(id)ferm;
- (void)addFermataSoft:(id)ferm;
- (id)fermata;
- (void)removeFermata;
- (BOOL)hasFermata;
- (void)freeFermata;
- (void)setFermata:(id)ferm;
- (void)setHasFermata:(BOOL)yesOrNo;
- (void)passFermata:(id)ferm;
- (void)passImageBounds:(NSRect)ib;
- (void)setDottedTie:(BOOL)yesOrNo;
- (BOOL)dottedTie;
- (void)drawShortDottedTie;
- (void)checkCrossPageGliss;
- (void)setFullDuration:(float)newDur;
- (id)convertToGraphicNote;
- (id)convertToRegularNote;

- (void)makeExtendedNote:(id)matrix;
- (void)forceExtendedNote:(id)matrix;
- (ExtendedData *)getExtendedData;
- (BOOL)isExtendedNote;
- (void)setIsExtendedNote:(BOOL)yesOrNo;
- (void)setExtendedData:(ExtendedData *)data;
- (void)removeExtendedNote;
- (void)drawExtendedInfo;
- (void)setManualDot:(BOOL)yesOrNo;
- (BOOL)manualDot;
- (int)calcDotVertPos;
- (void)drawWideLedgers;
- (void)drawExtraChordStem;
- (int)calcNAAcc:(int)acc;
- (int)antescofoPitch;
#ifdef SMART_SLUR
- (void)setHasSlur:(BOOL)yesOrNo;
- (void)passSlur:(NWSmartSlur *)theSlur;
- (BOOL)hasSlur;
- (void)setSlur:(NWSmartSlur *)theSlur;
- (void)clearSlur;
- (NWSmartSlur *)slurObject;
- (void)saveIDDuringCopy;
- (int)saveID;
- (void)setSaveID:(int)sID;
- (void)adjustToStaffWithoutSlurs;
- (void)setWasInSlur:(NWSmartSlur *)oldSlur;
- (NWSmartSlur *)wasInSlur;
#endif
- (void)setGlissLineType:(int)gType;
- (int)glissLineType;
- (void)setHasAntescofoData:(BOOL)yesOrNo;
- (BOOL)hasAntescofoData;
- (void)setAntescofoData:(NSString *)newString;
- (NSString *)antescofoData;

- (NWTuplet *)tupletImage2;	
- (void)setTupletImage2:(NWTuplet *)t;
- (BOOL)drawsTuplet2;
- (void)setDrawsTuplet2:(BOOL)dt;
- (int)tuplet2;
- (void)setTuplet2:(int)t2;
- (int)inTimeOf2;
- (void)setInTimeOf2:(int)it2;
- (void)reinstateTuplet2:(NWTuplet *)newTuplet;
- (void)buildOM:(NSMutableString *)stream;
- (void)adjustEightTone:(float) alterInterval;
- (void)halveDuration;
- (void)doubleDuration;
- (int)calculateTrillInterval;
- (void)setFivosID:(int)newID;
- (int)fivosID;
- (void)setDrawsDuration:(BOOL)yesOrNo;
- (BOOL)drawsDuration;
- (void)calculateDuration;
- (NSRect)getDurationEraseRect;
- (void)setXBarEnd:(float)xPos;
- (void)setYBarEnd:(float)yPos;
- (void)setMeasureNum2:(int)mNum2;
- (int)measureNum2;
- (float)xBarEnd;
- (float)yBarEnd;
- (void)drawDuration;
- (float)graceNoteSlurBelow;
- (float)graceNoteSlurAbove;

- (GFWDData *)getGFWDData;
- (BOOL)isGFWDNote;
- (void)setIsGFWDNote:(BOOL)yesOrNo;
- (BOOL)isMainGFWDNote;
- (void)setIsMainGFWDNote:(BOOL)yesOrNo;
- (void)setGFWDData:(GFWDData *)data;
- (int)lastSteps;
- (void)drawPartialDurationBarFrom:(int)mNum;

- (void)setTremoloBeam:(NWTremoloBeam *)tb;
- (NWTremoloBeam *)tremoloBeam;
- (void)setTremoloBeamTo:(id)image;
- (void)setTremoloBeamFrom:(id)image;
- (void)setStartsTremoloBeam:(BOOL)yesOrNo;
- (void)setEndsTremoloBeam:(BOOL)yesOrNo;
- (int)tremoloBeamToID;
- (void)setTremoloBeamToID:(int)newID;
- (void)findTremoloBeam;
- (id)tremoloBeamTo;
- (id)tremoloBeamFrom;
- (BOOL)startsTremoloBeam;
- (BOOL)endsTremoloBeam;
- (BOOL)isAWholeNote;
- (float)accidentalWidth;
- (BOOL)accAdjusted;
- (void)setAccAdjusted:(BOOL)yesOrNo;
- (BOOL)isAccAdjusted;
- (void)resetAccAdjust:(BOOL)yesOrNo;
- (void)forceSelected:(BOOL)val;

- (char)getXMLPitchName;
- (float)getXMLAlter;
- (int)getXMLOctave;
- (void)writeNoteTypeTo:(NSMutableString *)stream;
- (void)writeAccidentalTo:(NSMutableString *)stream;
- (void)buildXMLNote:(float)mStart :(int)voice :(int)staff :(BOOL)inChord to:(NSMutableString *)stream;
- (void)writeTimeModTo:(NSMutableString *)stream;
- (void)writeTupletNoteTypeTo:(NSMutableString *)stream;
- (void)writeNotationsTo:(NSMutableString *)stream;
- (void)writeNestedNoteTypeTo:(NSMutableString *)stream;
- (void)writeTieTo:(NSMutableString *)stream;
- (void)writeNoteHeadTo:(NSMutableString *)stream;
- (void)writeSlurTo:(NSMutableString *)stream;
- (void)writeOrnamentsTo:(NSMutableString *)stream;
- (void)writeTechnicalsTo:(NSMutableString *)stream;
- (float)getXMLNoteDuration;
- (float)calcDur;
- (void)writeTiedTo:(NSMutableString *)stream;
- (void)writeSlideTo:(NSMutableString *)stream;

- (void)alterTremStartX:(int)addOffset;
- (void)alterTremEndX:(int)addOffset;
- (void)alterTremYOffset:(int)addOffset;
- (void)alterTremYOffset2:(int)addOffset;
- (int)tremYOffset;
- (int)tremYOffset2;
- (int)tremStartXOffset;
- (int)tremEndXOffset;
- (void)setTremYOffset:(int)tY;
- (void)setTremYOffset2:(int)tY;
- (void)setTremStartXOffset:(int)tX;
- (void)setTremEndXOffset:(int)tX;
- (void)drawMedLedgers;
- (void)drawCustomHead:(int)whichHead :(float)xPos :(float)yPos :(int)dir;
- (BOOL)shouldShiftLedgers:(int)hType;
- (float)furthestLeftPosition;
- (NWTimeSig *)checkForTieTimeSig;
- (void)fixVelocity;
- (void)setConTimbreID:(int)ct;
- (int)conTimbreID;

/*******************************/
- (NWFermata *)getPlayableOrnament;
- (BOOL)hasPlayableOrnament;
- (void)calculateOrnament:(OrnamentStruct)orn;
- (int)calculateOrnIntervalAbove:(int)ornType with:(NWFermata *)theFermata;
- (int)calculateOrnIntervalBelow:(int)ornType with:(NWFermata *)theFermata;
- (BOOL)isPlayableTremoloBeam;
/*******************************/
- (int)omDuration;
- (BOOL)hasCustomHead;
- (void)drawNeumeLedger:(float)xPos :(float)yPos :(float)lineHeight :(float)yBot :(float)yTop;
- (void)setTuningValue:(int)v;
- (int)tuningValue;
- (int)calcAdjustedPitch:(int)originalKeyNote;
- (void)calcAccSimple;
- (void)checkTiedSelection:(BOOL)state;
@end
