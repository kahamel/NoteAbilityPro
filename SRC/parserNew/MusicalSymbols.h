#ifndef MusicalSymbols_H
#define MusicalSymbols_H

/*
	GUIDO Library
	Copyright (C) 2002  Holger Hoos, Juergen Kilian, Kai Renz
	Copyright (C) 2003  Grame

	This library is free software; you can redistribute it and/or
	modify it under the terms of the GNU Lesser General Public
	License as published by the Free Software Foundation; either
	version 2.1 of the License, or (at your option) any later version.

	This library is distributed in the hope that it will be useful,
	but WITHOUT ANY WARRANTY; without even the implied warranty of
	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
	Lesser General Public License for more details.

	You should have received a copy of the GNU Lesser General Public
	License along with this library; if not, write to the Free Software
	Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA

 */

// -> (JB) - Was char consts for scriabin / guido2

/** \brief A collection of constants defining each musical symbol.

	Those constants currently match the character constants of corresponding symbols
	in the Guido2 (scriabin) font, but it will no more be the case in a near futur.

	ie. each score rendering function that takes a MusicalSymbolID as a parameter will
	have to convert it into an ascii character value  (if it uses musical fonts
	for score rendering).

	A kMaxMusicalSymbolID constant is provided for the creation of "symbolID" to 
	"anything-else" convertion tables:

			Foo mySymbolToFooTable [ kMaxMusicalSymbolID ];
	
*/

/* 
	These constants appears to index the Musical Fonts glyphs through Windows Latin 1 (western) Encoding

	This is highly terrible to port accross different plateforms. Now, the MacOS implementation
	bypass thoses annoying encodings issues and pick directly the TTF glyphs.
	
*/

const int kMaxMusicalSymbolID	= 256;

typedef const unsigned char ConstMusicalSymbolID;	// will be replaced by const unsigned int

ConstMusicalSymbolID kNoneSymbol			= 0;	// must stay = 0
ConstMusicalSymbolID kEmptySymbol			= 32;	// must stay = 0

ConstMusicalSymbolID kSharpSymbol			= 35;
ConstMusicalSymbolID kDSharpSymbol			= 180;	// 0xB4 > 127 ! (also crosshead)
ConstMusicalSymbolID kFlatSymbol			= 98;	// 0x62
ConstMusicalSymbolID kDFlatSymbol			= 134;	// 0x86 > 127 ! (bb) also 72 (on MacOS)
ConstMusicalSymbolID kNaturalSymbol			= 110;	//0x6E
	
ConstMusicalSymbolID kNoteDotSymbol	 		= 46;
ConstMusicalSymbolID kStaffLineSymbol	 	= 89;
ConstMusicalSymbolID kStaffSymbol			= '=';	// TODO: replace by its value (61 ?)
ConstMusicalSymbolID kFinishBarSymbol	 	= 92;	
// renamed ConstMusicalSymbolID kHelpLineSymbol	 	= 95;	// Ledger line
ConstMusicalSymbolID kLedgerLineSymbol	 	= 95;	// Ledger line
ConstMusicalSymbolID kBembelSymbol			= 164;	// 0xA4 > 127 !	(amphore)

ConstMusicalSymbolID kAccoladeSymbol	 	= 171;	// 0xAB > 127 !	
//renamed ConstMusicalSymbolID kAccoladeRightSymbol	= '}';	// TODO: replace by its value
ConstMusicalSymbolID kRepeatEndSymbol	= '}';	// TODO: replace by its value

/*
ConstMusicalSymbolID kStemUp1Symbol			= 151;	// > 127 ! (vertical line, junction to the head)
ConstMusicalSymbolID kStemUp2Symbol			= 219;	// > 127 ! (vertical line a little longer)

ConstMusicalSymbolID kStemDown1Symbol		= 150;	// > 127 ! (vertical line, junction to the head)
ConstMusicalSymbolID kStemDown2Symbol		= 218;	// > 127 ! (vertical line a little longer)
*/

ConstMusicalSymbolID kStemUp1Symbol			= 219;	// > 127 ! (vertical line, junction to the head)
ConstMusicalSymbolID kStemUp2Symbol			= 151;	// > 127 ! (vertical line a little longer)

ConstMusicalSymbolID kStemDown1Symbol		= 218;	// > 127 ! (vertical line, junction to the head)
ConstMusicalSymbolID kStemDown2Symbol		= 150;	// > 127 ! (vertical line a little longer)


ConstMusicalSymbolID kBarGSSymbol	 		= 101;	
ConstMusicalSymbolID kBarSymbol				= 139;	// 0x9B > 127 !

