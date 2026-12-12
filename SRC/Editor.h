/*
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
 */

/************ 
CONTENTS OF FILE:	interface for Editor (subClass of Object)
*************/
@class ScoreView;
@class Controller;
@class Transposer;
@class TupletData;
@class SlurData;
@class SpatialTimeView;
/*********************************************************************/
@interface Editor:NSObject
/*********************************************************************/
{
	Transposer *transposer;
//    NSMutableArray *mInfoCopy;
}
@property (nonatomic, assign) Controller *controller;

/*********************************************************************/
- (id)init;
- (BOOL)allNotesUp:(NSMutableArray *)imageList;
- (BOOL)allNotesSameDirection:(NSMutableArray *)imageList;
- (void)setController:(Controller *)theController;
- (void)changeImageSize:(float)newSize;
- (int)calcSteps:(int)oldClef :(int)oldSteps :(int)newClef;
- (void)setRedrawMeasures:(NSMutableArray *)imageList;
- (void)setRedrawMeasures:(NSMutableArray *)imageList inScore:(id)score;
- (void)redrawBeam:(NWBeam *)beam;
- (void)adjustMovedImages:(NSMutableArray *)imageList;
- (void)flipSelectedStems;
- (void)flipSelectedTies;
- (id)firstNote:(NSMutableArray *)imageList;
- (id)firstNoteOrLute:(NSMutableArray *)imageList;
- (void)sortNotes:(NSMutableArray *)noteList;
- (void)removeImagesFromMeasures:(NSMutableArray *)imageList;
- (void)transferImages:(NSMutableArray *)oldList :(NSMutableArray *)newList toVoice:(int)vNum;
- (void)recreateChords:(NSMutableArray *)oldList :(NSMutableArray *)noteList;
- (void)beamNotes;
- (void)removeNextTie:(NWNote *)theImage :(NSMutableArray *)iList :(NSMutableArray *)rList;
- (void)editEnharmonic:(int)dir;
- (void)editUnbeamNotes;
- (void)editBeamOnBeat;
- (void)editInsertRests;
- (void)editAddAccidental:(int)whichAcc;
- (void)editHideTuplets;
- (void)editFormTuplet;
- (void)editFlipTuplet;
- (void)editShowRatio;
- (void)editHideBracket;
- (void)editShowLedgers;
- (void)editShowStems;
- (void)editShowAccBrackets;
- (void)editSwallowTies;
- (NSMutableArray *)swallowTies:(NSMutableArray *)imageList;
- (void)editDoTranspose;
- (void)editTieNotes;
- (void)doTies:(NSMutableArray *)imageList;
- (void)editUntieNotes;
- (Transposer *)transposer;
- (void)checkClefPositions:(NSMutableArray *)imageList;
- (void)collectAllImagesBeginning:(int)mNum :(float)bPos;
- (void)shiftAllImages:(NSMutableArray *)imageList by:(float)deltaDur;
- (void)collectImagesFrom:(int)startM;
- (void)adjustImagesFrom:(int)startM;
- (int)findInsertMeasure:(int)mNum :(float *)difference inScore:(id)score;
- (void)adjustImagesInMeasure:(int)mNum;
- (void)truncateImagesFrom:(int)startM to:(int)endM;
- (void)recalcBeamsFrom:(int)startM to:(int)endM;
- (void)checkTiesInMeasure:(int)mNum;
- (void)splitNote:(id)note by:(float)afterDur;
- (void)doSplit:(id)theImage :(float)firstDur :(float)secondDur;
- (void)doCut;
- (void)doCopy;
- (void)doCopyAll;
- (void)nACopy;
- (void)allCopy;
- (void)doPaste;
- (void)doPasteOver;
- (void)doPasteExact;
- (void)doDelete;
- (void)deleteImagesFrom:(int)sVoice :(int)eVoice for:(float)deltaBeats;
- (void)deleteFrom:(int)sVoice :(int)sMeas :(float)sBeat to:(int)eVoice :(int)eMeas 	
	:(float)eBeat;
- (void)deleteFrom:(int)sMeas :(float)sBeat to:(int)eMeas :(float)eBeat 
	except:(NSMutableArray *)cList;
