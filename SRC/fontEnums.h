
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
// ALL FONT ENUMS are defined here...

enum{
	SON_space = 1, SON_extra3, SON_dSlash, SON_sharp, SON_serp, SON_signa, SON_treble, SON_spikeB, SON_brLeft,
	SON_brRight=10, SON_pedOff, SON_plus, SON_comma, SON_tenuto, SON_dot, SON_dBar, SON_0, SON_1, SON_2, 
	SON_3=20, SON_4, SON_5, SON_6, SON_7, SON_8, SON_9, SON_eDownSm, SON_eUpSm, SON_staff, 
	SON_accent=30, SON_bass, SON_Extra5, SON_bkQDown, SON_alto, SON_cut, SON_DC, SON_eDown, SON_mf, SON_gSlash, 
	SON_hDown=40, SON_gSharp, SON_eFlagDown, SON_sFlagDown, SON_brBot, SON_rMord, SON_dia, SON_mp, SON_qDown, SON_sDown,
	SON_sf=50, SON_turn, SON_fermA, SON_octAB, SON_dWhole, SON_xDown, SON_bkSDown, SON_fz, SON_thickBar, SON_bl,
	SON_repStart=60, SON_hatA, SON_ledger,SON_trill, SON_bkQUp, SON_flat, SON_common, SON_DS, SON_eUp, SON_f,
	SON_arp=70, SON_hUp, SON_gFlat,SON_eFlagUp, SON_sFlagUp, SON_stem, SON_mordent, SON_natural, SON_harm, SON_p,
	SON_qUp=80, SON_tUp, SON_extra8, SON_tab, SON_fermB, SON_hatB, SON_whole, SON_sUp, SON_bkSUp, SON_z, 
	SON_repDots=90, SON_stemSmD, SON_repEnd, SON_wiggle, SON_bkEDown, SON_tDown, SON_bkEUp, SON_xUp, SON_qsh1, SON_qsh2,
	SON_tqsh1=100, SON_tqsh2, SON_arrowD, SON_arrowU, SON_tabEx, SON_ped, SON_tuplet4, SON_tuplet3, SON_tuplet6, SON_tuplet8,
	SON_tuplet7=110,SON_cBrace, SON_tRest, SON_gNote, SON_tuplet2, SON_hatDotA, SON_box, SON_spikeA, SON_bkHDown, SON_tuplet5,
	SON_tri=120, SON_upBow, SON_downBow, SON_bkTUp, SON_mordLong, SON_wRest, SON_ppp, SON_pp, SON_dFlat, SON_tuplet9,
	SON_tuplet0=130, SON_m, SON_trem, SON_bkHDup, SON_xHead, SON_tuplet1, SON_brTop, SON_octA, SON_ff, SON_sRest,
	SON_oUp=140, SON_stemSmU, SON_stemSmD2, SON_gFlag, SON_space2, SON_qRest, SON_qHead, SON_boxFill, SON_triFill, SON_dBarS,
	SON_dBarE=150, SON_repeat, SON_perClef, SON_octB, SON_trill2, SON_mon, SON_dSharp, SON_breve, SON_coda, SON_triHead,
	SON_oDiaHead=160, SON_sDiaHead, SON_dRest, SON_eRest, SON_oRest, SON_bkTDown, SON_hatDotB, SON_gNatural, SON_cBrace2, SON_fff,
	SON_gNoteD=170, SON_hRest, SON_oDown, SON_extFlagB, SON_dotBar, SON_qEquals, SON_r, SON_xRest, SON_qHead2, SON_hHead, 
	SON_extFlagA=180 
};


/*
THESE ARE THE SONATA TTF SETTINGS
enum{
	SON_space = 3, SON_brLeft=4, SON_brRight, SON_0, SON_1, SON_2, SON_3, 
	SON_4=10, SON_5, SON_6, SON_7, SON_8, SON_9, SON_m, SON_r, SON_s, SON_z,
	SON_empty1=20, SON_extra3, SON_dSlash, SON_sharp, SON_serp, SON_signa, SON_treble, SON_spikeB, SON_pedOff, SON_plus,
	SON_comma=30, SON_tenuto, SON_dot, SON_dBar, SON_eDownSm, SON_eUpSm, SON_staff, SON_accent, SON_bass, SON_Extra5,
	SON_bkQDown=40, SON_alto, SON_cut, SON_DC, SON_eDown, SON_mf, SON_gSlash, SON_hDown, SON_gSharp, SON_eFlagDown,
	SON_sFlagDown=50, SON_brBot, SON_rMord, SON_dia, SON_mp, SON_qDown, SON_sDown, SON_sf, SON_turn, SON_fermA, 
	SON_octAB=60, SON_dWhole, SON_xDown, SON_bkSDown, SON_fz, SON_thickBar, SON_bl, SON_repStart, SON_hatA, SON_ledger,
	SON_trill=70, SON_bkQUp, SON_flat, SON_common, SON_DS, SON_eUp, SON_f, SON_arp, SON_hUp, SON_gFlat,
	SON_eFlagUp=80, SON_sFlagUp, SON_stem, SON_mordent, SON_natural, SON_harm, SON_p, SON_qUp, SON_tUp, SON_tab,
	SON_fermB=90, SON_hatB, SON_whole, SON_sUp, SON_bkSUp, SON_repDots, SON_stemSmD, SON_repEnd, SON_wiggle, SON_bkEDown,
	SON_tDown=100, SON_bkEUp, SON_xUp, SON_tabEx, SON_ped, SON_tuplet4, SON_tuplet3, SON_tuplet6, SON_tuplet8, SON_tuplet7,
	SON_cBrace=110, SON_tRest, SON_gNote, SON_tuplet2, SON_hatDotA, SON_box, SON_spikeA, SON_bkHDown, SON_tuplet5, SON_tri,
	SON_upBow=120, SON_downBow, SON_bkTUp, SON_mordLong, SON_wRest, SON_ppp, SON_pp, SON_dFlat, SON_tuplet9, SON_tuplet0,
	SON_trem=130, SON_bkHDup, SON_xHead, SON_tuplet1, SON_brTop, SON_octA, SON_ff, SON_sRest, SON_oUp, SON_stemSmU, 
	SON_stemSmD2=140, SON_gFlag, SON_space2, SON_qRest, SON_qHead, SON_boxFill, SON_triFill, SON_dBarS, SON_dBarE, SON_repeat,
	SON_perClef=150, SON_octB, SON_trill2, SON_mon, SON_dSharp, SON_breve, SON_coda, SON_triHead, SON_oDiaHead, SON_sDiaHead,
	SON_dRest=160, SON_eRest, SON_oRest, SON_bkTDown, SON_hatDotB, SON_gNatural, SON_cBrace2, SON_fff, SON_gNoteD, SON_hRest,
	SON_oDown=170, SON_extFlagB, SON_dotBar, SON_qEquals, SON_xRest, SON_qHead2, SON_hHead, SON_extFlagA
};
*/
	
	
//SONATASTD ENCODINGS
enum{
	SOS_space=1, SOS_extra3, SOS_dSlash, SOS_sharp, SOS_serp, SOS_signa, SOS_treble,SOS_brLeft, SOS_brRight, 
	SOS_pedOff=10, SOS_plus, SOS_comma, SOS_tenuto, SOS_dot, SOS_dBar, SOS_0, SOS_1, SOS_2, SOS_3, 
	SOS_4=20, SOS_5, SOS_6, SOS_7, SOS_8, SOS_9, SOS_eDownSm, SOS_eUpSm, SOS_staff, SOS_accent, 
	SOS_bass=30, SOS_Extra5, SOS_bkQDown, SOS_alto, SOS_cut, SOS_DC, SOS_eDown, SOS_mf, SOS_gSlash, SOS_hDown, SOS_gSharp=40, SOS_eFlagDown, SOS_sFlagDown, SOS_brBot, SOS_rMord, SOS_dia, SOS_mp, SOS_qDown, SOS_sDown, SOS_sf, 
	SOS_turn=50, SOS_fermA, SOS_octAB, SOS_dWhole, SOS_xDown, SOS_bkSDown, SOS_fz, SOS_thickBar, SOS_bl, SOS_repStart, 
	SOS_hatA=60, SOS_ledger, SOS_trill, SOS_bkQUp, SOS_flat, SOS_common, SOS_DS, SOS_eUp, SOS_f, SOS_arp, 
	SOS_hUp=70, SOS_gFlat, SOS_eFlagUp, SOS_sFlagUp, SOS_stem, SOS_mordent, SOS_natural, SOS_harm, SOS_p, SOS_qUp, SOS_tUp=80, SOS_s, SOS_tab, SOS_fermB, SOS_hatB, SOS_whole, SOS_sUp, SOS_bkSUp, SOS_z, SOS_repDots, 
	SOS_stemSmD=90, SOS_repEnd, SOS_wiggle, SOS_bkEDown, SOS_tDown, SOS_bkEUp, SOS_xUp, SOS_tabEx, SOS_ped, SOS_tuplet4,
	SOS_tuplet3=100, SOS_tuplet6, SOS_tuplet8, SOS_tuplet7, SOS_tRest, SOS_gNote, SOS_tuplet2, SOS_hatDotA, SOS_box, SOS_spikeA, 
	SOS_bkHDown=110, SOS_tuplet5, SOS_tri, SOS_upBow, SOS_downBow, SOS_bkTUp, SOS_mordLong, SOS_wRest, SOS_ppp, SOS_pp,
	SOS_dFlat=120, SOS_tuplet9, SOS_tuplet0, SOS_m, SOS_trem, SOS_bkHDup, SOS_xHead, SOS_tuplet1, SOS_octA, SOS_ff,
	SOS_sRest=130, SOS_oUp, SOS_stemSmU, SOS_stemSmD2, SOS_gFlag, SOS_space2, SOS_qRest, SOS_qHead, SOS_boxFill, SOS_triFill, 
	SOS_dBarS=140, SOS_dBarE, SOS_repeat, SOS_perClef, SOS_octB, SOS_trill2, SOS_mon, SOS_dSharp, SOS_breve, SOS_coda,
	SOS_triHead=150, SOS_oDiaHead, SOS_sDiaHead, SOS_dRest, SOS_eRest, SOS_oRest, SOS_bkTDown, SOS_gNatural, SOS_fff, SOS_gNoteD,
	SOS_hRest=160, SOS_oDown, SOS_extFlagB, SOS_dotBar, SOS_qEquals, SOS_r, SOS_xRest, SOS_qHead2, SOS_hHead, SOS_extFlagA, 
	SOS_dot2=170, SOS_space3, SOS_tinyTri, SOS_cBrace, SOS_cBrace2, SOS_hatDotB, SOS_brTop};

