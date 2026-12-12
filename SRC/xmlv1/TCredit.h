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

#ifndef __TCredit__
#define __TCredit__

#include "TIdentification.h"
#include "TPartList.h"
#include "TScoreVisitor.h"
#include "TWork.h"
#include "TCreditWords.h"
#include "smartpointer.h"
#include "common.h"

namespace MusicXML 
{

/*!
\brief Contains credit text.

*/
class EXP TCredit : public TMusicData {
    
    public:
        
        EXP friend SMARTP<TCredit> newCredit();

        virtual void accept(TScoreVisitor& visitor);
		long add(const SCreditWords& elt);

		void setCreditPage(const string& pg);
		string		getCreditPage() const			{ return fCreditPage; }
		vvector<SCreditWords>& creditWords()        { return fCreditWordsList; }
		
//    protected:
        TCredit() {}
        virtual ~TCredit() {}
    private:
		string				fCreditPage;
        vvector<SCreditWords> fCreditWordsList;

		
};
typedef SMARTP<TCredit> SCredit;

} // namespace MusicXML


#endif