- (void)pasteImages:(NSMutableArray *)imageList;
- (float)calcPasteOverDimension:(NSMutableArray *)imageList :(int *)sVoice :(int *)eVoice;
- (void)freeImageList:(NSMutableArray *)imageList;
- (float)countDurFrom:(int)sMeas :(float)startBeat to:endImage inScore:(ScoreView *)theScore;
- (float)calcDurFrom:(int)sMeas :(float)sBeat to:(int)eMeas :(float)eBeat inScore:(ScoreView *)theScore;
- (void)setDeltaBeats:(NSMutableArray *)imageList;
- (void)calcFromDeltaBeats:(NSMutableArray *)imageList;
- (id)findFirstNote:(NSMutableArray *)imageList;
- (float)calcNewPos:(int *)stMeasure with:(float)addDist;
- (void)removeTimeSig:(NSMutableArray *)imageList;
- (void)removeTimeSigOnly:(NSMutableArray *)imageList;
- (NSMutableArray *)buildCopyOf:(NSMutableArray *)imageList;
- (void)recreateTies:(NSMutableArray *)imageList;
- (void)cleanEditList;
- (BOOL)isUnique :image :(NSMutableArray *)nList :(NSMutableArray *)buildList;
- (BOOL)newChord :image :(NSMutableArray *)nList :(NSMutableArray *)buildList;
- (void)adjustNotesToNewClef:(int)newClef;
- (void)removeArticulations;
- (void)addArticulations:(int)which :(int)pos :(int)distance;
- (void)changeArticulations:(int)pos :(int)distance;
- (void)alterGraphics:(int)method :(NSColor *)lineGray :(NSColor *)fillGray 
	:(NSColor *)textGray;
- (void)setGraphics:image :(int)method :(NSColor *)lGray :(NSColor *)fGray
	:(NSColor *)tGray;
- (void)changeLyrics:newFont;
- (void)linkLyrics;
- (void)doSingleLink;
- (void)extendUnderscore;
- (void)doForceAccidental;
- (void)doUnforceAccidental;
- (void)editForceSharpFlat;
- (void)smartSlur;
- (float)findMidYAbove:(NSMutableArray *)imageList :(float *)midX;
- (float)findMidYBelow:(NSMutableArray *)imageList :(float *)midX;
- (void)checkDeltaRatio:(float)x1 :(float)x2 :(float)x3 :(float *)y1 :(float)y2 
	:(float *)y3;
- (void)recalcGraphic:(NWGraphics *)image inScore:(id)score;
- (void)recalcSlur:(NWSlur *)image inScore:(id)score;
- (void)recalcRest:(NWRest *)rest inScore:(id)score;
- (BOOL)isScalar:(NSMutableArray *)imageList;
- (void)doSingleSlur;
- (void)insertImage:(id)image at:(int)calcMeasure :(float)bPos on:(int)newStaffNum;
- (void)doInsertion;
- (void)doShift:(float)distance :(int)direction :(int)which;
- (void)clearShiftWithSelected:(float)distance;
- (void)clearShiftWithAll:(float)distance;
- (void)switchVoice:(int)stemDir;
- (int)calcForce:(int)stemDir;
- (void)doChangeStaff;
- (void)doBuildGraceChord;
- (void)doBuildChord;
- (void)editAddDot;
- (void)editRemoveDot;
- (void)changeRhythmTo:(int)newRhythm;
- (void)changeNoteheadTo:(int)newHead;
- (void)editRemoveTuplet;
- (void)doShiftAccidental:(int)leftOrRight;
- (void)doShiftDot:(int)whichDir;
- (void)doChangeSpacing:(int)whichStaves :(int)whichSystems :(float)distance;
- (void)changeThisStaff:(int)whichSystems :(float)distance;
- (void)changeAllStaves:(int)whichSystems :(float)distance;
- (void)changeBelowSystem:(int)whichSystems :(float)distance;
- (void)changeStavesAndSystem:(int)whichSystems :(float)distance;
- (void)doAddSlash;
- (void)doRemoveSlash;
- (void)exactPasteImages:(NSMutableArray *)imageList;
- (void)directInsertImage:(id)image at:(int)calcMeasure :(float)calcPos 
	on:(int)newStaffNum inScore:(id)pasteScore;
- (void)directInsert:(id)image at:(int)calcMeasure :(float)calcPos 
	on:(int)newStaffNum inScore:(id)pasteScore;