//SCRIABIN FONT ENCODING
// NOTES ON SHIFTS FROM TTF FILE TO OTF FILE ....
/*
starts at 1 rather than 3
fff (10 is now in location 100...)
all shifted by three until 93
94 = tuplet1
95 = tuplet4
96 = tuplet3
97 = qrest
98 = ff
99 = 


*/
enum{
	SCR_space=1, SCR_extra3=2, SCR_nHHead, SCR_sharp, SCR_nQHead, SCR_signa, SCR_treble,SCR_brLeft=8, SCR_brRight, 
	SCR_pedOff=10, SCR_plus, SCR_comma, SCR_tenuto, SCR_dot, SCR_oRest, SCR_0, SCR_1=17, SCR_2, SCR_3, 
	SCR_4=20, SCR_5, SCR_6, SCR_7, SCR_8, SCR_9, SCR_ledgerSm, SCR_ledger=27, SCR_nEFlagA, SCR_staff, 
	SCR_accent=30, SCR_bass, SCR_sRest, SCR_nEFlagB, SCR_alto, SCR_cut, SCR_wRest, SCR_hHead=37, SCR_mf, SCR_nSFlagA, 
	SCR_dFlat=40, SCR_nWhole, SCR_eFlagDown, SCR_sFlagDown, SCR_brBot, SCR_rMord, SCR_nDot, SCR_dia=47, SCR_mp, SCR_sDiaHeadSm, 
	SCR_extFlagA=50, SCR_sf, SCR_turn, SCR_fermA, SCR_extFlagB, SCR_dWhole, SCR_qHead, SCR_nSFlagB=57, SCR_fz, SCR_tuplet5, 
	SCR_repStart=60, SCR_hatA, SCR_ledger3, SCR_stemDown, SCR_eRest, SCR_flat, SCR_common, SCR_DS=67, SCR_eUp, SCR_f, 
	SCR_arp=70, SCR_hUp, SCR_dRest, SCR_eFlagUp, SCR_sFlagUp, SCR_xRest, SCR_mordent, SCR_natural=77, SCR_harm, SCR_p, 
	SCR_qUp=80, SCR_tUp, SCR_ffff, SCR_nLong, SCR_fermB, SCR_hatB, SCR_whole, SCR_sUp=87, SCR_nFlat, SCR_z,
	SCR_repDots=90, SCR_nSharp, SCR_repEnd, SCR_wiggle, SCR_tuplet1=94, SCR_tuplet4, SCR_tuplet3, SCR_qRest, SCR_ff, SCR_tuplet6,
	SCR_fff=100, SCR_stemUp, SCR_trill,        SCR_tuplet7=105, SCR_natQuarter2, SCR_nDFlagU2, SCR_fifteen=109,
	SCR_stemUp2=110, SCR_xHead, SCR_repeat, SCR_dSharp, SCR_stem, SCR_marFlU, SCR_marFlD, SCR_marNatU, SCR_marNatD, SCR_hatDotA,
	SCR_marShU=120, SCR_marShD, SCR_nDWhole, SCR_tuplet9, SCR_octB, SCR_tuplet0, SCR_coda, SCR_sRest2, SCR_qHead2, SCR_nMord, 
	SCR_brTop=130, SCR_mordLong, SCR_tuplet2,      SCR_ped=135, SCR_tRest, SCR_nNat, SCR_ppp, SCR_brLeft2,
	SCR_brRight2=140, SCR_extFlagB2, SCR_hHead2, SCR_pppp,     SCR_upBow=147, SCR_downBow, SCR_m, 
	SCR_qFlat=150, SCR_octA, SCR_tqFlat=153, SCR_xUp=157, SCR_qSharp, 
	SCR_tqSharp=160, SCR_exhale, SCR_inhale, SCR_circleHead, SCR_arrowU, SCR_arrowD, SCR_spikeB, SCR_spikeA, SCR_sDiaHead, SCR_triHeadU,	
	SCR_oDiaHead=170, SCR_triHeadD, SCR_pp=173, SCR_tuplet8=175
};

