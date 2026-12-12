/************************************************************************/
/************************************************************************/
/*                  NOTEABILITY TO NOTEWRITER CONVERSION                     */
/************************************************************************/
/************************************************************************/

#import "NWdefs.h"

GlobalFileData	GlobalData;
PageFileData	PageData;
PageOffsetData	PageOffset;
NoteWriterImage	Image;

short	PointSize = 32;

PrintRecord hPrint = {
	0x0003,0x0000,0x0048,0x0048,0x0000,0x0000,0x02DA,0x0228,0xFFE1,0xFFE2, 
	0x02F9,0x0246,0x0347,0x0528,0x03FC,0x0002,0x0000,0x0048,0x0048,0x0000, 
	0x0000,0x02DA,0x0228,0x0001,0x0000,0x0064,0x0000,0x0001,0x0001,0x0101, 
	0x0000,0x0001,0x270F,0x0001,0x0001,0x0000,0x0000,0x0000,0x0000,0x0000,
	0x0000,0x0002,0x0019,0x0190,0x0000,0x0000,0x0040,0x0000,0x0000,0x0000, 
	0x0000,0x0001,0x0000,0x0000,0x0000,0x0000,0x0000,0x0000,0x0000,0x0000 };
/**************************************/
void convertPageDataToLittle(PageFileData *pd)
{
	int i;
	for (i = 0; i < StdArraySize+1; i++) {
		pd->StaffPosition[i] =  EndianU16_NtoB(pd->StaffPosition[i]);
	}
	for (i = 0; i < StdArraySize; i++) {
		pd->BraceData[i] =  EndianU16_NtoB(pd->BraceData[i]);
	}
	pd->CRPos =  EndianU16_NtoB(pd->CRPos);
	pd->Indent =  EndianU16_NtoB(pd->Indent);
	pd->StaffWidth =  EndianU16_NtoB(pd->StaffWidth);
	pd->TotalStaves =  EndianU16_NtoB(pd->TotalStaves);
	pd->PageWidth =  EndianU16_NtoB(pd->PageWidth);
	pd->PageHeight =  EndianU16_NtoB(pd->PageHeight);
	pd->OutsideRect.top =  EndianU16_NtoB(pd->OutsideRect.top);
	pd->OutsideRect.left =  EndianU16_NtoB(pd->OutsideRect.left);
	pd->OutsideRect.bottom =  EndianU16_NtoB(pd->OutsideRect.bottom);
	pd->OutsideRect.right =  EndianU16_NtoB(pd->OutsideRect.right);
	pd->ScrollDisplay.top =  EndianU16_NtoB(pd->ScrollDisplay.top);
	pd->ScrollDisplay.left =  EndianU16_NtoB(pd->ScrollDisplay.left);
	pd->ScrollDisplay.bottom =  EndianU16_NtoB(pd->ScrollDisplay.bottom);
	pd->ScrollDisplay.right =  EndianU16_NtoB(pd->ScrollDisplay.right);
	for (i = 0; i < StdArraySize; i++) {
		pd->GuideListH[i] =  EndianU16_NtoB(pd->GuideListH[i]);
		pd->GuideListV[i] =  EndianU16_NtoB(pd->GuideListV[i]);
	}
	pd->MaxData1 =  EndianU16_NtoB(pd->MaxData1);
	pd->MaxData =  EndianU16_NtoB(pd->MaxData);
	pd->SegmentSize =  EndianU16_NtoB(pd->SegmentSize);
}
/**************************************/
void convertGlobalDataToLittle(GlobalFileData *data)
{
	int i;
	for (i = 0; i < StdArraySize+1; i++) {
		data->StaffPosition[i] =  EndianU16_NtoB(data->StaffPosition[i]);
	}
	for (i = 0; i < StdArraySize; i++) {
		data->BraceData[i] =  EndianU16_NtoB(data->BraceData[i]);
	}
	data->CRPos =  EndianU16_NtoB(data->CRPos);
	data->Indent =  EndianU16_NtoB(data->Indent);
	data->StaffWidth =  EndianU16_NtoB(data->StaffWidth);
	data->TotalStaves =  EndianU16_NtoB(data->TotalStaves);
	data->PageWidth =  EndianU16_NtoB(data->PageWidth);
	data->PageHeight =  EndianU16_NtoB(data->PageHeight);
	data->OutsideRect.top =  EndianU16_NtoB(data->OutsideRect.top);
	data->OutsideRect.left =  EndianU16_NtoB(data->OutsideRect.left);
	data->OutsideRect.bottom =  EndianU16_NtoB(data->OutsideRect.bottom);
	data->OutsideRect.right =  EndianU16_NtoB(data->OutsideRect.right);
	data->ScrollDisplay.top =  EndianU16_NtoB(data->ScrollDisplay.top);
	data->ScrollDisplay.left =  EndianU16_NtoB(data->ScrollDisplay.left);
	data->ScrollDisplay.bottom =  EndianU16_NtoB(data->ScrollDisplay.bottom);
	data->ScrollDisplay.right =  EndianU16_NtoB(data->ScrollDisplay.right);
	data->Dummy =  EndianU16_NtoB(data->Dummy);
	data->MSVersion =  EndianU16_NtoB(data->MSVersion);
	data->StartStaff =  EndianU16_NtoB(data->StartStaff);
	data->EndStaff =  EndianU16_NtoB(data->EndStaff);
	data->KeySignature =  EndianU16_NtoB(data->KeySignature);
	for (i = 0; i < StdArraySize+1; i++) {
		data->ClefData[i] =  EndianU16_NtoB(data->ClefData[i]);
		data->BraceType[i] =  EndianU16_NtoB(data->BraceType[i]);
	}
	data->MaxPages =  EndianU16_NtoB(data->MaxPages);
}
/**************************************/
void convertNWImageToLittle(NoteWriterImage *image)
{

	image->RoutineCode = EndianU16_NtoB(image->RoutineCode);
	image->DSSpecial.Value = EndianU16_NtoB(image->DSSpecial.Value);
	image->Mouse1.Loc.v = EndianU16_NtoB(image->Mouse1.Loc.v);
	image->Mouse1.Loc.h = EndianU16_NtoB(image->Mouse1.Loc.h);
	image->Mouse2.Loc.v = EndianU16_NtoB(image->Mouse2.Loc.v);
	image->Mouse2.Loc.h = EndianU16_NtoB(image->Mouse2.Loc.h);
	image->Mouse3.Loc.v = EndianU16_NtoB(image->Mouse3.Loc.v);
	image->Mouse3.Loc.h = EndianU16_NtoB(image->Mouse3.Loc.h);
}

