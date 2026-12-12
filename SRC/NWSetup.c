/************************************************************************/
/************************************************************************/
/*              	              NWSETUP.C                             */
/************************************************************************/
/************************************************************************/
//#include <stdio.h>
//#include "NWdefs.h"
//#include "NWGlobals.h"
//#include "NWImages.h"

/************************************************************************/
void SetRect (Rect *destRect, short lRect, short tRect, short rRect, short bRect)
{
	destRect->top = tRect;
	destRect->left = lRect;
	destRect->bottom = bRect;
	destRect->right = rRect;
}
/************************************************************************/
void ClearGlobalData(int NumPages)
{
int		i;
	for (i=0 ; i<=StdArraySize-1 ; i++) {
		GlobalData.BraceData[i] = 0;
		GlobalData.StaffPosition[i] = 0;
		GlobalData.ClefData[i] = 0;
		GlobalData.BraceType[i] = 0;
	}
	GlobalData.CRPos = GlobalData.Indent = GlobalData.StartStaff 
		= NW_INCH * .5;
	GlobalData.StaffWidth = NW_INCH * 8;
	GlobalData.TotalStaves = 0;
	GlobalData.PageWidth = NW_INCH * 8.5;
	GlobalData.PageHeight = NW_INCH * 11;
	GlobalData.Dummy = 1;
	GlobalData.MSVersion = CurrentNWVersion;
	GlobalData.EndStaff = NW_INCH * 8;
	GlobalData.KeySignature = Cmajor;
	SetRect(&GlobalData.OutsideRect, OSRectL, OSRectT, OSRectR, OSRectB);
	SetRect(&GlobalData.ScrollDisplay, SDRectL, SDRectT, SDRectR, SDRectB);
	GlobalData.MaxPages = (short)NumPages;
	PageOffset.PGlobalTop = 0;
	PageOffset.PGlobalLeft = 0;
}
/************************************************************************/
/************************************************************************/
void ClearPageData()
{
	int		i;
	for (i=0 ; i<=StdArraySize-1 ; i++) {
		PageData.BraceData[i] = 0;
		PageData.StaffPosition[i] = 0;
		PageData.GuideListH[i] = 0;
		PageData.GuideListV[i] = 0;
	}
	PageData.CRPos = GlobalData.CRPos;
	PageData.Indent = GlobalData.Indent;
	PageData.StaffWidth = GlobalData.StaffWidth;
	PageData.TotalStaves = GlobalData.TotalStaves;
	PageData.PageWidth = GlobalData.PageWidth;
	PageData.PageHeight = GlobalData.PageHeight;
	SetRect(&PageData.OutsideRect, OSRectL, OSRectT, OSRectR, OSRectB);
	SetRect(&PageData.ScrollDisplay, SDRectL, SDRectT, SDRectR, SDRectB);
	PageData.MaxData = DefaultBufferSize;
	PageData.SegmentSize = 0;
}
/************************************************************************/
/************************************************************************/
void ClearImage()
{
	Image.RoutineCode = 0;
	Image.DSSpecial.Value = 0;
	Image.Mouse1.Loc.v = 0;
	Image.Mouse1.Loc.h = 0;	
	Image.Mouse2.Loc = Image.Mouse1.Loc;
	Image.Mouse3.Loc = Image.Mouse1.Loc;
}
/************************************************************************/
void SetGlobalStaves(short sArray[])
{
	register int i;
	for (i = 0; i < MAX_STAVES; i++) {
		GlobalData.StaffPosition[i] = sArray[i];
	}
}
/************************************************************************/
void SetGlobalBraceData(short bData[])
{
	register int i;
	for (i = 0; i < MAX_STAVES; i++) {
		GlobalData.BraceData[i] = bData[i];
	}
}
/************************************************************************/
void SetGlobalClefs(short cData[])
{
	register int i;
	for (i = 0; i < MAX_STAVES; i++) {
		GlobalData.ClefData[i] = cData[i];
	}
}
/************************************************************************/
void SetGlobalBraceType(short btData[])
{
	register int i;
	for (i = 0; i < MAX_STAVES; i++) {
		GlobalData.BraceType[i] = btData[i];
	}
}
/************************************************************************/
void SetPageStaves(short sData[])
{
	register int i;
	for (i = 0; i < MAX_STAVES; i++) {
		PageData.StaffPosition[i] = sData[i];
	}
}
/************************************************************************/
void SetPageBraceData(short bData[])
{
	register int i;
	for (i = 0; i < MAX_STAVES; i++) {
		PageData.BraceData[i] = bData[i];
	}
}
/************************************************************************/
void SetPageSize(int pHeight, int pWidth)
{
	PageData.PageWidth = GlobalData.PageWidth = (short)pWidth;
	PageData.PageHeight = GlobalData.PageHeight = (short)pHeight;
}
/************************************************************************/
void SetPageMargins(int lMargin, int rMargin)
{
	GlobalData.Indent = GlobalData.StartStaff = (short)lMargin;
	PageData.Indent = (short)lMargin;
	GlobalData.EndStaff = (short)rMargin;
	GlobalData.StaffWidth = PageData.StaffWidth = (short)rMargin;
	GlobalData.CRPos = PageData.CRPos = (short)(lMargin + NW_HALF_INCH); 
}
/************************************************************************/
void SetTotalStaves(int numStaves)
{
	GlobalData.TotalStaves = PageData.TotalStaves = (short)numStaves;
}
/************************************************************************/
void SetNWKeySig(int kSig)
{
	GlobalData.KeySignature = (short)kSig;
}
/************************************************************************/