//OLD SCRIABIN ENCODINGS...
enum{
	OLDSCR_space=3, OLDSCR_extra3=4, OLDSCR_nHHead, OLDSCR_sharp, OLDSCR_nQHead, OLDSCR_signa, OLDSCR_treble,
	OLDSCR_fff=10, OLDSCR_brLeft, OLDSCR_brRight, OLDSCR_pedOff, OLDSCR_plus, OLDSCR_comma, OLDSCR_tenuto, OLDSCR_dot, OLDSCR_oRest, OLDSCR_0,
	OLDSCR_1=20, OLDSCR_2, OLDSCR_3, OLDSCR_4, OLDSCR_5, OLDSCR_6, OLDSCR_7, OLDSCR_8, OLDSCR_9, OLDSCR_ledgerSm, 
	OLDSCR_ledger=30, OLDSCR_nEFlagA, OLDSCR_staff, OLDSCR_accent, OLDSCR_bass, OLDSCR_sRest, OLDSCR_nEFlagB, OLDSCR_alto, OLDSCR_cut, OLDSCR_wRest,
	OLDSCR_hHead=40, OLDSCR_mf, OLDSCR_nSFlagA, OLDSCR_dFlat, OLDSCR_nWhole, OLDSCR_eFlagDown, OLDSCR_sFlagDown, OLDSCR_brBot, OLDSCR_rMord, OLDSCR_nDot,
	OLDSCR_dia=50, OLDSCR_mp, OLDSCR_sDiaHeadSm, OLDSCR_extFlagA, OLDSCR_sf, OLDSCR_turn, OLDSCR_fermA, OLDSCR_extFlagB, OLDSCR_dWhole, OLDSCR_qHead,
	OLDSCR_nSFlagB=60, OLDSCR_fz, OLDSCR_tuplet5, OLDSCR_repStart, OLDSCR_hatA, OLDSCR_ledger3, OLDSCR_repeat, OLDSCR_eRest, OLDSCR_flat, OLDSCR_common,
	OLDSCR_DS=70, OLDSCR_eUp, OLDSCR_f, OLDSCR_arp, OLDSCR_hUp, OLDSCR_dRest, OLDSCR_eFlagUp, OLDSCR_sFlagUp, OLDSCR_xRest, OLDSCR_mordent, 
	OLDSCR_natural=80, OLDSCR_harm, OLDSCR_p, OLDSCR_qUp, OLDSCR_tUp, OLDSCR_ffff, OLDSCR_nLong, OLDSCR_fermB, OLDSCR_hatB, OLDSCR_whole, 
	OLDSCR_sUp=90, OLDSCR_nFlat, OLDSCR_z, OLDSCR_repDots, OLDSCR_nSharp, OLDSCR_repEnd, OLDSCR_wiggle, OLDSCR_brLeft2, OLDSCR_brRight2, OLDSCR_extFlagB2,
	OLDSCR_hHead2=100, OLDSCR_qFlat, OLDSCR_tqFlat, OLDSCR_qSharp, OLDSCR_tqSharp, OLDSCR_circleHad, OLDSCR_exhale, OLDSCR_inhale, OLDSCR_arrowU, OLDSCR_arrowD,
	OLDSCR_spikeA=110, OLDSCR_spikeB, OLDSCR_oDiaHead, OLDSCR_sDiaHead, OLDSCR_triHeadU, OLDSCR_triHeadD, OLDSCR_tuplet2, OLDSCR_ff, OLDSCR_pp, OLDSCR_tuplet8,
	OLDSCR_natQuarter2=120, 
	OLDSCR_ped=130, OLDSCR_tuplet4, OLDSCR_tuplet3, OLDSCR_tuplet6, OLDSCR_tuplet7=135, OLDSCR_nMord, OLDSCR_tRest, OLDSCR_nNat, OLDSCR_tuplet2b,
	OLDSCR_dSharp=140, OLDSCR_hatDotA, OLDSCR_nDFlagU2, OLDSCR_nDWhole2, OLDSCR_octB, OLDSCR_qRest=149,
	OLDSCR_mordLong=150, OLDSCR_tuplet9=156, OLDSCR_tuplet0, OLDSCR_coda=159, 
	OLDSCR_xHead=161, OLDSCR_tuplet1, OLDSCR_brTop, OLDSCR_trill=168, OLDSCR_fifteen=170,
	OLDSCR_stemUp=171, OLDSCR_stemDown, OLDSCR_stem, OLDSCR_smStem=175, OLDSCR_pppp=176, OLDSCR_ppp=178, 
	OLDSCR_upBow=182, OLDSCR_downBow, OLDSCR_octA=185, OLDSCR_xUp=189,
	OLDSCR_marFlU = 194, OLDSCR_marFlD, OLDSCR_marNatU, OLDSCR_marNatD, OLDSCR_marShU, OLDSCR_marShD
};

/* -- these worked for a while -- back to the old ones...
	enum {PET_space=1,PET_trem1, PET_dSlash, PET_sharp, PET_qSharp, PET_signa, PET_treble, 
	PET_spikeB = 8, PET_brLeft, PET_brRight, PET_pedOff, PET_plus, PET_comma, PET_tenuto, PET_dot, PET_dBar, PET_0,
	PET_1=18, PET_2, PET_3, PET_4, PET_5, PET_6, PET_7, PET_8, PET_9, PET_eDownSm,
	PET_eUpSm=28,PET_dotTenuto, PET_staff, PET_accent, PET_bass, PET_trem2, PET_brFlat, PET_alto, PET_cut, PET_eDown,
	PET_mf=38, PET_gSlash, PET_hDown, PET_gSharp, PET_eFlagDown, PET_extFlagA, PET_circle, PET_rMord, PET_brNat, PET_dia,
	PET_mp=48, PET_qDown, PET_sFlagDown, PET_sf, PET_turn, PET_fermA, PET_treble8, PET_dWhole, PET_sDown, PET_nail,
	PET_fz=58, PET_brSharp, PET_stem, PET_brDSharp, PET_hatA, PET_ledger, PET_15mb, PET_brSharp2, PET_flat, PET_common,
	PET_eUp=68, PET_f, PET_arp, PET_hUp, PET_gFlat, PET_eFlagUp, PET_repDots, PET_raTri, PET_mordent, PET_natural,
	PET_harm=78, PET_p, PET_qUp, PET_sFlagUp, PET_s, PET_bass15, PET_fermB, PET_hatB, PET_whole, PET_sUp,
	PET_tri=88, PET_z, PET_brFlatSm, PET_bigDia, PET_brEmpty, PET_wiggle, PET_brDSharpSm, PET_sfp, PET_brDFlat, PET_sffz,
	PET_treble15=98, PET_ped, PET_tuplet4, PET_tuplet3, PET_tuplet6, PET_tuplet8, PET_tuplet7, PET_sfz, PET_tRest, PET_gQUp,
	PET_tuplet2=108, PET_hatDotA, PET_square, PET_spikeA, PET_pppp, PET_tuplet5, PET_triI, PET_upBow, PET_downBow, PET_diaSm,
	PET_mordLong=118, PET_sfpp, PET_wRest, PET_ppp, PET_pp, PET_dFlat, PET_tuplet9, PET_tuplet0, PET_m, PET_trem3, 
	PET_null=128, PET_xHead, PET_tuplet1, PET_rect, PET_octA, PET_ff, PET_sRest, PET_triD, PET_repeat2, PET_equal,
	PET_gFlag=138, PET_space2, PET_qRest, PET_qHead, PET_sSquare, PET_sTri, PET_brNatSm, PET_brDFlatSm, PET_repeat, PET_slash2,
	PET_perClef=148, PET_octB, PET_space3, PET_trill, PET_parallel, PET_15ma, PET_dSharp, PET_breve, PET_coda, PET_dotAcc,
	PET_sTriD=158, PET_oDiaHead, PET_sDiaHead, PET_dRest, PET_eRest, PET_oRest, PET_bass8, PET_raTri2, PET_hatDotB, PET_gNat,
	PET_fp=168, PET_ffff, PET_fff, PET_gDown, PET_hRest, PET_eFlagDown2, PET_extFlagB, PET_dotBar, PET_qEquals, PET_smSlash,
	PET_xRest=178, PET_qFlat, PET_plusThick, PET_harm2, PET_tenDot, PET_accentDot, PET_hHead, PET_eFlagUp2 };
*/



