/*
 *  doXML.cpp
 *  NoteAbility
 *
 *  Created by Keith Hamel on 11/3/07.
 *  Copyright 2007 __MyCompanyName__. All rights reserved.
 *
 */
#include <iostream>
#include <fstream>
#include <sstream>

#include "doXML.h"

//#include "TMusicXMLFile.h"
//#include "TXML2GuidoVisitor.h"
//#include "TScore.h"


#import "Controller.h"
#import "GuidoConverter.h"


#include "xml.h"
#include "xmlfile.h"
#include "xmlreader.h"
#include "xml2guidovisitor.h"
#include "tree_browser.h"

using namespace MusicXML;
//{
using namespace std;



int processXML(const char *file)
{
	std::stringstream passStream;
	bool generateBars = false;
	xmlreader r;
	SXMLFile xmlfile;
	xmlfile = r.read(file);
	if (xmlfile) {
		Sxmlelement st = xmlfile->elements();
		if (st) {
			xml2guidovisitor v(true, true, generateBars);
			tree_browser<xmlelement> browser(&v);
			browser.browse(*st);
			Sguidoelement gmn = v.current();
			passStream << gmn << endl;
			NSString *data = [NSString stringWithUTF8String:passStream.str().c_str()];
			[data writeToFile:@"/tmp/xml2guido.gmn" atomically:YES encoding:NSUTF8StringEncoding error:NULL];
			return 1;
		}
	}
	return 0;
}
	
/*
	std::stringstream passStream;
    TXML2GuidoVisitor c(true, true, false);
    TMusicXMLFile reader;
	fprintf(stderr, "about to read %s\n", file);
    SScore score = reader.read(file);
    if (score == NULL) {
        cerr << "Parse error" << endl;
        return 0;
    }
	score->accept(c);
	Sguidoelement gmn = c.current();
	passStream << gmn << endl;
	NSString *data = [NSString stringWithUTF8String:passStream.str().c_str()];
	[data writeToFile:@"/tmp/xml2guido.gmn" atomically:YES encoding:NSUTF8StringEncoding error:NULL];
	*/

//} // namespace MusicXML