/************************************************************************/
static void KHWrite(NSMutableData *s, char *buffer, long size)
{
    [s appendBytes:buffer length:size];
}
/************************************************************************/
void WriteGlobalData(NSMutableData *outStream)
{
#if __LITTLE_ENDIAN__
	convertGlobalDataToLittle(&GlobalData);
#endif
    KHWrite(outStream, (char *)&GlobalData, sizeof(GlobalFileData));
}
/************************************************************************/
void WritePrintData(NSMutableData *outStream)
{
   KHWrite(outStream, (char *)hPrint, sizeof(PrintRecord));
}
/************************************************************************/
void WritePageOffset(NSMutableData *outStream)
{
#if __LITTLE_ENDIAN__
	PageOffset.PGlobalTop =  EndianU16_NtoB(PageOffset.PGlobalTop);
	PageOffset.PGlobalLeft =  EndianU16_NtoB(PageOffset.PGlobalLeft);
#endif
    KHWrite(outStream, (char *)&PageOffset, sizeof(PageOffsetData));
}
/************************************************************************/
void WritePageData(NSMutableData *outStream)
{
#if __LITTLE_ENDIAN__
	convertPageDataToLittle(&PageData);
#endif
    KHWrite(outStream, (char *)&PageData, sizeof(PageFileData));
}
/************************************************************************/
void WriteNWData(NoteWriterImage *theImage, NSMutableData *outStream)
{
#if __LITTLE_ENDIAN__
	convertNWImageToLittle(theImage);
#endif
    KHWrite(outStream, (char *)theImage, sizeof(NoteWriterImage));
    numImages++;
}
/************************************************************************/
void writeTextData(NSMutableData *outStream, char *theText, int tLength)
{
    KHWrite(outStream, (char *)theText, tLength);
    numImages--;
}
/************************************************************************/
/************************************************************************/
void KHSetRect (Rect *destRect, short lRect, short tRect, short rRect, short bRect)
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
	GlobalData.CRPos = GlobalData.Indent = GlobalData.StartStaff = NW_INCH * .5;
	GlobalData.StaffWidth = NW_INCH * 8;
	GlobalData.TotalStaves = 0;
	GlobalData.PageWidth = NW_INCH * 8.5;
	GlobalData.PageHeight = NW_INCH * 11;
	GlobalData.Dummy = 1;
	GlobalData.MSVersion = CurrentNWVersion;
	GlobalData.EndStaff = NW_INCH * 8;
	GlobalData.KeySignature = Cmajor;
	KHSetRect(&GlobalData.OutsideRect, OSRectL, OSRectT, OSRectR, OSRectB);
	KHSetRect(&GlobalData.ScrollDisplay, SDRectL, SDRectT, SDRectR, SDRectB);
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
	KHSetRect(&PageData.OutsideRect, OSRectL, OSRectT, OSRectR, OSRectB);
	KHSetRect(&PageData.ScrollDisplay, SDRectL, SDRectT, SDRectR, SDRectB);
	PageData.MaxData = DefaultBufferSize;
	PageData.SegmentSize = 0;
}
/************************************************************************/
/************************************************************************/
void ClearImage(void)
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
/************************************************************************/
/************************************************************************/
void NWNullImage(NSMutableData *outStream)
{
        ClearImage();
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/****************************      STAVES         ***********************/
/************************************************************************/
void writeNWStaff(short X1, short Y1, short X2, NSMutableData *outStream)
{	
        ClearImage();
        gStaffNum++;
        Image.RoutineCode = StaffCode;
        Image.DSSpecial.Value = gStaffNum;		/* Global Staff Number */
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        Image.Mouse2.Loc.v = Y1;
        Image.Mouse2.Loc.h = X2;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWSmallStaff(short X1, short Y1, short X2, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = SmallStaffCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        Image.Mouse2.Loc.v = Y1;
        Image.Mouse2.Loc.h = X2;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/******************************      CLEFS        ***********************/
/************************************************************************/
void writeNWTClef(short X1, short Y1, NSMutableData *outStream)
{	
		ClearImage();
        Image.RoutineCode = TCCode;
        Image.Mouse1.Loc.v = Y1 + (PointSize / 2);
        Image.Mouse1.Loc.h = X1 + (PointSize / 8);	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWAClef(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = ACLCode;
        Image.Mouse1.Loc.v = Y1 + (PointSize / 2);
        Image.Mouse1.Loc.h = X1 + (PointSize / 8);	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWTNClef(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = TNCCode;
        Image.Mouse1.Loc.v = Y1 + (PointSize / 2);
        Image.Mouse1.Loc.h = X1 + (PointSize / 8);	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWBClef(short X1, short Y1, NSMutableData *outStream)
{	
		ClearImage();
        Image.RoutineCode = BCCode;
        Image.Mouse1.Loc.v = Y1 + (PointSize / 2);
        Image.Mouse1.Loc.h = X1 + (PointSize / 8);	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWSTClef(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = STCCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1 + (PointSize / 8);	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWSAClef(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = SACCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1 + (PointSize / 8);	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWSTNClef(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = STNCCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1 + (PointSize / 8);	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWSBClef(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = SBCCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1 + (PointSize / 8);	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/******************************     BARLINES      ***********************/
/************************************************************************/
void writeNWBarline (short X1, short Y1, short Y2, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = BLCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X1;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWDBarline (short X1, short Y1, short Y2, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = DBLCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1 - PointSize / 8;
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X1 - PointSize / 8;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************    TIME SIGNATURES    *************************/
/************************************************************************/
void writeNWTimeSig (short X1,short Y1,short Num,short Denom, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = TimeSigCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        Image.Mouse3.Loc.v = Num;
        Image.Mouse3.Loc.h = Denom;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWCutTime (short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = CutTimeCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWCommonTime (short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = CommonTimeCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/*****************************     RESTS     ****************************/
/************************************************************************/
void writeNWWholeRest (short X1,short Y1, Boolean DotFlag, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = RWCode;
        if (DotFlag) {
                Image.DSSpecial.Value = AddDotCode;}
        Image.Mouse1.Loc.v = Y1 - (PointSize / 4);
        Image.Mouse1.Loc.h = X1;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWHalfRest (short X1,short Y1, Boolean DotFlag, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = RHCode;
        if (DotFlag) {
                Image.DSSpecial.Value = AddDotCode;}
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWQuarterRest (short X1, short Y1, Boolean DotFlag, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = RQCode;
        if (DotFlag) {
                Image.DSSpecial.Value = AddDotCode;}
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWEighthRest (short X1, short Y1, Boolean DotFlag, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = RECode;
        if (DotFlag) {
                Image.DSSpecial.Value = AddDotCode;}
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWSixteenthRest (short X1, short Y1, Boolean DotFlag, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = RSICode;
        if (DotFlag) {
                Image.DSSpecial.Value = AddDotCode;}
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWThirtySecondRest (short X1, short Y1, Boolean DotFlag, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = RTSCode;
        if (DotFlag) {
                Image.DSSpecial.Value = AddDotCode;}
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWSixtyFourthRest (short X1, short Y1, Boolean DotFlag, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = RSFCode;
        if (DotFlag) {
                Image.DSSpecial.Value = AddDotCode;}
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWWholeDashRest (short X1, short Y1, Boolean DotFlag, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = RWDCode;
        if (DotFlag) {
                Image.DSSpecial.Value = AddDotCode;}
        Image.Mouse1.Loc.v = Y1 + PointSize / 4;
        Image.Mouse1.Loc.h = X1;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWHalfDashRest(short X1, short Y1, Boolean DotFlag, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = RHDCode;
        if (DotFlag) {
                Image.DSSpecial.Value = AddDotCode;}
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
/************************************************************************/
/**************************      NOTES       ****************************/
/************************************************************************/
void AllNotes(short X1, short Y1, short Y2, Boolean DotFlag, short AccType, short AccPos, short StaffAssoc, NSMutableData *outStream)
{	
 #if __LITTLE_ENDIAN__	
       if (AccType != NWNoAccidental) {
                Image.DSSpecial.Bytes[1] = (char)((AccPos * 10) + AccType); }
        if (DotFlag) {
                Image.DSSpecial.Bytes[0] = (char)AddDotCode; 
		}
#else 
       if (AccType != NWNoAccidental) {
                Image.DSSpecial.Bytes[0] = (char)((AccPos * 10) + AccType); }
        if (DotFlag) {
                Image.DSSpecial.Bytes[1] = (char)AddDotCode; 
		}
#endif	
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X1;
        Image.Mouse3.Loc.h = StaffAssoc;
}
/************************************************************************/
/************************************************************************/
void writeNWDWhole(short X1, short Y1, short Y2, Boolean DotFlag,
        short AccType, short AccPos, short StaffAssoc, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = DWCode;
        Image.Mouse3.Loc.v = WasQuarter;
        AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc, outStream);
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWWhole(short X1, short Y1, short Y2, Boolean DotFlag, short AccType,
        short AccPos, short StaffAssoc, NSMutableData *outStream)

{	ClearImage();
        Image.RoutineCode = WCode;
        Image.Mouse3.Loc.v = WasQuarter;
        AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc, outStream);
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWHalf(short X1, short Y1, short Y2, Boolean DotFlag, short AccType,
        short AccPos, short StaffAssoc, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = HCode;
        Image.Mouse3.Loc.v = WasQuarter;
        AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc, outStream);
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWQuarter(short X1, short Y1, short Y2, Boolean DotFlag,
        short AccType, short AccPos, short StaffAssoc, short WasValue, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = QCode;
        Image.Mouse3.Loc.v = WasValue;
        AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc, outStream);
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWEighth(short X1, short Y1, short Y2, Boolean DotFlag,
        short AccType, short AccPos, short StaffAssoc, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = ECode;
        Image.Mouse3.Loc.v = WasEighth;
        AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc, outStream);
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWSixteenth(short X1, short Y1, short Y2, Boolean DotFlag,
        short AccType, short AccPos, short StaffAssoc, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = SICode;
        Image.Mouse3.Loc.v = WasSixteenth;
        AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc, outStream);
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWThirtySecond(short X1, short Y1, short Y2, Boolean DotFlag,
        short AccType, short AccPos, short StaffAssoc, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = TSecCode;
        Image.Mouse3.Loc.v = WasThirtySecond;
        AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc, outStream);
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWSixtyFourth(short X1, short Y1, short Y2, Boolean DotFlag,
        short AccType, short AccPos, short StaffAssoc, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = SFTCode;
        Image.Mouse3.Loc.v = WasSixtyFourth;
        AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc, outStream);
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWXNote(short X1, short Y1, short Y2, Boolean DotFlag, short AccType,
        short AccPos, short StaffAssoc, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = XNoteCode;
        Image.Mouse3.Loc.v = WasQuarter;
        AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc, outStream);
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWGraceNote(short X1, short Y1, short Y2, Boolean DotFlag, short AccType,
        short AccPos, short StaffAssoc, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = GraceCode;
        Image.Mouse3.Loc.v = WasQuarter;
        AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc, outStream);
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWDiamond(short X1, short Y1, short Y2, Boolean DotFlag, short AccType,
        short AccPos, short StaffAssoc, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = DiaCode;
        Image.Mouse3.Loc.v = WasQuarter;
        AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc, outStream);
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWSDiamond(short X1, short Y1, short Y2, Boolean DotFlag, short AccType,
        short AccPos, short StaffAssoc, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = SDiaCode;
        Image.Mouse3.Loc.v = WasQuarter;
        AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc, outStream);
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWGBNote(short X1, short Y1, short Y2, Boolean DotFlag, short AccType,
        short AccPos, short StaffAssoc, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = GBNoteCode;
        Image.Mouse3.Loc.v = WasQuarter;
        AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc, outStream);
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/**************************      FLAGS       ****************************/
/************************************************************************/
void NWSingleFlag(short X1, short Y1, short Y2, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = SFlagCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X1;
        Image.Mouse3.Loc.v = WasEighth;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWDoubleFlag(short X1, short Y1, short Y2, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = DFlagCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X1;
        Image.Mouse3.Loc.v = WasSixteenth;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWTripleFlag(short X1, short Y1, short Y2, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = TFlagCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X1;
        Image.Mouse3.Loc.v = WasThirtySecond;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWQuadrupleFlag(short X1, short Y1, short Y2, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = QFlagCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X1;
        Image.Mouse3.Loc.v = WasSixtyFourth;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWStem(short X1, short Y1, short Y2, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = StemCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X1;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
/************************************************************************/
/**************************     DYNAMICS     ****************************/
/************************************************************************/
void writeNWFFFF(short X1,short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = FFFFCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWFFF(short X1,short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = FFFCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWFF(short X1,short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = FFCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWF(short X1,short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = FCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWMF(short X1,short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = MFCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWMP(short X1,short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = MPCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWP(short X1,short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = PCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWPP(short X1,short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = PPCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWPPP(short X1,short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = PPPCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWPPPP(short X1,short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = PPPPCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWFP(short X1,short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = FPCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWSFZ(short X1,short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = SFZCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWSF(short X1,short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = SFCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************     SLURS AND TIES     ************************/
/************************************************************************/
void writeNWSlur(short X1, short Y1, short X2, short Y2, short X3,short Y3, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = SlurCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X2;	
        Image.Mouse3.Loc.v = Y3;
        Image.Mouse3.Loc.h = X3;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWTie(short X1, short Y1, short X3, int tDir, NSMutableData *outStream)
{
        short Y2 = ((X3 - X1) / NWTIE_DIV) + NWTIE_ADD;
        short X2 = ((X3 - X1) / HALF) + X1;
        if  (Y2 > NWTIE_MIN) Y2 = NWTIE_MIN;
        if (tDir == UP) Y2 = Y1 - Y2;
        else Y2 = Y1 + Y2; 		
        ClearImage();
        Image.RoutineCode = TieCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X2;	
        Image.Mouse3.Loc.v = Y1;
        Image.Mouse3.Loc.h = X3;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/**************************    ACCIDENTALS   ****************************/
/************************************************************************/
void writeNWDSharp(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = DSHCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWSharp(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = SHCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWNatural(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = NCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWFlat(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = FLCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWDFlat(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = DFLCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWGraceDSharp(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = GDSCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWGraceSharp(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = GSCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWGraceNatural(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = GNCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWGraceFlat(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = GFLCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWGraceDFlat(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = GDFCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWQuarterFlat(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = FL1Code;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWQuarterSharp(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = SH1Code;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWThreeQuarterSharp(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = SH3Code;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWSmallDSharp(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = TQDSharpCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWSmallSharp(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = TQSharpCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWSmallNatural(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = TQNaturalCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWSmallFlat(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = TQFlatCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWSmallDFlat(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = TQDFlatCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
/************************************************************************/
/************************************************************************/
void StoreNumAsAscii(int Number)
{
        Str255 theString = {0,0,0,0};
        sprintf((char *)theString,"%d", Number);
#if __LITTLE_ENDIAN__
		Image.Mouse3.Bytes[1] = theString[0];
		Image.Mouse3.Bytes[0] = theString[1];
		Image.Mouse3.Bytes[3] = theString[2];
		Image.Mouse3.Bytes[2] = theString[3];
#else		
        int i;
        for (i = 0; i < 4 && theString[i]; i++) {
                Image.Mouse3.Bytes[i] = theString[i];
        }
#endif
}
/************************************************************************/
/************************************************************************/
void writeNWText (short x1, short y1, short x2, short y2, short tSize,
        short tLength, short tFont, short tFace, short tJust, NSMutableData *outStream)
{	ClearImage();
        y1 += tSize * NWTEXT_ADJUST;			/* adjust for NW draw down */
        Image.RoutineCode = NewTextCode;
        Image.Mouse1.Loc.h = x1;
        Image.Mouse1.Loc.v = y1;
        Image.Mouse2.Loc.h = x2;
        Image.Mouse2.Loc.v = y2;
        WriteNWData(&Image, outStream);
        ClearImage();
        Image.RoutineCode =(short)(tSize * .75);/* ascent = 3/4 size */
        Image.DSSpecial.Value = tSize;			/* lineheight */
        Image.Mouse1.Loc.v = tJust;				/* justification */
        Image.Mouse1.Loc.h = tLength;			/* teLength */
        Image.Mouse2.Loc.v = tFont;				/* font number helvetica is 20 */
        Image.Mouse2.Loc.h = tFace;				/* face 0 is plain */
        Image.Mouse3.Loc.v = NW_TEXTSRC;		/* text mode  is always copy */
        Image.Mouse3.Loc.h = tSize;				/* text size */
        WriteNWData(&Image, outStream);
}
/************************************************************************/
void writeNWOldText (short x1,short y1, short pSize, int Number, NSMutableData *outStream)
{	
        ClearImage();
        Image.RoutineCode = OldTextCode;
        Image.DSSpecial.Value = pSize;
        Image.Mouse1.Loc.h = x1;
        Image.Mouse1.Loc.v = y1;
        StoreNumAsAscii(Number);
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
/************************************************************************/
void writeNWTimeSigNumbers(short X1, short Y1, short Number, NSMutableData *outStream)
{
        ClearImage();
        Image.RoutineCode = NumCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        StoreNumAsAscii((int)Number);
        WriteNWData(&Image, outStream);
        }
/************************************************************************/
/************************************************************************/
void writeNWMeasuresRest(short X1, short Y1, short X2, short Number, NSMutableData *outStream)
{
        ClearImage();
        Image.RoutineCode = MeRestCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        Image.Mouse2.Loc.v = Y1;
        Image.Mouse2.Loc.h = X2;
        StoreNumAsAscii((int)Number);
        WriteNWData(&Image, outStream);
        }
/************************************************************************/
/************************************************************************/
/************************************************************************/
/**************************   ARTICULATION   ****************************/
/************************************************************************/
void writeNWSigna(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = SignaCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWRepeat(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = RepeatCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWComma(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = CommaCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWPedOff(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = PedOffCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWTremSingle(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = Trem1Code;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWTremDouble(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = Trem2Code;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWTremTriple(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = Trem3Code;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWAccent(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = ACCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWHatAccentAbove(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = HatCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWHatAccentBelow(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = Hat2Code;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWTenuto(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = TenutoCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWDotTenuto(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = DotTenutoCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWTenutoDot(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = TenutoDotCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWCoda(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = CodaCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWDownBow(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = DBCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWFermataAbove(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = FermCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWFermataBelow(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = FermuCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWGraceFlag(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = GFSCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWGraceInBrackets(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = GBRCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWGuitarTab(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = GTRCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWLaisserVib(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = LVCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWMordent(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = MordCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWHarmonic(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = OCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWPedal(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = PedCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWUpBow(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = UBCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWTurn(short X1, short Y1, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = TurnCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWDots(short X1, short Y1, short NumDots, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = DotCode;
        Image.DSSpecial.Value = NumDots;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWLedgersUp(short X1, short Y1, short NumLedgers, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = LedgerUCode;
        Image.DSSpecial.Value = NumLedgers;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWLedgersDown(short X1, short Y1, short NumLedgers, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = LedgerDCode;
        Image.DSSpecial.Value = NumLedgers;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWRepeatStart(short X1, short Y1, short Y2, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = RepeatFCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWRepeatEnd(short X1, short Y1, short Y2, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = RepeatBCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWCurlyBrace(short X1, short Y1, short Y2, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = CBrace1Code;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWStraightBrace(short X1, short Y1, short Y2, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = BraceCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWArpeggio(short X1, short Y1, short Y2, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = ArpCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X1;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWTrill(short X1, short Y1, short X2, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = TrillCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        Image.Mouse2.Loc.v = Y1;
        Image.Mouse2.Loc.h = X2;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void NWSlash(short X1, short Y1, short X2, short Y2, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = SlashCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X2;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWCrescendo(short X1,short Y1, short X2,short Y2, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = CrescCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X2;	
        WriteNWData(&Image, outStream);
}

/************************************************************************/
/************************************************************************/
void writeNWOctaveAbove(short X1,short Y1,short X2, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = OctACode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        Image.Mouse2.Loc.v = Y1;
        Image.Mouse2.Loc.h = X2;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWOctaveBelow(short X1,short Y1,short X2, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = OctBCode;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        Image.Mouse2.Loc.v = Y1;
        Image.Mouse2.Loc.h = X2;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWBracketAbove(short X1,short Y1,short X2,short Y2,short Number, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = BracketACode;
        Image.DSSpecial.Value = Number;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X2;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWBracketBelow(short X1, short Y1, short X2, short Y2, short Number, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = BracketBCode;
        Image.DSSpecial.Value = Number;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X2;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
/************************************************************************/
/**************************     GRAPHICS     ****************************/
/************************************************************************/
void writeNWCurve(short X1, short Y1, short X2, short Y2, short X3, short Y3, short Thickness, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = CurveCode;
        Image.DSSpecial.Value = Thickness;	
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X2;	
        Image.Mouse3.Loc.v = Y3;
        Image.Mouse3.Loc.h = X3;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWLine(short X1, short Y1, short X2, short Y2, short Thickness, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = DrawLineCode;
        Image.DSSpecial.Value = Thickness;	
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X2;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWOval(short X1, short Y1, short X2, short Y2, short Thickness, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = DrawOvalCode;
        Image.DSSpecial.Value = Thickness;	
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X2;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
/************************************************************************/
void writeNWRect(short X1, short Y1, short X2, short Y2, short Thickness, NSMutableData *outStream)
{	ClearImage();
        Image.RoutineCode = DrawRectCode;
        Image.DSSpecial.Value = Thickness;	
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X2;	
        WriteNWData(&Image, outStream);
}
/************************************************************************/
void writeNWSingleBeam(short X1, short Y1, short X2, short Y2, short num,
        short dir, NSMutableData *outStream)
{	
        ClearImage();
        Image.RoutineCode = BeamUCode;
        Image.DSSpecial.Value = num;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X2;
        Image.Mouse3.Loc.h = dir;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
void writeNWMasterBeam(short X1, short Y1, short X2, short Y2, short num,
        short dir, NSMutableData *outStream)
{	
        ClearImage();
        Image.RoutineCode = MultBeamCode;
        Image.DSSpecial.Value = num;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X2;
        Image.Mouse3.Loc.h = dir;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
void writeNWSubBeam(short X1, short Y1, short X2, short Y2, short num,
        short dir, NSMutableData *outStream)
{	
        ClearImage();
        Image.RoutineCode = SubBeamCode;
        Image.DSSpecial.Value = num;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X2;
        Image.Mouse3.Loc.h = dir;
        WriteNWData(&Image, outStream);
}
/************************************************************************/
void writeNWGraceBeam(short X1, short Y1, short X2, short Y2, short num,
        short dir, NSMutableData *outStream)
{	
        ClearImage();
        Image.RoutineCode = GBCode;
        Image.DSSpecial.Value = num;
        Image.Mouse1.Loc.v = Y1;
        Image.Mouse1.Loc.h = X1;	
        Image.Mouse2.Loc.v = Y2;
        Image.Mouse2.Loc.h = X2;
        Image.Mouse3.Loc.h = dir;
        WriteNWData(&Image, outStream);
}
/************************************************************************/