//PETRUCCI GLYPH ENCODING

 enum {PET_space=3,PET_trem1, PET_dSlash, PET_sharp, PET_qSharp, PET_signa, PET_treble, 
 PET_spikeB = 10, PET_brLeft, PET_brRight, PET_pedOff, PET_plus, PET_comma, PET_tenuto, PET_dot, PET_dBar, PET_0,
 PET_1=20, PET_2, PET_3, PET_4, PET_5, PET_6, PET_7, PET_8, PET_9, PET_eDownSm,
 PET_eUpSm=30,PET_dotTenuto, PET_staff, PET_accent, PET_bass, PET_trem2, PET_brFlat, PET_alto, PET_cut, PET_eDown,
 PET_mf=40, PET_gSlash, PET_hDown, PET_gSharp, PET_eFlagDown, PET_extFlagA, PET_circle, PET_rMord, PET_brNat, PET_dia,
 PET_mp=50, PET_qDown, PET_sFlagDown, PET_sf, PET_turn, PET_fermA, PET_treble8, PET_dWhole, PET_sDown, PET_nail,
 PET_fz=60, PET_brSharp, PET_stem, PET_brDSharp, PET_hatA, PET_ledger, PET_15mb, PET_brSharp2, PET_flat, PET_common,
 PET_eUp=70, PET_f, PET_arp, PET_hUp, PET_gFlat, PET_eFlagUp, PET_repDots, PET_raTri, PET_mordent, PET_natural,
 PET_harm=80, PET_p, PET_qUp, PET_sFlagUp, PET_s, PET_bass15, PET_fermB, PET_hatB, PET_whole, PET_sUp,
 PET_tri=90, PET_z, PET_brFlatSm, PET_bigDia, PET_brEmpty, PET_wiggle, PET_brDSharpSm, PET_sfp, PET_brDFlat, PET_sffz,
 PET_treble15=100, PET_ped, PET_tuplet4, PET_tuplet3, PET_tuplet6, PET_tuplet8, PET_tuplet7, PET_sfz, PET_tRest, PET_gQUp,
 PET_tuplet2=110, PET_hatDotA, PET_square, PET_spikeA, PET_pppp, PET_tuplet5, PET_triI, PET_upBow, PET_downBow, PET_diaSm,
 PET_mordLong=120, PET_sfpp, PET_wRest, PET_ppp, PET_pp, PET_dFlat, PET_tuplet9, PET_tuplet0, PET_m, PET_trem3, 
 PET_null=130, PET_xHead, PET_tuplet1, PET_rect, PET_octA, PET_ff, PET_sRest, PET_triD, PET_repeat2, PET_equal,
 PET_gFlag=140, PET_space2, PET_qRest, PET_qHead, PET_sSquare, PET_sTri, PET_brNatSm, PET_brDFlatSm, PET_repeat, PET_slash2,
 PET_perClef=150, PET_octB, PET_space3, PET_trill, PET_parallel, PET_15ma, PET_dSharp, PET_breve, PET_coda, PET_dotAcc,
 PET_sTriD=160, PET_oDiaHead, PET_sDiaHead, PET_dRest, PET_eRest, PET_oRest, PET_bass8, PET_raTri2, PET_hatDotB, PET_gNat,
 PET_fp=170, PET_ffff, PET_fff, PET_gDown, PET_hRest, PET_eFlagDown2, PET_extFlagB, PET_dotBar, PET_qEquals, PET_smSlash,
 PET_xRest=180, PET_qFlat, PET_plusThick, PET_harm2, PET_tenDot, PET_accentDot, PET_hHead, PET_eFlagUp2 };

//JAZZ GLYPH ENCODING
enum {JAZ_space=3,JAZ_trem1, JAZ_dSlash, JAZ_sharp, JAZ_brBig, JAZ_signa, JAZ_treble, 
	JAZ_tenutoDot = 10, JAZ_brLeft, JAZ_brRight, JAZ_pedOff, JAZ_plus, JAZ_comma, JAZ_tenuto, JAZ_dot, JAZ_dBar, JAZ_0,
	JAZ_1=20, JAZ_2, JAZ_3, JAZ_4, JAZ_5, JAZ_6, JAZ_7, JAZ_8, JAZ_9, JAZ_eDownSm,
	JAZ_eUpSm=30,JAZ_dotTenuto, JAZ_staff, JAZ_accent, JAZ_bass, JAZ_trem2, JAZ_brFlat, JAZ_alto, JAZ_cutBracket, JAZ_cut,
	JAZ_eDown=40, JAZ_mf, JAZ_cresc, JAZ_hDown, JAZ_gSharp, JAZ_eFlagDown, JAZ_extFlagA, JAZ_decresc, JAZ_rMord, JAZ_brNat,
	JAZ_dia=50, JAZ_mp, JAZ_qDown, JAZ_sFlagDown, JAZ_sf, JAZ_turn, JAZ_fermA, JAZ_treble8, JAZ_dWhole, JAZ_sDown,
	JAZ_slashL=60, JAZ_fz, JAZ_brSharp, JAZ_slashR, JAZ_brDSharp, JAZ_hatA, JAZ_ledger, JAZ_15mb, JAZ_brSharp2, JAZ_flat,
	JAZ_commonBracket=70, JAZ_common, JAZ_eUp, JAZ_f, JAZ_arp, JAZ_hUp, JAZ_gFlat, JAZ_eFlagUp, JAZ_wRest2, JAZ_mRest,
	JAZ_wiggle=80, JAZ_natural, JAZ_harm, JAZ_p, JAZ_qUp, JAZ_sFlagUp, JAZ_s, JAZ_bass15, JAZ_fermB, JAZ_hatB, 
	JAZ_whole=90, JAZ_sUp, JAZ_tri, JAZ_z, JAZ_brFlatSm, JAZ_bigDia, JAZ_brEmpty, JAZ_mordent, JAZ_decresc2, JAZ_brDFlat, 
	JAZ_sfp=100, JAZ_crescLong, JAZ_decrescLong, JAZ_crescShort, JAZ_mordLong2, JAZ_decresShort,JAZ_slR, JAZ_slL, JAZ_slR2, JAZ_slL2, 
	JAZ_dFlatBr=110, JAZ_sffz, JAZ_line1, JAZ_line2, JAZ_line3, JAZ_line4, JAZ_accentTen, JAZ_line5, JAZ_wig1, JAZ_wig2, 
	JAZ_wig3=120, JAZ_wig4, JAZ_wig5, JAZ_wig6, JAZ_wig7, JAZ_wig8,
	JAZ_wig9, JAZ_wig10, JAZ_wig11, JAZ_wig12,
	JAZ_treble15=130, JAZ_ped, JAZ_tuplet4, JAZ_tuplet3, JAZ_tuplet6, JAZ_tuplet8, JAZ_tuplet7, JAZ_sfz, JAZ_tRest, JAZ_gQUp,
	JAZ_tuplet2=140, JAZ_slR3, JAZ_hatDotA, JAZ_wiggle13, JAZ_glasses, JAZ_pppp, JAZ_tuplet5, JAZ_triI, JAZ_wiggle14, JAZ_downBow, 
	JAZ_diaSm=150,JAZ_mordLong, JAZ_sfpp, JAZ_wRest, JAZ_ppp, JAZ_pp, JAZ_dFlat, JAZ_tuplet9, JAZ_tuplet0, JAZ_m, 
	JAZ_trem3=160, JAZ_null, JAZ_xHead, JAZ_tuplet1, JAZ_w15, JAZ_octA, 
	JAZ_ff, JAZ_sRest, JAZ_w16, JAZ_repeat2, 
	JAZ_equal=170, JAZ_gFlag, JAZ_gSlash, JAZ_lv, JAZ_lv2, 
	JAZ_xCircle, JAZ_qRest, JAZ_qHead, JAZ_gSlash2, JAZ_gSlash3, JAZ_brNatSm=180, JAZ_brDFlatSm, JAZ_repeat, JAZ_slash4, JAZ_perClef, JAZ_octB, JAZ_space2, JAZ_trill, JAZ_parallel, JAZ_15ma, 
	JAZ_dSharp=190, JAZ_breve, JAZ_coda, JAZ_dotAcc, JAZ_sl5, 
	JAZ_oDiaHead, JAZ_sl6, JAZ_dRest, JAZ_eRest, JAZ_oRest, 
	JAZ_bass8=200, JAZ_sl7, JAZ_hatDotB, JAZ_gNatural, JAZ_fp, JAZ_ffff, 
	JAZ_fff, JAZ_gDown, JAZ_hRest, JAZ_extFlagB, 
	JAZ_eFlagDown2=210, JAZ_dotBar, JAZ_repStart, JAZ_smSlash, JAZ_xRest,
	JAZ_mRest1, JAZ_mRest2, JAZ_mRest4, JAZ_tenutoDot2, JAZ_accentDot,
	JAZ_hHead=220, JAZ_eFlagUp2, JAZ_tenutoAccent, JAZ_harm3, JAZ_sl8, JAZ_sl9};
//SWING GLYPH ENCODING

