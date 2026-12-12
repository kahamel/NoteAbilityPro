/*

  MusicXML Library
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

  Grame Research Laboratory, 9 rue du Garet, 69001 Lyon - France
  grame@grame.fr

*/

#ifndef __TCreditWords__
#define __TCreditWords__

#include "TIdentification.h"
#include "TPartList.h"
#include "TScoreVisitor.h"
#include "TWork.h"
#include "TDirection.h"
#include "smartpointer.h"

namespace MusicXML 
{

/*!
\brief Contains credit text.

*/
class EXP TCreditWords : public visitable, public smartable {
    
    public:
        
        EXP friend SMARTP<TCreditWords> newCreditWords();

        virtual void accept(TScoreVisitor& visitor);

		void setCreditText(SPageWords text);
		void setCreditVAlign(const string& va);
		void setCreditHAlign(const string& ha);
		SPageWords 	getCreditText()				{ return fCreditText; }
		string		getCreditVAlign() const		{ return fVAlign; }
 		string		getCreditHAlign() const		{ return fHAlign; }
		
//    protected:
        TCreditWords() {}
        virtual ~TCreditWords() {}
    private:
		string				fVAlign;
		string				fHAlign;
        SPageWords 			fCreditText;
		
};
typedef SMARTP<TCreditWords> SCreditWords;

} // namespace MusicXML


#endif