- (void)exactPasteImages:(NSMutableArray *)imageList inScore:(id)whichScore onGNum:(int)gNum;
- (void)editBeamGroups;
- (void)editTieGroups;
- (void)doSingleBeam;
- (void)recreateBeams:(NSMutableArray *)imageList;
- (void)recalcNote:(id)note on:(NWStaff *)staff inScore:(id)score;
- (void)buildChords:(NSMutableArray *)oldList :(NSMutableArray *)newList;
- (BOOL)checkForExistingChord:(id )image :(NSMutableArray *)newList;
- (void)addToExistingChord:newImage :oldImage;
- (id)buildChordFrom:oldImage :addImage;
- (void)recreateTuplets:(NSMutableArray *)imageList;
- (void)addTrem:(int)tremType;
- (void)adjustTrem:(int)whichDir;
- (void)forceTrem:(int)tremType;
- (void)removeTrem;
- (void)savePasteOffset:(NSMutableArray *)imageList inScore:(ScoreView *)originalScore;
- (float)calcDeltaBeat:(id)image;
- (void)alterLines:(int)lType :(int)dashedType;
- (void)alterLineWidth:(float)lWidth;
- (NSData *)copyTIFFInside:(NSRect)eRect;
- (NSData *)copyPICTInside:(NSRect)eRect;
- (void)extractPartFrom:(id)oldScore to:(id)partScore :(int)oldGNum :(int)nStaves :mInfoCopy 
	at:(float)newSize;
- (void)extractPartMultFrom:(NSMutableArray *)scoreList to:(id)partScore :(int)oldGNum :(int)nStaves 
	:oldMInfo at:(float)newSize;
- (void)changeImageSize:(NSMutableArray *)imageList by:(float)mult;
- (void)compressMRest:(int)fMeasure :(int)lMeasure in:(id)whichScore :(int)gNum;
- (void)buildMRest:(int)sNum :(int)eNum :(id)whichScore :(System *)system :(int)gNum;
- (void)buildWholeRest:(int)mNum :(id)whichScore :(int)gNum;
- (void)makeNoBarlineAt:(int)mNum :(id)whichScore;
- (void)editBuildMRests;
- (void)unlinkLyrics;
- (void)removeUnderscoreFromLyrics;
- (void)doStemFlip:image inScore:(id)theScore;
- (void)buildBeamWith:(NSMutableArray *)bList;
- (void)editMergeNotes;
- (void)doMerge:(NSMutableArray *)imageList;
- (void)mergeTheseNotes:(NSMutableArray *)mergeList;
- (void)mergeTheseRests:(NSMutableArray *)mList;
- (void)addGlobalTextInScore:(id)oldScore except:(int)gNum :(int)nStaves;
- (void)performTranspose:(NSMutableArray *)imageList :(int)interval;
- (void)arrowMove:(int)whichArrow;
- (void)adjustImage:(id)theImage byArrow:(int)whichArrow;
- (void)editAlignHorizontal;
- (void)editAlignVertical;
- (id)buildScoreWith:(NSMutableArray *)imageList;
- (void)changeBelowThisStaff:(int)whichSystems :(float)distance;
- (void)crescendoFrom:(int)startVel to:(int)endVel;
- (void)setRelDurs:(NSMutableArray *)imageList;
- (void)doSwitchTo:(int)vNum :(int)stemDir with:(id)image inScore:(id)score;
- (void)change:(id)image toStaff:(NWStaff *)newStaff;
- (void)editRemoveClef;
- (void)editShowNoteBrackets;
- (void)editToggleGraphics;
- (void)addPreviousNote:(NSMutableArray *)imageList;
- (void)recreateBeamsSameScore:(NSMutableArray *)imageList;
- (void)recreateTupletsSameScore:(NSMutableArray *)imageList;
- (void)doChangeVoice;
- (void)extractPasteImages:(NSMutableArray *)imageList inScore:(id)whichScore onGNum:(int)gNum;
- (void)extractInsertImage:(id)image at:(int)calcMeasure :(float)calcPos 
	on:(int)newStaffNum inScore:(id)pasteScore;