enum {SWI_space=3,SWI_trem1, SWI_dSlash, SWI_sharp, SWI_brBig, SWI_signa, SWI_treble, 
	SWI_tenutoDot = 10, SWI_brLeft, SWI_brRight, SWI_pedOff, SWI_plus, SWI_comma, SWI_tenuto, SWI_dot, SWI_dBar, SWI_0,
	SWI_1=20, SWI_2, SWI_3, SWI_4, SWI_5, SWI_6, SWI_7, SWI_8, SWI_9, SWI_eDownSm,
	SWI_eUpSm=30,SWI_dotTenuto, SWI_staff, SWI_accent, SWI_bass, SWI_trem2, SWI_brFlat, SWI_alto, SWI_cutBracket, SWI_cut,
	SWI_eDown=40, SWI_mf, SWI_cresc, SWI_hDown, SWI_gSharp, SWI_eFlagDown, SWI_extFlagA, SWI_decresc, SWI_rMord, SWI_brNat,
	SWI_dia=50, SWI_mp, SWI_qDown, SWI_sFlagDown, SWI_sf, SWI_turn, SWI_fermA, SWI_treble8, SWI_dWhole, SWI_sDown,
	SWI_slashL=60, SWI_fz, SWI_brSharp, SWI_slashR, SWI_brDSharp, SWI_hatA, SWI_ledger, SWI_15mb, SWI_brSharp2, SWI_flat,
	SWI_commonBracket=70, SWI_common, SWI_eUp, SWI_f, SWI_arp, SWI_hUp, SWI_gFlat, SWI_eFlagUp, SWI_wRest2, SWI_mRest,
	SWI_wiggle=80, SWI_natural, SWI_harm, SWI_p, SWI_qUp, SWI_sFlagUp, SWI_s, SWI_bass15, SWI_fermB, SWI_hatB, 
	SWI_whole=90, SWI_sUp, SWI_tri, SWI_z, SWI_brFlatSm, SWI_bigDia, SWI_brEmpty, SWI_mordent, SWI_cresc2, SWI_decresc2,
	SWI_brDFlat=100, SWI_sfp, SWI_crescLong, SWI_decrescLong, SWI_crescShort, 
	SWI_mordLong2, SWI_decresShort,SWI_slR, SWI_slL, SWI_slR2,  
	SWI_slL2 = 110, SWI_dFlatBr, SWI_sffz, SWI_line1, SWI_line2, 
	SWI_line3, SWI_line4, SWI_accentTen, SWI_line5, SWI_wig1, 
	SWI_wig2=120, SWI_wig3, SWI_wig4, SWI_wig5, SWI_wig6, SWI_wig7, SWI_wig8,
	SWI_wig9, SWI_wig10, SWI_wig11, 
	SWI_wig12=130,SWI_treble15, SWI_ped, SWI_tuplet4, SWI_tuplet3, SWI_tuplet6, SWI_tuplet8, SWI_tuplet7, SWI_sfz, SWI_tRest, SWI_gQUp=140,SWI_tuplet2, SWI_slR3, SWI_hatDotA, SWI_wiggle13, SWI_glasses, SWI_pppp, SWI_tuplet5, SWI_triI, SWI_wiggle14, 
	SWI_downBow=150, SWI_diaSm, SWI_mordLong, SWI_sfpp, SWI_wRest, SWI_ppp, SWI_pp, SWI_dFlat, SWI_tuplet9, SWI_tuplet0, 
	SWI_m=160, SWI_trem3, SWI_null, SWI_xHead, SWI_tuplet1, SWI_w15, SWI_octA, SWI_ff, SWI_sRest, SWI_w16, 
	SWI_repeat2=170, SWI_equal, SWI_gFlag, SWI_gSlash, SWI_lv, SWI_lv2, 
	SWI_xCircle, SWI_qRest, SWI_qHead, SWI_gSlash2, 
	SWI_gSlash3=180, SWI_brNatSm, SWI_brDFlatSm, SWI_repeat, SWI_slash4, SWI_perClef, SWI_octB, SWI_space2, SWI_trill, SWI_parallel, 
	SWI_15ma=190, SWI_dSharp, SWI_breve, SWI_coda, SWI_dotAcc, SWI_sl5, 
	SWI_oDiaHead, SWI_sl6, SWI_dRest, SWI_eRest, 
	SWI_oRest=200, SWI_bass8, SWI_sl7, SWI_hatDotB, SWI_gNatural, SWI_fp, SWI_ffff, 
	SWI_fff, SWI_gDown, SWI_hRest, 
	SWI_extFlagB=210, SWI_eFlagDown2, SWI_dotBar, SWI_repStart, SWI_smSlash, SWI_xRest,
	SWI_mRest1, SWI_mRest2, SWI_mRest4, SWI_tenutoDot2, 
	SWI_accentDot=220,SWI_hHead, SWI_eFlagUp2, SWI_tenutoAccent, SWI_harm3, SWI_sl8, SWI_sl9};

//ENGRAVER GLYPH ENCODING
enum {ENG_space=3,ENG_trem1,
	ENG_dSlash=5, ENG_sharp, ENG_qSharp, ENG_signa, ENG_treble, 
	ENG_spikeB=10, ENG_brLeft, ENG_brRight, ENG_pedOff, ENG_plus,
	ENG_comma=15, ENG_tenuto, ENG_dot, ENG_dBar, ENG_0,
	ENG_1=20, ENG_2, ENG_3, ENG_4, ENG_5,
	ENG_6=25, ENG_7, ENG_8, ENG_9, ENG_percWide,
	ENG_downBow2=30, ENG_dotTenuto, ENG_staff, ENG_accent, ENG_bass,
	ENG_trem2=35, ENG_brFlat, ENG_alto, ENG_cut, ENG_fTrem,
	ENG_fTrem2=40, ENG_mf, ENG_dHalf, ENG_lvB, ENG_eFlagDown,
	ENG_extFlagA=45, ENG_noteSharp, ENG_rMord, ENG_brNat, ENG_dia,
	ENG_mp=50, ENG_dQuarter, ENG_sFlagDown, ENG_sf, ENG_turn,
	ENG_fermA=55, ENG_treble8, ENG_dWhole, ENG_xCircle, ENG_smNoteSharp,
	ENG_fz=60, ENG_brLeft2, ENG_stem, ENG_brRight2, ENG_hatA,
	ENG_ledger=65, ENG_15mb, ENG_brSharp, ENG_flat, ENG_common,
	ENG_fTrem3=70, ENG_fTrem4, ENG_f, ENG_arp, ENG_xOval,
	ENG_lvA=75, ENG_eFlagUp, ENG_r, ENG_brNote, ENG_mordent, 
	ENG_natural=80, ENG_harm, ENG_p, ENG_sFlagUp, ENG_s,
	ENG_bass15=85, ENG_fermB, ENG_hatB, ENG_whole, ENG_wholeWhole,
	ENG_smNoteBr=90, ENG_z, ENG_brLeft3, ENG_bigDia, ENG_brRight3,
	ENG_wiggle=95, ENG_brDSharpSm, ENG_sfp, ENG_nlv0, ENG_nvl1,
	ENG_nlv2=100, ENG_dFlatBr=107, ENG_sffz, ENG_hlv0,
	ENG_hlv1=110, ENG_wlv0=118, ENG_treble15=127, ENG_ped, 
	ENG_sfz=134, ENG_tRest, ENG_bartokP, ENG_vBrack, ENG_hatDotA, ENG_square,
	ENG_spikeA=140, ENG_pppp, ENG_vBrack2, ENT_tri, ENG_upBow,
	ENG_downBow=145, ENG_nFlatBr,ENG_mordLong, ENG_sfpp, ENG_wRest, 
	ENG_ppp=150, ENG_pp, ENG_dFlat, ENG_dividers, ENG_trem3B,
	ENG_m=155, ENG_trem3, ENG_null, ENG_xHead, ENG_vBrack3, 
	ENG_brNoteFlat=160, ENG_octA, ENG_ff, ENG_sRest, ENG_repeat2,
	ENG_dotBar=165, ENG_thBrack, ENG_space2, ENG_qRest, ENG_qHead,
	ENG_sSquare=170, ENG_sTri, ENG_dWhole2, ENG_dWhole3, ENG_repeat, 
	ENG_slash2=175, ENG_perClef, ENG_octB, ENG_trill, ENG_parallel, 
	ENG_15ma=180, ENG_dSharp, ENG_breve, ENG_coda, ENG_dotAcc,
	ENG_sTriD=185, ENG_oDiaHead, ENG_sDiaHead, ENG_dRest, ENG_eRest, 
	ENG_oRest=190, ENG_bass8, ENG_smNoteNatBr, ENG_hatDotB, ENG_fp,
	ENG_ffff=195, ENG_fff, ENG_hRest, ENG_extFlagB, ENG_tenAccent, 
	ENG_brNoteNat=200, ENG_ddRest, ENG_smSlash, ENG_xRest, ENG_qFlat, 
	ENG_plusThick=205, ENG_tenDot, ENG_accentDot, ENG_hHead, ENG_accTenuto,
	ENG_smSlash2=210, ENG_bartokP2, ENG_xRest2, ENG_bass82};


