/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2004  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
#ifndef NW_H
#define NW_H

extern void PSInit( void );
extern void FBchar(int aChar, float fSize);
extern void PSStaff(float x1, float y1, float x2, float pSize);
extern void PSOneStaff(float x1, float y1, float x2, float pSize);
extern void PSTwoStaff(float x1, float y1, float x2, float pSize);
extern void PSThreeStaff(float x1, float y1, float x2, float pSize);
extern void PSFourStaff(float x1, float y1, float x2, float pSize);
extern void PSSixStaff(float x1, float y1, float x2, float pSize);
extern void PSPianoBrace(float x1, float y1, float x2, float y2, float pSize);
extern void PSReversePianoBrace(float x1, float y1, float x2, float y2, float pSize);
extern void PSDottedBarline(float x1, float y1, float x2, float y2, float pSize);
extern void PSDrawBeam(float x1, float y1, float x2, float y2, float height);
extern void PSSlur(float x1, float y1, float midX, float midY, float x4, float y4, float pSize, float thick);
extern void PSCurve(float x1, float y1, float x2, float y2, float x3, float y3, float width);
extern void PSDrawTS(float x1, float y1, int num, int denom, float pSize, int font);
extern void PSDrawTuplet(float x1, float y1, float pSize, int tupletValue);
extern void PSDrawRatio(float x1, float y1, float pSize, int tupletValue, int inTimeOf);
extern void PSDownArrow(float midX, float midY);
extern void PSLeftArrow(float midX, float midY);
extern void PSRightArrow(float midX, float midY);
extern void PSspikeAbove(float x1, float y1, float pSize);
extern void PSspikeBelow(float x1, float y1, float pSize);
extern void PSFillOval(float w, float h, float x, float y);
extern void PSFrameOval(float w, float h, float x, float y, float width);
extern void PSDrawCresc(float x1, float y1, float x2, float y2, float pSize);
extern void PSTrill(float x1, float y1, float x2, float pSize, int font);
extern void PSOctavaAbove(float x1, float y1, float x2, float pSize, int font);
extern void PSSetDotted(float pSize);
extern void PSOctavaBelow(float x1, float y1, float x2, float pSize, int font);
extern void PSArpeggio(float x1, float y1, float y2, float pSize, int font);
extern void PSMeasureRest(float x1, float y1, float x2, float pSize, int num, int font);
extern void PSStartArrow(float left, float top, float bottom);
extern void PSEndArrow(float right, float top, float bottom);
extern void drawControlPoint(float xPos, float yPos, float pSize);
extern void clearControlPoint(float xPos, float yPos, float pSize);
extern void PSDrawTrem(float x1, float y1, float pSize, int num);
extern void PSMaxBox(float x, float y, float w, float h, float pSize);
extern void PSMaxBeat(float x, float y, float bPos, float pSize);
extern void PSArrowLine(float x1, float y1, float x2, float y2, float pSize, float width);
extern void PSDoubleArrowLine(float x1, float y1, float x2, float y2, float pSize, float width);
extern void PSGliss(float x1, float y1, float x2, float y2, float pSize, int font);
extern void PSGlissArrow(float x1, float y1, float x2, float y2, float pSize, int font);
extern void PSBracketSingle(float x1, float y1, float x2, float y2, float pSize, float width);
extern void PSBracketSingleUp(float x1, float y1, float x2, float y2, float pSize, float width);
extern void PSEvanAbove(float x1, float y1, float x2, float y2, float pSize, float width);
extern void PSEvanBelow(float x1, float y1, float x2, float y2, float pSize, float width);
extern void PSBracketAbove(float x1, float y1, float x2, float y2, float pSize, float width);
extern void PSBracketBelow(float x1, float y1, float x2, float y2, float pSize, float width);
extern void PSTupletAbove(float x1, float y1, float x2, float y2, float pSize, float width);
extern void PSTupletBelow(float x1, float y1, float x2, float y2, float pSize, float width);
extern void PSPianoDownUp(float x1, float y1, float x2, float y2, float pSize, float width);
extern void PSPianoStart(float x1, float y1, float x2, float y2, float pSize, float width);
extern void PSPianoEnd(float x1, float y1, float x2, float y2, float pSize, float width);
extern void PSFirstEnding(float x1, float y1, float x2, float pSize, float width);
extern void PSSecondEnding(float x1, float y1, float x2, float pSize, float width);
extern void PSNoEnding(float x1, float y1, float x2, float pSize, float width);
extern void PSOtherEnding(float x1, float y1, float x2, float pSize, float width);
/**********************************/
extern void PSUpTriangleHead(float x1, float y1, float pSize);
extern void PSDownTriangleHead(float x1, float y1, float pSize);
extern void PSUpArrowHead(float x1, float y1, float pSize);
extern void PSDownArrowHead(float x1, float y1, float pSize);
extern void PSCSDiamondHead(float x1, float y1, float pSize);
extern void PSCDiamondHead(float x1, float y1, float pSize);
extern void PSXNoteHead(float x1, float y1, float pSize);
extern void PSInhaleHead(float x1, float y1, float pSize);
extern void PSExhaleHead(float x1, float y1, float pSize);
extern void PSMTupletAbove(float x1, float y1, float x2, float y2, float pSize);
extern void PSMTupletBelow(float x1, float y1, float x2, float y2, float pSize);
extern void PSBrackDSharp(float x1, float y1, float pSize);
extern void PSBrackSharp(float x1, float y1, float pSize);
extern void PSBrackSharpNat(float x1, float y1, float pSize);
extern void PSBrackNat(float x1, float y1, float pSize);
extern void PSBrackNatNat(float x1, float y1, float pSize);
extern void PSBrackFlat(float x1, float y1, float pSize);
extern void PSBrackFlatNat(float x1, float y1, float pSize);
extern void PSBrackDFlat(float x1, float y1, float pSize);
extern void PSBrackTQSharp(float x1, float y1, float pSize);
extern void PSBrackQSharp(float x1, float y1, float pSize);
extern void PSBrackQFlat(float x1, float y1, float pSize);
extern void PSBrackTQFlat(float x1, float y1, float pSize);
extern void PSQuarterFlat(float x1, float y1, float pSize);
extern void PSThreeQuarterFlat(float x1, float y1, float pSize);
extern void PSQuarterSharp(float x1, float y1, float pSize);
extern void PSThreeQuarterSharp(float x1, float y1, float pSize);
extern void PSPatchChange(float x1, float y1, float pSize, int num);
extern void PSBrace(float x1, float y1, float y2, float pSize);
extern void PSBraceEnd(float x1, float y1, float y2, float pSize);
extern void PSSystemDivider(float x1, float y1, float x2, float pSize);
extern void PSStaffButton(float x1, float y1);
extern void PSSpineButton(float x1, float y1);
extern void PSBarlineButton(float x1, float y1);
extern void PSDrawBreve(float x1, float y1, float pSize);
extern void PSConductor(float x1, float tStaff, float x2);
extern void PSnewSlur(float x0, float y0, float xmax, float ymax, float x3, float y3, float pSize, float thick);

#endif NW_H
