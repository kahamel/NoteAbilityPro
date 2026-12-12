
/************************************************************************/
/************************************************************************/
void NWNullImage()
{
	ClearImage();
	WriteNWData(&Image);
}
/************************************************************************/
/****************************      STAVES         ***********************/
/************************************************************************/
void writeNWStaff(short X1, short Y1, short X2)
{	
	ClearImage();
	gStaffNum++;
	Image.RoutineCode = StaffCode;
	Image.DSSpecial.Value = gStaffNum;		/* Global Staff Number */
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	Image.Mouse2.Loc.v = Y1;
	Image.Mouse2.Loc.h = X2;
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWSmallStaff(short X1, short Y1, short X2)
{	ClearImage();
	Image.RoutineCode = SmallStaffCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	Image.Mouse2.Loc.v = Y1;
	Image.Mouse2.Loc.h = X2;
	WriteNWData(&Image);
}
/************************************************************************/
/******************************      CLEFS        ***********************/
/************************************************************************/
void writeNWTClef(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = TCCode;
	Image.Mouse1.Loc.v = Y1 + (PointSize / 2);
	Image.Mouse1.Loc.h = X1 + (PointSize / 8);	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWAClef(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = ACLCode;
	Image.Mouse1.Loc.v = Y1 + (PointSize / 2);
	Image.Mouse1.Loc.h = X1 + (PointSize / 8);	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWTNClef(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = TNCCode;
	Image.Mouse1.Loc.v = Y1 + (PointSize / 2);
	Image.Mouse1.Loc.h = X1 + (PointSize / 8);	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWBClef(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = BCCode;
	Image.Mouse1.Loc.v = Y1 + (PointSize / 2);
	Image.Mouse1.Loc.h = X1 + (PointSize / 8);	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWSTClef(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = STCCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1 + (PointSize / 8);	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWSAClef(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = SACCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1 + (PointSize / 8);	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWSTNClef(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = STNCCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1 + (PointSize / 8);	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWSBClef(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = SBCCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1 + (PointSize / 8);	
	WriteNWData(&Image);
}
/************************************************************************/
/******************************     BARLINES      ***********************/
/************************************************************************/
void writeNWBarline (short X1, short Y1, short Y2)
{	ClearImage();
	Image.RoutineCode = BLCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X1;
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWDBarline (short X1, short Y1, short Y2)
{	ClearImage();
	Image.RoutineCode = DBLCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1 - PointSize / 8;
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X1 - PointSize / 8;
	WriteNWData(&Image);
}
/************************************************************************/
/************************    TIME SIGNATURES    *************************/
/************************************************************************/
void writeNWTimeSig (short X1,short Y1,short Num,short Denom)
{	ClearImage();
	Image.RoutineCode = TimeSigCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	Image.Mouse3.Loc.v = Num;
	Image.Mouse3.Loc.h = Denom;
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWCutTime (short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = CutTimeCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWCommonTime (short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = CommonTimeCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	WriteNWData(&Image);
}
/************************************************************************/
/*****************************     RESTS     ****************************/
/************************************************************************/
void writeNWWholeRest (short X1,short Y1, Boolean DotFlag)
{	ClearImage();
	Image.RoutineCode = RWCode;
	if (DotFlag) {
		Image.DSSpecial.Value = AddDotCode;}
	Image.Mouse1.Loc.v = Y1 - (PointSize / 4);
	Image.Mouse1.Loc.h = X1;
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWHalfRest (short X1,short Y1, Boolean DotFlag)
{	ClearImage();
	Image.RoutineCode = RHCode;
	if (DotFlag) {
		Image.DSSpecial.Value = AddDotCode;}
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWQuarterRest (short X1, short Y1, Boolean DotFlag)
{	ClearImage();
	Image.RoutineCode = RQCode;
	if (DotFlag) {
		Image.DSSpecial.Value = AddDotCode;}
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWEighthRest (short X1, short Y1, Boolean DotFlag)
{	ClearImage();
	Image.RoutineCode = RECode;
	if (DotFlag) {
		Image.DSSpecial.Value = AddDotCode;}
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWSixteenthRest (short X1, short Y1, Boolean DotFlag)
{	ClearImage();
	Image.RoutineCode = RSICode;
	if (DotFlag) {
		Image.DSSpecial.Value = AddDotCode;}
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWThirtySecondRest (short X1, short Y1, Boolean DotFlag)
{	ClearImage();
	Image.RoutineCode = RTSCode;
	if (DotFlag) {
		Image.DSSpecial.Value = AddDotCode;}
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWSixtyFourthRest (short X1, short Y1, Boolean DotFlag)
{	ClearImage();
	Image.RoutineCode = RSFCode;
	if (DotFlag) {
		Image.DSSpecial.Value = AddDotCode;}
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWWholeDashRest (short X1, short Y1, Boolean DotFlag)
{	ClearImage();
	Image.RoutineCode = RWDCode;
	if (DotFlag) {
		Image.DSSpecial.Value = AddDotCode;}
	Image.Mouse1.Loc.v = Y1 + PointSize / 4;
	Image.Mouse1.Loc.h = X1;
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWHalfDashRest(short X1, short Y1, Boolean DotFlag)
{	ClearImage();
	Image.RoutineCode = RHDCode;
	if (DotFlag) {
		Image.DSSpecial.Value = AddDotCode;}
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
/************************************************************************/
/**************************      NOTES       ****************************/
/************************************************************************/
void AllNotes(short X1, short Y1, short Y2, Boolean DotFlag, short AccType, short AccPos, short StaffAssoc)
{	
	if (AccType != NWNoAccidental) {
		Image.DSSpecial.Bytes[0] = (char)((AccPos * 10) + AccType); }
	if (DotFlag) {
		Image.DSSpecial.Bytes[1] = (char)AddDotCode; }
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X1;
	Image.Mouse3.Loc.h = StaffAssoc;
}
/************************************************************************/
/************************************************************************/
void writeNWDWhole(short X1, short Y1, short Y2, Boolean DotFlag, 
	short AccType, short AccPos, short StaffAssoc)
{	ClearImage();
	Image.RoutineCode = DWCode;
	Image.Mouse3.Loc.v = WasQuarter;
	AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc);
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWWhole(short X1, short Y1, short Y2, Boolean DotFlag, short AccType, 
	short AccPos, short StaffAssoc)

{	ClearImage();
	Image.RoutineCode = WCode;
	Image.Mouse3.Loc.v = WasQuarter;
	AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc);
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWHalf(short X1, short Y1, short Y2, Boolean DotFlag, short AccType, 
	short AccPos, short StaffAssoc)
{	ClearImage();
	Image.RoutineCode = HCode;
	Image.Mouse3.Loc.v = WasQuarter;
	AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc);
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWQuarter(short X1, short Y1, short Y2, Boolean DotFlag, 
	short AccType, short AccPos, short StaffAssoc, short WasValue)
{	ClearImage();
	Image.RoutineCode = QCode;
	Image.Mouse3.Loc.v = WasValue;
	AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc);
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWEighth(short X1, short Y1, short Y2, Boolean DotFlag, 
	short AccType, short AccPos, short StaffAssoc)
{	ClearImage();
	Image.RoutineCode = ECode;
	Image.Mouse3.Loc.v = WasEighth;
	AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc);
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWSixteenth(short X1, short Y1, short Y2, Boolean DotFlag, 
	short AccType, short AccPos, short StaffAssoc)
{	ClearImage();
	Image.RoutineCode = SICode;
	Image.Mouse3.Loc.v = WasSixteenth;
	AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc);
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWThirtySecond(short X1, short Y1, short Y2, Boolean DotFlag, 
	short AccType, short AccPos, short StaffAssoc)
{	ClearImage();
	Image.RoutineCode = TSCode;
	Image.Mouse3.Loc.v = WasThirtySecond;
	AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc);
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWSixtyFourth(short X1, short Y1, short Y2, Boolean DotFlag, 
	short AccType, short AccPos, short StaffAssoc)
{	ClearImage();
	Image.RoutineCode = SFTCode;
	Image.Mouse3.Loc.v = WasSixtyFourth;
	AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc);
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWXNote(short X1, short Y1, short Y2, Boolean DotFlag, short AccType, 
	short AccPos, short StaffAssoc)
{	ClearImage();
	Image.RoutineCode = XNoteCode;
	Image.Mouse3.Loc.v = WasQuarter;
	AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc);
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWGraceNote(short X1, short Y1, short Y2, Boolean DotFlag, short AccType, 
	short AccPos, short StaffAssoc)
{	ClearImage();
	Image.RoutineCode = GraceCode;
	Image.Mouse3.Loc.v = WasQuarter;
	AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc);
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWDiamond(short X1, short Y1, short Y2, Boolean DotFlag, short AccType, 
	short AccPos, short StaffAssoc)
{	ClearImage();
	Image.RoutineCode = DiaCode;
	Image.Mouse3.Loc.v = WasQuarter;
	AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc);
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWSDiamond(short X1, short Y1, short Y2, Boolean DotFlag, short AccType, 
	short AccPos, short StaffAssoc)
{	ClearImage();
	Image.RoutineCode = SDiaCode;
	Image.Mouse3.Loc.v = WasQuarter;
	AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc);
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWGBNote(short X1, short Y1, short Y2, Boolean DotFlag, short AccType, 
	short AccPos, short StaffAssoc)
{	ClearImage();
	Image.RoutineCode = GBNoteCode;
	Image.Mouse3.Loc.v = WasQuarter;
	AllNotes(X1,Y1,Y2,DotFlag,AccType,AccPos,StaffAssoc);
	WriteNWData(&Image);
}
/************************************************************************/
/**************************      FLAGS       ****************************/
/************************************************************************/
void NWSingleFlag(short X1, short Y1, short Y2)
{	ClearImage();
	Image.RoutineCode = SFlagCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X1;
	Image.Mouse3.Loc.v = WasEighth;
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWDoubleFlag(short X1, short Y1, short Y2)
{	ClearImage();
	Image.RoutineCode = DFlagCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X1;
	Image.Mouse3.Loc.v = WasSixteenth;
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWTripleFlag(short X1, short Y1, short Y2)
{	ClearImage();
	Image.RoutineCode = TFlagCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X1;
	Image.Mouse3.Loc.v = WasThirtySecond;
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWQuadrupleFlag(short X1, short Y1, short Y2)
{	ClearImage();
	Image.RoutineCode = QFlagCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X1;
	Image.Mouse3.Loc.v = WasSixtyFourth;
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWStem(short X1, short Y1, short Y2)
{	ClearImage();
	Image.RoutineCode = StemCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X1;
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
/************************************************************************/
/**************************     DYNAMICS     ****************************/
/************************************************************************/
void writeNWFFFF(short X1,short Y1)
{	ClearImage();
	Image.RoutineCode = FFFFCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWFFF(short X1,short Y1)
{	ClearImage();
	Image.RoutineCode = FFFCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWFF(short X1,short Y1)
{	ClearImage();
	Image.RoutineCode = FFCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWF(short X1,short Y1)
{	ClearImage();
	Image.RoutineCode = FCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWMF(short X1,short Y1)
{	ClearImage();
	Image.RoutineCode = MFCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWMP(short X1,short Y1)
{	ClearImage();
	Image.RoutineCode = MPCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWP(short X1,short Y1)
{	ClearImage();
	Image.RoutineCode = PCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWPP(short X1,short Y1)
{	ClearImage();
	Image.RoutineCode = PPCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWPPP(short X1,short Y1)
{	ClearImage();
	Image.RoutineCode = PPPCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWPPPP(short X1,short Y1)
{	ClearImage();
	Image.RoutineCode = PPPPCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWFP(short X1,short Y1)
{	ClearImage();
	Image.RoutineCode = FPCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWSFZ(short X1,short Y1)
{	ClearImage();
	Image.RoutineCode = SFZCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWSF(short X1,short Y1)
{	ClearImage();
	Image.RoutineCode = SFCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************     SLURS AND TIES     ************************/
/************************************************************************/
void writeNWSlur(short X1, short Y1, short X2, short Y2, short X3,short Y3)
{	ClearImage();
	Image.RoutineCode = SlurCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X2;	
	Image.Mouse3.Loc.v = Y3;
	Image.Mouse3.Loc.h = X3;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWTie(short X1, short Y1, short X3, int tDir)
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
	WriteNWData(&Image);
}
/************************************************************************/
/**************************    ACCIDENTALS   ****************************/
/************************************************************************/
void writeNWDSharp(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = DSHCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWSharp(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = SHCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWNatural(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = NCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWFlat(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = FLCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWDFlat(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = DFLCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWGraceDSharp(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = GDSCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWGraceSharp(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = GSCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWGraceNatural(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = GNCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWGraceFlat(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = GFLCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWGraceDFlat(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = GDFCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWQuarterFlat(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = FL1Code;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWQuarterSharp(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = SH1Code;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWThreeQuarterSharp(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = SH3Code;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWSmallDSharp(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = TQDSharpCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWSmallSharp(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = TQSharpCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWSmallNatural(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = TQNaturalCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWSmallFlat(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = TQFlatCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWSmallDFlat(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = TQDFlatCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
/************************************************************************/
/************************************************************************/
void StoreNumAsAscii(int Number)
{
	int i;
	Str255 theString;
	sprintf(theString,"%d", Number);
	for (i = 0; i < 4 && theString[i]; i++) {
		Image.Mouse3.Bytes[i] = theString[i];
	}
}
/************************************************************************/
/************************************************************************/
void writeNWText (short x1, short y1, short x2, short y2, short tSize,
	short tLength, short tFont, short tFace, short tJust)
{	ClearImage();
	y1 += tSize * NWTEXT_ADJUST;			/* adjust for NW draw down */
	Image.RoutineCode = NewTextCode;
	Image.Mouse1.Loc.h = x1;
	Image.Mouse1.Loc.v = y1;
	Image.Mouse2.Loc.h = x2;
	Image.Mouse2.Loc.v = y2;
	WriteNWData(&Image);
	ClearImage();
	Image.RoutineCode =(short)(tSize * .75);/* ascent = 3/4 size */
	Image.DSSpecial.Value = tSize;			/* lineheight */
	Image.Mouse1.Loc.v = tJust;				/* justification */
	Image.Mouse1.Loc.h = tLength;			/* teLength */
	Image.Mouse2.Loc.v = tFont;				/* font number helvetica is 20 */
	Image.Mouse2.Loc.h = tFace;				/* face 0 is plain */
	Image.Mouse3.Loc.v = NW_TEXTSRC;		/* text mode  is always copy */
	Image.Mouse3.Loc.h = tSize;				/* text size */
	WriteNWData(&Image);
}
/************************************************************************/
void writeNWOldText (short x1,short y1, short pSize, int Number)
{	
	ClearImage();
	Image.RoutineCode = OldTextCode;
	Image.DSSpecial.Value = pSize;
	Image.Mouse1.Loc.h = x1;
	Image.Mouse1.Loc.v = y1;
	StoreNumAsAscii(Number);
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
/************************************************************************/
void writeNWTimeSigNumbers(short X1, short Y1, short Number)
{
	ClearImage();
	Image.RoutineCode = NumCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	StoreNumAsAscii((int)Number);
	WriteNWData(&Image);
	}
/************************************************************************/
/************************************************************************/
void writeNWMeasuresRest(short X1, short Y1, short X2, short Number)
{
	ClearImage();
	Image.RoutineCode = MeRestCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	Image.Mouse2.Loc.v = Y1;
	Image.Mouse2.Loc.h = X2;
	StoreNumAsAscii((int)Number);
	WriteNWData(&Image);
	}
/************************************************************************/
/************************************************************************/
/************************************************************************/
/**************************   ARTICULATION   ****************************/
/************************************************************************/
void writeNWSigna(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = SignaCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWRepeat(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = RepeatCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWComma(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = CommaCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWPedOff(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = PedOffCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWTremSingle(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = Trem1Code;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWTremDouble(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = Trem2Code;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWTremTriple(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = Trem3Code;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWAccent(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = ACCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWHatAccentAbove(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = HatCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWHatAccentBelow(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = Hat2Code;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWTenuto(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = TenutoCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWDotTenuto(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = DotTenutoCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWTenutoDot(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = TenutoDotCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWCoda(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = CodaCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWDownBow(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = DBCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWFermataAbove(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = FermCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWFermataBelow(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = FermuCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWGraceFlag(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = GFSCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWGraceInBrackets(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = GBRCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWGuitarTab(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = GTRCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWLaisserVib(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = LVCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWMordent(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = MordCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWHarmonic(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = OCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWPedal(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = PedCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWUpBow(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = UBCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWTurn(short X1, short Y1)
{	ClearImage();
	Image.RoutineCode = TurnCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWDots(short X1, short Y1, short NumDots)
{	ClearImage();
	Image.RoutineCode = DotCode;
	Image.DSSpecial.Value = NumDots;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWLedgersUp(short X1, short Y1, short NumLedgers)
{	ClearImage();
	Image.RoutineCode = LedgerUCode;
	Image.DSSpecial.Value = NumLedgers;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWLedgersDown(short X1, short Y1, short NumLedgers)
{	ClearImage();
	Image.RoutineCode = LedgerDCode;
	Image.DSSpecial.Value = NumLedgers;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWRepeatStart(short X1, short Y1, short Y2)
{	ClearImage();
	Image.RoutineCode = RepeatFCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWRepeatEnd(short X1, short Y1, short Y2)
{	ClearImage();
	Image.RoutineCode = RepeatBCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWCurlyBrace(short X1, short Y1, short Y2)
{	ClearImage();
	Image.RoutineCode = CBrace1Code;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWStraightBrace(short X1, short Y1, short Y2)
{	ClearImage();
	Image.RoutineCode = BraceCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWArpeggio(short X1, short Y1, short Y2)
{	ClearImage();
	Image.RoutineCode = ArpCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X1;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWTrill(short X1, short Y1, short X2)
{	ClearImage();
	Image.RoutineCode = TrillCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	Image.Mouse2.Loc.v = Y1;
	Image.Mouse2.Loc.h = X2;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void NWSlash(short X1, short Y1, short X2, short Y2)
{	ClearImage();
	Image.RoutineCode = SlashCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X2;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWCrescendo(short X1,short Y1, short X2,short Y2)
{	ClearImage();
	Image.RoutineCode = CrescCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X2;	
	WriteNWData(&Image);
}

/************************************************************************/
/************************************************************************/
void writeNWOctaveAbove(short X1,short Y1,short X2)
{	ClearImage();
	Image.RoutineCode = OctACode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	Image.Mouse2.Loc.v = Y1;
	Image.Mouse2.Loc.h = X2;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWOctaveBelow(short X1,short Y1,short X2)
{	ClearImage();
	Image.RoutineCode = OctBCode;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	Image.Mouse2.Loc.v = Y1;
	Image.Mouse2.Loc.h = X2;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWBracketAbove(short X1,short Y1,short X2,short Y2,short Number)
{	ClearImage();
	Image.RoutineCode = BracketACode;
	Image.DSSpecial.Value = Number;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X2;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWBracketBelow(short X1, short Y1, short X2, short Y2, short Number)
{	ClearImage();
	Image.RoutineCode = BracketBCode;
	Image.DSSpecial.Value = Number;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X2;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
/************************************************************************/
/**************************     GRAPHICS     ****************************/
/************************************************************************/
void writeNWCurve(short X1, short Y1, short X2, short Y2, short X3, short Y3, short Thickness)
{	ClearImage();
	Image.RoutineCode = CurveCode;
	Image.DSSpecial.Value = Thickness;	
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X2;	
	Image.Mouse3.Loc.v = Y3;
	Image.Mouse3.Loc.h = X3;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWLine(short X1, short Y1, short X2, short Y2, short Thickness)
{	ClearImage();
	Image.RoutineCode = DrawLineCode;
	Image.DSSpecial.Value = Thickness;	
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X2;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWOval(short X1, short Y1, short X2, short Y2, short Thickness)
{	ClearImage();
	Image.RoutineCode = DrawOvalCode;
	Image.DSSpecial.Value = Thickness;	
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X2;	
	WriteNWData(&Image);
}
/************************************************************************/
/************************************************************************/
void writeNWRect(short X1, short Y1, short X2, short Y2, short Thickness)
{	ClearImage();
	Image.RoutineCode = DrawRectCode;
	Image.DSSpecial.Value = Thickness;	
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X2;	
	WriteNWData(&Image);
}
/************************************************************************/
void writeNWSingleBeam(short X1, short Y1, short X2, short Y2, short num, 
	short dir)
{	
	ClearImage();
	Image.RoutineCode = BeamUCode;
	Image.DSSpecial.Value = num;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X2;
	Image.Mouse3.Loc.h = dir;
	WriteNWData(&Image);
}
/************************************************************************/
void writeNWMasterBeam(short X1, short Y1, short X2, short Y2, short num, 
	short dir)
{	
	ClearImage();
	Image.RoutineCode = MultBeamCode;
	Image.DSSpecial.Value = num;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X2;
	Image.Mouse3.Loc.h = dir;
	WriteNWData(&Image);
}
/************************************************************************/
void writeNWSubBeam(short X1, short Y1, short X2, short Y2, short num, 
	short dir)
{	
	ClearImage();
	Image.RoutineCode = SubBeamCode;
	Image.DSSpecial.Value = num;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X2;
	Image.Mouse3.Loc.h = dir;
	WriteNWData(&Image);
}
/************************************************************************/
void writeNWGraceBeam(short X1, short Y1, short X2, short Y2, short num, 
	short dir)
{	
	ClearImage();
	Image.RoutineCode = GBCode;
	Image.DSSpecial.Value = num;
	Image.Mouse1.Loc.v = Y1;
	Image.Mouse1.Loc.h = X1;	
	Image.Mouse2.Loc.v = Y2;
	Image.Mouse2.Loc.h = X2;
	Image.Mouse3.Loc.h = dir;
	WriteNWData(&Image);
}
/************************************************************************/