enum {MAES_space=1,MAES_trem1, MAES_dSlash, MAES_sharp, MAES_qSharp, MAES_signa, MAES_treble, 
	MAES_spikeB = 8, MAES_brLeft, MAES_brRight, MAES_pedOff, MAES_plus, MAES_comma, MAES_tenuto, MAES_dot, MAES_dBar, MAES_0,
	MAES_1=18, MAES_2, MAES_3, MAES_4, MAES_5, MAES_6, MAES_7, MAES_8, MAES_9, MAES_eDownSm,
	MAES_eUpSm=28, MAES_dotTenuto, MAES_staff, MAES_accent, MAES_bass, MAES_trem2, MAES_brFlat, MAES_alto, MAES_cut, MAES_eDown,
	MAES_mf=38, MAES_gSlash, MAES_hDown, MAES_gSharp, MAES_eFlagDown, MAES_extFlagA, MAES_circle, MAES_rMord, MAES_brNat, MAES_dia,
	MAES_mp=48, MAES_qDown, MAES_sFlagDown, MAES_sf, MAES_turn, MAES_fermA, MAES_treble8B, MAES_dWhole, MAES_sDown, MAES_nail,
	MAES_fz=58, MAES_brSharp, MAES_stem, MAES_brDSharp, MAES_hatA, MAES_ledger, MAES_15mb, MAES_brSharp2, MAES_flat, MAES_common,
	MAES_eUp=68, MAES_f, MAES_arp, MAES_hUp, MAES_gFlat, MAES_eFlagUp, MAES_repDots, MAES_raTri, MAES_mordent, MAES_natural,
	MAES_harm=78, MAES_p, MAES_qUp, MAES_sFlagUp, MAES_s, MAES_bass8, MAES_fermB, MAES_hatB, MAES_whole, MAES_sUp,
	MAES_tri=88, MAES_z, MAES_brFlatSm, MAES_bigDia, MAES_brEmpty, MAES_wiggle, MAES_brDSharpSm, MAES_sfp, MAES_oct, MAES_plus2, 
	MAES_check=98, MAES_15, MAES_dWhole2, MAES_dotsOdd, MAES_tenAcc,MAES_accTen, MAES_dBar2, MAES_brDFlat, MAES_sffz, MAES_r, 
	MAES_sFlagUp2=108, MAES_eFlagUp2, MAES_sFlagDown2, MAES_eFlagDown2,MAES_n, MEAS_serpent, MAES_treble8, MAES_ped, MAES_tuplet4, MAES_tuplet3, 
	MAES_tuplet6=118, MAES_tuplet8, MAES_tuplet7, MAES_sfz, MAES_tRest, MAES_gQUp, MAES_tuplet2, MAES_spikeA, MAES_hatDotA, MAES_square, 
	MAES_spikeA2=128, MAES_pppp, MAES_tuplet5, MAES_triI, MAES_upBow, MAES_downBow, MAES_diaSm,MAES_mordLong, MAES_sfpp, MAES_wRest, 
	MAES_ppp=138, MAES_pp, MAES_dFlat, MAES_tuplet9, MAES_tuplet0, MAES_m, MAES_trem3, MAES_null, MAES_xHead, MAES_tuplet1, 
	MAES_rect=148, MAES_octA, MAES_ff, MAES_sRest, MAES_triD, MAES_repeat2, MAES_equal, MAES_gFlag, MAES_space2, MAES_slash1, 
	MAES_qRest=158, MAES_qHead, MAES_sSquare, MAES_sTri, MAES_brNatSm, MAES_brDFlatSm, MAES_repeat, MAES_slash2, MAES_perClef, MAES_octB, 
	MAES_spikeB2=168, MAES_trill, MAES_parallel, MAES_15ma, MAES_dSharp, MAES_breve, MAES_coda, MAES_dotAcc,MAES_sTriD, MAES_oDiaHead, 
	MAES_sDiaHead=178, MAES_dRest, MAES_eRest, MAES_oRest, MAES_bass8B, MAES_raTri2, MAES_hatDotB, MAES_gNat,MAES_fp, MAES_ffff, 
	MAES_fff=188, MAES_gDown, MAES_hRest, MAES_extFlagB, MAES_eFlagDown3, MAES_dotBar, MAES_qEquals, MAES_smSlash, MAES_xRest, MAES_qFlat,
	MAES_plusThick=198, MAES_harm2, MAES_tenDot, MAES_accentDot, MAES_hHead, MAES_eFlagUp3};
	

enum {MAESW_space=0, MAESW_qSharp, MAESW_signa, MAESW_treble, 
	MAESW_spikeB = 4, MAESW_brLeft, MAESW_brRight, MAESW_pedOff, MAESW_plus, MAESW_comma, MAESW_tenuto, MAESW_dot, MAESW_dBar, MAESW_0,
	MAESW_1=14, MAESW_2, MAESW_3, MAESW_4, MAESW_5, MAESW_6, MAESW_7, MAESW_8, MAESW_9, MAESW_eDownSm,
	MAESW_eUpSm=24, MAESW_dotTenuto, MAESW_staff, MAESW_accent, MAESW_bass, MAESW_trem2, MAESW_brFlat, MAESW_alto, MAESW_cut, MAESW_eDown,
	MAESW_mf=34, MAESW_gSlash, MAESW_hDown, MAESW_gSharp, MAESW_eFlagDown, MAESW_extFlagA, MAESW_circle, MAESW_rMord, MAESW_brNat, MAESW_dia,
	MAESW_mp=44, MAESW_qDown, MAESW_sFlagDown, MAESW_sf, MAESW_turn, MAESW_fermA, MAESW_treble8B, MAESW_dWhole, MAESW_sDown, MAESW_nail,
	MAESW_fz=54, MAESW_brSharp, MAESW_stem, MAESW_brDSharp, MAESW_hatA, MAESW_ledger, MAESW_15mb, MAESW_brSharp2, MAESW_flat, MAESW_common,
	MAESW_eUp=64, MAESW_f, MAESW_arp, MAESW_hUp, MAESW_gFlat, MAESW_eFlagUp, MAESW_repDots, MAESW_raTri, MAESW_mordent, MAESW_natural,
	MAESW_harm=74, MAESW_p, MAESW_qUp, MAESW_sFlagUp, MAESW_s, MAESW_bass8, MAESW_fermB, MAESW_hatB, MAESW_whole, MAESW_sUp,
	MAESW_tri=84, MAESW_z, MAESW_brFlatSm, MAESW_bigDia, MAESW_brEmpty, MAESW_wiggle, MAESW_brDSharpSm, MAESW_sfp, MAESW_oct, MAESW_plus2, 
	MAESW_check=94, MAESW_15, MAESW_dWhole2, MAESW_dotsOdd, MAESW_tenAcc,MAESW_accTen, MAESW_dBar2, MAESW_brDFlat, MAESW_sffz, MAESW_r, 
	MAESW_sFlagUp2=104, MAESW_eFlagUp2, MAESW_sFlagDown2, MAESW_eFlagDown2,MAESW_n, MEASW_serpent, MAESW_treble8, MAESW_ped, MAESW_tuplet4, MAESW_tuplet3, 
	MAESW_tuplet6=114, MAESW_tuplet8, MAESW_tuplet7, MAESW_sfz, MAESW_tRest, MAESW_gQUp, MAESW_tuplet2, MAESW_spikeA, MAESW_hatDotA, MAESW_square, 
	MAESW_spikeA2=124, MAESW_pppp, MAESW_tuplet5, MAESW_triI, MAESW_upBow, MAESW_downBow, MAESW_diaSm,MAESW_mordLong, MAESW_sfpp, MAESW_wRest, 
	MAESW_ppp=134, MAESW_pp, MAESW_dFlat, MAESW_tuplet9, MAESW_tuplet0, MAESW_m, MAESW_trem3, MAESW_null, MAESW_xHead, MAESW_tuplet1, 
	MAESW_rect=144, MAESW_octA, MAESW_ff, MAESW_sRest, MAESW_triD, MAESW_repeat2, MAESW_equal, MAESW_gFlag, MAESW_space2, MAESW_slash1, 
	MAESW_qRest=154, MAESW_qHead, MAESW_sSquare, MAESW_sTri, MAESW_brNatSm, MAESW_brDFlatSm, MAESW_repeat, MAESW_slash2, MAESW_perClef, MAESW_octB, 
	MAESW_spikeB2=164, MAESW_trill, MAESW_parallel, MAESW_dSharp, MAESW_breve, MAESW_coda, MAESW_dotAcc, MAESW_sTriD, MAESW_oDiaHead, 
	MAESW_sDiaHead=173, MAESW_dRest, MAESW_eRest, MAESW_oRest, MAESW_bass8B, MAESW_raTri2, MAESW_hatDotB, MAESW_gNat,MAESW_fp, MAESW_ffff, 
	MAESW_fff=183, MAESW_gDown, MAESW_hRest, MAESW_extFlagB,  MAESW_dotBar, MAESW_qEquals, MAESW_smSlash, MAESW_xRest, MAESW_qFlat,
	MAESW_plusThick=192, MAESW_harm2, MAESW_tenDot, MAESW_accentDot, MAESW_hHead, MAESW_eFlagUp3, MAESW_space3, MAESW_15ma,
	MAESW_trem1=200, MAESW_dSlash, MAESW_sharp, MAESW_eFlagDown3 };