- (void)extractNote:(id)note on:(NWStaff *)staff inScore:(id)score;
- (void)extractRest:(NWRest *)rest inScore:(id)score;
- (void)editToggleFicta;
- (void)checkLyrics:(NSMutableArray *)imageList;
- (void)doShowAccidental;
- (void)doHideAccidental;
- (void)doCrescThickness:(int)thickness;
- (void)beamOnBeatUsing:(NSMutableArray *)nList inScore:(ScoreView *)score;
- (BOOL)isCompleteTuplet:(id)image :(int)whichBeat :(float)bSize;
- (void)formTupletsOnBeatUsing:(NSMutableArray *)nList;
- (void)doSingleSlurWith:(NSMutableArray *)nList;
- (void)doSingleBeamWith:(NSMutableArray *)origList;
- (void)setEraseRect:(NSMutableArray *)imageList inScore:(ScoreView *)score;
- (void)doAdjustStems:(int)whichDir;
- (void)resetBeams:(NSMutableArray *)imageList;
- (void)resetStaffTypesIn:(id)pastScore with:(id)oldScore :(int)oldGNum :(int)nStaves;
- (void)resetStaffTypesMultIn:(id)partScore with:(id)scoreList :(int)oldGNum :(int)nStaves;
- (void)editAssociateToStaff;
- (NSData *)copyPDFInside:(NSRect)eRect;
- (NSData *)copyEPSInside:(NSRect)eRect;
- (void)editTransposePlayback;
- (void)editCancelTranspose;
- (void)rotateAccidental:(int)dir;
- (void)editorFillAcross:(int)numTimes;
- (void)editorFillDown:(int)numTimes;
- (void)pasteImages:(NSMutableArray *)imageList startingAt:(int)sMeasure :(float)newBPos :(int)startStaff;
/**************************/
/***************************/
- (void)editorGlissNotes:(int)type :(int)lType;
- (void)doGliss:(NSMutableArray *)imageList :(int)type :(int)lType;
- (void)editorChangeGliss:(int)type;
- (void)recreateGliss:(NSMutableArray *)imageList;
- (void)editorRemoveGliss;
- (void)recreateChordsGuido:(NSMutableArray *)oldList :(NSMutableArray *)noteList;
- (void)editConvertNotes;
- (id)createRestFromNote:(NWNote *)image;
- (void)editConvertRests;
- (id)createNoteFromRest:(id)image;
- (void)editFilterImages:(id)typeMatrix :(int)pc1 :(int)pc2 :(int)pco1 :(int)pco2;
/***************************/
- (void)editAddFermata:(int)type :(int)pos :(int)dist :(int)horOff :(NSTextView *)text :(int)acc;
- (void)editRemoveFermata;
- (void)editChangeFermata:(int)pos :(int)dist :(int)horOff;
- (void)makeSelected:(NSMutableArray *)list :(BOOL)yesOrNo;
- (void)reverseRemoveImagesFromMeasures:(NSMutableArray *)imageList;
- (void)editFormTabSlur:(int)stemOption;
- (void)editFormTabTie:(int)stemOption;
- (void)doTabSlurWith:(NSMutableArray *)imageList :(int)stemOption;
- (void)editMakeTiesDashed;
- (void)editMakeTiesSolid;
- (void)setTabRelDurs:(NSMutableArray *)imageList;
- (void)recalcNoteSafe:(id)note on:(NWStaff *)staff inScore:(id)score;
- (void)doTabTieWith:(NSMutableArray *)imageList :(int)stemOption;
- (float)calcExDurFrom:(int)sMeas :(float)sBeat to:(int)eMeas :(float)eBeat inScore:(ScoreView *)theScore;
- (void)adjustMovedImage:(id)image;
- (BOOL)checkNotePositions:(id)savedNote :(id)checkNote;
- (void)shiftArticulations:(int)direction;
- (void)resetStems:(NSMutableArray *)noteList;
- (void)editRemoveAllRests;
- (NSPoint)findHighestPoint:(NSMutableArray *)imageList :(float)y1 :(float)y2;
- (NSPoint)findLowestPoint:(NSMutableArray *)imageList :(float)y1 :(float)y2;
- (void)editConvertToGraphic;
- (void)editConvertFromGraphic;
- (void)swapImages:(id)oldImage :(id)newImage inScore:theScore;
- (void)editStraightenTuplets;
#ifdef SMART_SLUR
- (void)reconnectSlursIn:(NSMutableArray *)imageList with:(NSMutableArray *)noteList;
- (void)reconnectSlurs:(NSMutableArray *)imageList;
#endif
- (void)editBuildCresc;
- (void)editBuildDecresc;
- (NWGraphics *)createCresc:(float)x1 :(int)mNum1 :(float)x2 :(int)mNum2 :(int)staffNum inScore:(ScoreView *)score;
- (void)doPasteAndSelect;
- (void)removeSmartSlursFromList:(NSMutableArray *)inList;
- (void)doSmartSlurWith:(NSMutableArray *)imageList;
- (void)editShowRests;
- (void)adjustNestedTuplets:(NSMutableArray *)pasteList;
- (void)formNestedTupletUsing:(int)baseTuplet :(int)baseInTimeOf :(int)nestedTuplet :(int)nestedInTimeOf;
- (void)makeNestedTuplet:(NSMutableArray *)tupletList inScore:(ScoreView *)score :(int)tuplet :(int)inTime;
- (void)makeBaseTuplet:(NSMutableArray *)tupletList inScore:(ScoreView *)score :(int)tuplet :(int)inTime;
- (BOOL)checkValidBeam:(NSMutableArray *)bList;
- (NSData *)newCopyTIFFInside:(NSRect)eRect;
- (NSData *)newCopyPICTInside:(NSRect)eRect;
//- (NSData *)runScript;
- (void)doHalfRhythm;
- (void)doDoubleRhythm;
- (void)quickUnbeam:(id)image;
- (float)calcXPositionStartingAt:(int *)mNum :(float)bPos with:(float)beatDistance inScore:(ScoreView *)theScore;
- (void)editShowNoteRatio;
- (void)forceTupletData:(TupletData *)tupletData on:(NSMutableArray *)noteList;
- (void)editFormNestedTuplet;
- (void)resetStemsFromData:(NSMutableArray *)noteList;
- (void)doFixedSingleBeamWith:(NSMutableArray *)origList;
- (void)doVariableSingleBeamWith:(NSMutableArray *)origList;
- (void)doSmartSlurWith:(NSMutableArray *)imageList andData:(SlurData *)slurData;
- (void)checkFullMeasureRest:(NWRest *)rest inScore:(ScoreView *)score;
- (void)createGlissFrom:(NSMutableArray *)imageList;
- (void)createFingeredTremFrom:(NSMutableArray *)imageList;
- (void)recreateTremoloBeam:(NSMutableArray *)imageList;
- (void)adjustNotes:(id)image1 :(id)image2 with:(float)bDif;
- (void)createTremoloBeams:(NSMutableArray *)eList :(int)numBeams;
- (void)clearTremoloBeamsFrom:(NSMutableArray *)eList;
- (void)editExpandMeasureRests:(NSMutableArray *)eList;
- (void)expandMRestUsing:(NWGraphics *)mRest;
- (void)expandMRestStarting:(int)mNum;
- (void)stretchMeasureRests:(int)mNum1 :(int)mNum2;
- (void)removeMRestsInMeasureNum:(int)mNum;
- (void)reInstateBarlineAt:(int)mNum :(id)whichScore;
- (float)calcNewPosGrace:(int *)stMeasure with:(float)addDist;
- (void)editBuildTrill;
- (void)editBuildLine;
- (void)editBuildOctava;
- (void)editBuildOctavaBasso;
- (void)editBuildPedal;
- (void)editBuildPedalStart;
- (void)editBuildPedalEnd;
- (void)editBuildPedalMidEnd;
- (NWGraphics *)createTrill:(float)x1 :(int)mNum1 :(float)x2 :(int)mNum2 :(int)staffNum inScore:(ScoreView *)score;
- (NWGraphics *)createOctava:(float)x1 :(int)mNum1 :(float)x2 :(int)mNum2 :(int)staffNum inScore:(ScoreView *)score;
- (NWGraphics *)createOctavaBasso:(float)x1 :(int)mNum1 :(float)x2 :(int)mNum2 :(int)staffNum inScore:(ScoreView *)score;
- (NWGraphics *)createLine:(float)x1 :(int)mNum1 :(float)x2 :(int)mNum2 :(int)staffNum inScore:(ScoreView *)score;
- (NWGraphics *)createPedal:(float)x1 :(int)mNum1 :(float)x2 :(int)mNum2 :(int)staffNum inScore:(ScoreView *)score withType:(int)pType;
- (int)calcStepsBelow:(float)x1 :(int)mNum1 :(float)x2 :(int)mNum2 :(int)staffNum inScore:(ScoreView *)score;
- (void)forceNestedTupletData:(TupletData *)tupletData on:(NSMutableArray *)noteList;
- (void)doForceTies:(NSMutableArray *)imageList;
- (float)calcNewPosApprox:(int *)stMeasure with:(float)addDist;
- (void)spatialPaste:(ScoreView *)inScore;
- (void)buildBeatPosArray:(ScoreView *)theScore :(int)startMeasure :(float)startBeat :(int)staffNum :(NSMutableArray *)beatPosArray :(NSMutableArray *)actualBeatArray;
- (void)mapPasteList:(NSMutableArray *)pArray :(int)startMeasure :(float)startBeat :(int)staffNum :(ScoreView *)score into:(NSMutableArray *)beatPosArray and:(NSMutableArray *)actualBeatArray;
- (NSInteger)findIndexOfBeat:(float)pasteOffset in:(NSMutableArray *)actualBeatArray;
- (void)createFingeredTremFrom:(NSMutableArray *)imageList withNum:(int)tremNum;
- (void)adjustTimeSigPositions:(NSMutableArray *)pArray :(SpatialTimeView *)stv;
- (NSData *)newCopyPDFInside:(NSRect)eRect with:(PrintCanvas *)pc;
- (NSData *)newCopyEPSInside:(NSRect)eRect with:(PrintCanvas *)pc;
- (NSData *)newCopyPDFInsideWithGraphic:(NSRect)eRect with:(PrintCanvas *)pc fileType:(int)whichFile;
- (BOOL)singleNoteSlur:(NSMutableArray *)array;
- (void)editSlurLastNote;
- (void)editBuildArpeggio;
- (void)doNAPasteAt:(int)mNum :(float)bPos :(int)sNum;
- (void)doPasteExactAt:(int)mNum :(float)bPos :(int)sNum;
- (void)exactPasteImages:(NSMutableArray *)imageList at:(int)mNum :(float)beatPos :(int)sNum;
- (NWImage *)findTrueFirstNote:(NSMutableArray *)imageList;
- (NWImage *)findTrueLastNote:(NSMutableArray *)imageList;
- (void)editBuildNewPedal:(int)pType;