ConstMusicalSymbolID kClefViolin			=  38;
ConstMusicalSymbolID kClefBass				=  63;
ConstMusicalSymbolID kClefBratsche			=  66;

ConstMusicalSymbolID kP4Symbol				= 165;	// 0xA5 > 127 ! // Rests
ConstMusicalSymbolID kP8Symbol				= 97;	  
ConstMusicalSymbolID kP16Symbol				= 64;	  
ConstMusicalSymbolID kP32Symbol				= 174;	// 0xAE > 127 !
ConstMusicalSymbolID kP64Symbol				= 108;	  
ConstMusicalSymbolID kP128Symbol			= 47;	  

ConstMusicalSymbolID kIntensFSymbol			= 102;	  
ConstMusicalSymbolID kIntensFFSymbol		= 131;	 // > 127 !
ConstMusicalSymbolID kIntensFFFSymbol		= 39;	  
ConstMusicalSymbolID kIntensFFFFSymbol		= 115;	  
ConstMusicalSymbolID kIntensPSymbol			= 112;	  
ConstMusicalSymbolID kIntensPPSymbol		= 132;	 // 0x84 > 127 !	  
ConstMusicalSymbolID kIntensMFSymbol		= 70;	  
ConstMusicalSymbolID kIntensMPSymbol		= 80;	  
ConstMusicalSymbolID kIntensSFSymbol		= 83;	  

ConstMusicalSymbolID kFlag8UpSymbol			= 'j';			// notestem flags
ConstMusicalSymbolID kFlag8DownSymbol		= 'J';  
ConstMusicalSymbolID kFlag16UpSymbol		= 'k';
ConstMusicalSymbolID kFlag16DownSymbol		= 'K'; 
ConstMusicalSymbolID kFlag32UpSymbol		= 221;			// SCR_32UP,  	// > 127 !
ConstMusicalSymbolID kFlag32DownSymbol		= 222;			// SCR_32DOWN, 	// > 127 !
ConstMusicalSymbolID kFlag64UpSymbol		= 's'; 	// Not in font, use the Flag32 !  's'; 
ConstMusicalSymbolID kFlag64DownSymbol		= 'S';  // Not in font, use the Flag32 !  'S';

ConstMusicalSymbolID kStaccatoSymbol		= '.';
ConstMusicalSymbolID kAccentSymbol			= '>';
ConstMusicalSymbolID kMarcatoUpSymbol		= 94;	// 0x5E
ConstMusicalSymbolID kMarcatoDownSymbol		= 'v'; 	// 118; //0x76
ConstMusicalSymbolID kTenutoSymbol			= '-';
ConstMusicalSymbolID kFermataUpSymbol		= 'U'; 	// 0x55 // 85 (up) ?
ConstMusicalSymbolID kFermataDownSymbol		= 117; 	// 0x75 // 85 (up) ?
ConstMusicalSymbolID kBreathMarkSymbol		= ',';	// 0x2C

ConstMusicalSymbolID kCSymbol				= 'c';
ConstMusicalSymbolID kC2Symbol				= 'C';
	
// renamed ConstMusicalSymbolID kRightBracketSymbol	= ']';
ConstMusicalSymbolID kRepeatBeginSymbol	= ']';

ConstMusicalSymbolID kHalfDiamondHeadSymbol	= 79; 		// (JB) added (MacOS) 
ConstMusicalSymbolID kFullDiamondHeadSymbol	= 81; 		// (JB) added (MacOS) 
ConstMusicalSymbolID kLongaHeadSymbol		= 87; 		// 0x57	// (JB) added longanote (2 x whole note)

ConstMusicalSymbolID kWholeNoteHeadSymbol	= 119; 		// 0x77
ConstMusicalSymbolID kHalfNoteHeadSymbol	= 69; 		// SCR_HALFNOTEHEAD,
ConstMusicalSymbolID kFullHeadSymbol		= 88; 		// SCR_FULLHEAD,
ConstMusicalSymbolID kXHeadSymbol			= 191;		// DF: added on sept 24 2004
ConstMusicalSymbolID kErrorHeadSymbol		= 191; 		// SCR_ERRORHEAD	> 127 !

ConstMusicalSymbolID kMordSymbol			= 'm'; 		// rename ? (GRTrill.cpp)
ConstMusicalSymbolID kCodaSymbol			= 230;		// 0xE6;
ConstMusicalSymbolID kSegnoSymbol			= 37; 		// 0x025;

#endif