/*

 enum {MAES_space=3,MAES_trem1, MAES_dSlash, MAES_sharp, MAES_qSharp, MAES_signa, MAES_treble, 
 MAES_spikeB = 10, MAES_brLeft, MAES_brRight, MAES_pedOff, MAES_plus, MAES_comma, MAES_tenuto, MAES_dot, MAES_dBar, MAES_0,
 MAES_1=20, MAES_2, MAES_3, MAES_4, MAES_5, MAES_6, MAES_7, MAES_8, MAES_9, MAES_eDownSm,
 MAES_eUpSm=30, MAES_dotTenuto, MAES_staff, MAES_accent, MAES_bass, MAES_trem2, MAES_brFlat, MAES_alto, MAES_cut, MAES_eDown,
 MAES_mf=40, MAES_gSlash, MAES_hDown, MAES_gSharp, MAES_eFlagDown, MAES_extFlagA, MAES_circle, MAES_rMord, MAES_brNat, MAES_dia,
 MAES_mp=50, MAES_qDown, MAES_sFlagDown, MAES_sf, MAES_turn, MAES_fermA, MAES_treble8B, MAES_dWhole, MAES_sDown, MAES_nail,
 MAES_fz=60, MAES_brSharp, MAES_stem, MAES_brDSharp, MAES_hatA, MAES_ledger, MAES_15mb, MAES_brSharp2, MAES_flat, MAES_common,
 MAES_eUp=70, MAES_f, MAES_arp, MAES_hUp, MAES_gFlat, MAES_eFlagUp, MAES_repDots, MAES_raTri, MAES_mordent, MAES_natural,
 MAES_harm=80, MAES_p, MAES_qUp, MAES_sFlagUp, MAES_s, MAES_bass8, MAES_fermB, MAES_hatB, MAES_whole, MAES_sUp,
 MAES_tri=90, MAES_z, MAES_brFlatSm, MAES_bigDia, MAES_brEmpty, MAES_wiggle, MAES_brDSharpSm, MAES_sfp, MAES_oct, MAES_plus2, MAES_check=100, MAES_15, MAES_dWhole2, MAES_dotsOdd, MAES_tenAcc,MAES_accTen, MAES_dBar2, MAES_brDFlat, MAES_sffz, MAES_r, MAES_sFlagUp2=110, MAES_eFlagUp2, MAES_sFlagDown2, MAES_eFlagDown2,MAES_n, MEAS_serpent, MAES_treble8, MAES_ped, MAES_tuplet4, MAES_tuplet3, 
 MAES_tuplet6=120, MAES_tuplet8, MAES_tuplet7, MAES_sfz, MAES_tRest, MAES_gQUp, MAES_tuplet2, MAES_spikeA, MAES_hatDotA, MAES_square, 
 MAES_spikeA2=130, MAES_pppp, MAES_tuplet5, MAES_triI, MAES_upBow, MAES_downBow, MAES_diaSm,MAES_mordLong, MAES_sfpp, MAES_wRest, MAES_ppp=140, MAES_pp, MAES_dFlat, MAES_tuplet9, MAES_tuplet0, MAES_m, MAES_trem3, MAES_null, MAES_xHead, MAES_tuplet1, MAES_rect=150, MAES_octA, MAES_ff, MAES_sRest, MAES_triD, MAES_repeat2, MAES_equal, MAES_gFlag, MAES_space2, MAES_slash1, 
 MAES_qRest=160, MAES_qHead, MAES_sSquare, MAES_sTri, MAES_brNatSm, MAES_brDFlatSm, MAES_repeat, MAES_slash2, MAES_perClef, MAES_octB, 
 MAES_spikeB2=170, MAES_trill, MAES_parallel, MAES_15ma, MAES_dSharp, MAES_breve, MAES_coda, MAES_dotAcc,MAES_sTriD, MAES_oDiaHead, 
 MAES_sDiaHead=180, MAES_dRest, MAES_eRest, MAES_oRest, MAES_bass8B, MAES_raTri2, MAES_hatDotB, MAES_gNat,MAES_fp, MAES_ffff, MAES_fff=190, MAES_gDown, MAES_hRest, MAES_extFlagB, MAES_eFlagDown3, MAES_dotBar, MAES_qEquals, MAES_smSlash, MAES_xRest, MAES_qFlat,
 MAES_plusThick=200, MAES_harm2, MAES_tenDot, MAES_accentDot, MAES_hHead, MAES_eFlagUp3};
*/
//OPUS GLYPH ENCODING
enum {OPUS_space=0, OPUS_1, OPUS_2, OPUS_3, OPUS_4, 
	OPUS_5=5, OPUS_6, OPUS_7, OPUS_8, OPUS_9,
	OPUS_accent=10, OPUS_bass, OPUS_alto, OPUS_cut, OPUS_eDown, 
	OPUS_hDown=15, OPUS_eFlagDown, OPUS_extFlagA, OPUS_rMord, OPUS_oDiaHead,
	OPUS_qDown=20, OPUS_sFlagDown, OPUS_turn, OPUS_fermA, OPUS_dWhole, 
	OPUS_sDown, OPUS_hatA, OPUS_flat, OPUS_common, OPUS_eUp,
	OPUS_hUp=30, OPUS_eFlagUp, OPUS_mordent, OPUS_natural, OPUS_harm, 
	OPUS_qUp, OPUS_sFlagUp,OPUS_fermB, OPUS_hatB, OPUS_whole,
	OPUS_sUp=40, OPUS_wiggle, OPUS_ped, OPUS_tRest, OPUS_spikeA, 
	OPUS_upBow, OPUS_downBow, OPUS_mordLong, OPUS_wRest, OPUS_dFlat,
	OPUS_xHead=50, OPUS_sRest, OPUS_qRest, OPUS_qHead, OPUS_repeat, 
	OPUS_perClef, OPUS_trill, OPUS_dSharp, OPUS_breve, OPUS_coda,
	OPUS_sDiaHead=60, OPUS_eRest, OPUS_oRest, OPUS_hRest, OPUS_extFlagB, 
	OPUS_xRest, OPUS_hHead, OPUS_signa, OPUS_dSlash, OPUS_sharp, 
	OPUS_pedOff=70, OPUS_treble, OPUS_spikeB, OPUS_tenuto, OPUS_plus,
	OPUS_comma, OPUS_0, OPUS_dot, OPUS_dBar, OPUS_trem, OPUS_trem2
};