- (void)convertToCypher:(NSMutableArray *)eList inKey:(int)key;
- (NWCypher *)createNewCypherUsing:(id)image inKey:(int)key;
- (void)doDeleteWithList:(NSMutableArray *)imageList;
- (void)resetExtensions:(NSMutableArray *)array;
- (void)checkForCypherChords:(NSMutableArray *)array;
- (void)tieCypherNotes:(NSMutableArray *)eList;
- (void)addPreviousCypher:(NSMutableArray *)imageList;
- (void)convertToWestern:(NSMutableArray *)eList;
- (void)deleteAllImagesInScore:(ScoreView *)score;
- (void)exactPasteImages:(NSMutableArray *)imageList inScore:(ScoreView *)score;
- (void)doSingleBeamWith:(NSMutableArray *)origList inScore:(ScoreView *)score;
- (void)exactPasteImagesFromBeginning:(NSMutableArray *)imageList inScore:(ScoreView *)score;
- (void)convertToWesternFromAncient:(NSMutableArray *)eList;
- (void)convertToAncient:(NSMutableArray *)eList;
- (NWAncient *)createNewAncientUsing:(id)image;
- (void)convertToCyperFromAncient:(NSMutableArray *)eList;
- (void)savePasteOffset:(NSMutableArray *)imageList starting:(int)startM inScore:(ScoreView *)originalScore;
- (void)removeImagesFromScore:(int)startM;
- (void)newAdjustImagesFrom:(int)startM;
- (void)editBuildLineWithType:(int)lType :(BOOL)hasDash;
- (NWGraphics *)createLine:(float)x1 :(int)mNum1 :(float)x2 :(int)mNum2 :(int)staffNum :(int)lType :(BOOL)hasDash inScore:(ScoreView *)score;
-  (void)deselectEditList;

- (void)editSetTuning:(int)cents;
- (void)editClearTuning;
- (void)editCleanupPart:(NSInteger)whichPart;
- (void)arrowMoveOctave:(int)whichArrow;
@end