/*  OLD ENCODING.....

enum {OPUS_space=1, OPUS_dSlash, OPUS_sharp, OPUS_signa, 
	OPUS_treble=5, OPUS_spikeB, OPUS_pedOff, OPUS_plus, OPUS_comma, 
	OPUS_tenuto=10, OPUS_dot, OPUS_dBar, OPUS_0, OPUS_1, 
	OPUS_2=15, OPUS_3, OPUS_4, OPUS_5, OPUS_6, 
	OPUS_7=20, OPUS_8, OPUS_9, OPUS_accent, OPUS_bass, 
	OPUS_alto=25, OPUS_cut, OPUS_eDown, OPUS_hDown, OPUS_eFlagDown, 
	OPUS_extFlagA=30, OPUS_rMord, OPUS_oDiaHead, OPUS_qDown, OPUS_sFlagDown, 
	OPUS_turn=35, OPUS_fermA, OPUS_dWhole, OPUS_sDown, OPUS_hatA,
	OPUS_flat=40, OPUS_common, OPUS_eUp, OPUS_hUp, OPUS_eFlagUp, 
	OPUS_mordent=45, OPUS_natural, OPUS_harm, OPUS_qUp, OPUS_sFlagUp,
	OPUS_fermB=50, OPUS_hatB, OPUS_whole, OPUS_sUp, OPUS_wiggle, 
	OPUS_ped=55, OPUS_tRest, OPUS_spikeA, OPUS_upBow, OPUS_downBow, 
	OPUS_mordLong=60, OPUS_wRest, OPUS_dFlat, OPUS_xHead, OPUS_sRest, 
	OPUS_qRest=65, OPUS_qHead, OPUS_repeat, OPUS_perClef, OPUS_trill,
	OPUS_dSharp=70, OPUS_breve, OPUS_coda, OPUS_sDiaHead, OPUS_eRest,
	OPUS_oRest=75, OPUS_hRest, OPUS_extFlagB, OPUS_xRest, OPUS_hHead };

*/ 
 
/*
enum {OPUS_space=1, OPUS_dSlash, OPUS_sharp, OPUS_signa, 
	OPUS_treble=5, OPUS_spikeB, OPUS_pedOff, OPUS_plus, OPUS_comma, 
	OPUS_tenuto=10, OPUS_dot, OPUS_dBar, OPUS_0, OPUS_1, 
	OPUS_2=15, OPUS_3, OPUS_4, OPUS_5, OPUS_6, 
	OPUS_7=20, OPUS_8, OPUS_9, OPUS_accent, OPUS_bass, 
	OPUS_alto=25, OPUS_cut, OPUS_eDown, OPUS_hDown, OPUS_eFlagDown, 
	OPUS_extFlagA=30, OPUS_rMord, OPUS_oDiaHead, OPUS_qDown, OPUS_sFlagDown, 
	OPUS_turn=35, OPUS_fermA, OPUS_dWhole, OPUS_sDown, OPUS_hatA,
	OPUS_flat=40, OPUS_common, OPUS_eUp, OPUS_hUp, OPUS_eFlagUp, 
	OPUS_mordent=45, OPUS_natural, OPUS_harm, OPUS_qUp, OPUS_sFlagUp,
	OPUS_fermB=50, OPUS_hatB, OPUS_whole, OPUS_sUp, OPUS_wiggle, 
	OPUS_ped=55, OPUS_tRest, OPUS_spikeA, OPUS_upBow, OPUS_downBow, 
	OPUS_mordLong=60, OPUS_wRest, OPUS_dFlat, OPUS_xHead, OPUS_sRest, 
	OPUS_qRest=65, OPUS_qHead, OPUS_repeat, OPUS_perClef, OPUS_trill,
	OPUS_dSharp=70, OPUS_breve, OPUS_coda, OPUS_sDiaHead, OPUS_eRest,
	OPUS_oRest=75, OPUS_hRest, OPUS_extFlagB, OPUS_xRest, OPUS_hHead };*/
/*	
enum {
	OPUS_tuplet0=9,OPUS_tuplet1, OPUS_tuplet2, OPUS_tuplet3, OPUS_tuplet4, OPUS_tuplet5,
	OPUS_tuplet6, OPUS_tuplet7, OPUS_tuplet8, OPUS_tuplet9
};

#define OPUS_f 38
#define OPUS_m 43
#define OPUS_p 44
#define OPUS_r 46
#define OPUS_s 47
#define OPUS_z 51

*/


enum {
	OPUS_tuplet0=28,OPUS_tuplet1=26, OPUS_tuplet2=29, OPUS_tuplet3, OPUS_tuplet4, OPUS_tuplet5,
	OPUS_tuplet6, OPUS_tuplet7, OPUS_tuplet8=47, OPUS_tuplet9
};


#define OPUS_f 74
#define OPUS_m 4
#define OPUS_p 5
#define OPUS_r 7
#define OPUS_s 8
#define OPUS_z 12


enum {INKPEN_space=0, INKPEN_comma, INKPEN_tenuto, INKPEN_dot, INKPEN_perClef2, 
	INKPEN_0, INKPEN_1, INKPEN_2, INKPEN_3, INKPEN_4, 
	
	INKPEN_5, INKPEN_6, INKPEN_7, INKPEN_8, INKPEN_9,	
	INKPEN_accent, INKPEN_bass, INKPEN_alto, INKPEN_cut, INKPEN_eDown, 
//20	
	INKPEN_hDown, INKPEN_eFlagDown, INKPEN_rMord, INKPEN_oDiaHead, INKPEN_sFlagDown, 	
	INKPEN_turn, INKPEN_fermA, INKPEN_dWhole, INKPEN_sDown, INKPEN_hatA, 
	
	INKPEN_flat, INKPEN_common, INKPEN_eUp, INKPEN_hUp, INKPEN_eFlagUp, 
	INKPEN_wiggle, INKPEN_natural, INKPEN_harm, INKPEN_qUp, INKPEN_fermB,
	
	INKPEN_hatB, INKPEN_whole, INKPEN_sUp, INKPEN_mordent, INKPEN_ped, 
	INKPEN_tRest, INKPEN_spikeA, INKPEN_upBow, INKPEN_downBow, INKPEN_mordLong,
//50	
	INKPEN_wRest, INKPEN_dFlat, INKPEN_xHead, INKPEN_sRest, INKPEN_qRest, 
	INKPEN_qHead, INKPEN_repeat, INKPEN_perClef, INKPEN_trill, INKPEN_dSharp,
	
	INKPEN_breve, INKPEN_coda, INKPEN_sDiaHead, INKPEN_eRest, INKPEN_oRest, 
	INKPEN_hRest, INKPEN_extFlagB, INKPEN_xRest, INKPEN_hHead, INKPEN_signa,
	
	INKPEN_dSlash, INKPEN_sharp, INKPEN_pedOff, INKPEN_treble, INKPEN_spikeB,
	INKPEN_extFlagA, INKPEN_sFlagUp, INKPEN_qDown, INKPEN_space2, INKPEN_trem,
	INKPEN_trem2, INKPEN_space3, INKPEN_perClef3, INKPEN_plus
};


enum {
	INKPEN_tuplet0=37, INKPEN_tuplet1=18, INKPEN_tuplet2, INKPEN_tuplet3, INKPEN_tuplet4, INKPEN_tuplet5,
	INKPEN_tuplet6, INKPEN_tuplet7, INKPEN_tuplet8, INKPEN_tuplet9
};

#define INKPEN_f 43
#define INKPEN_m 56
#define INKPEN_p 54
#define INKPEN_r 67
#define INKPEN_s 68
#define INKPEN_z 72
