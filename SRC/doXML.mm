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


#include "doXML.h"

#include "TMusicXMLFile.h"
#include "TXML2GuidoVisitor.h"
#include "TScore.h"
#import "Controller.h"
#import "GuidoConverter.h"


#include <iostream>
#include <fstream>
#include <sstream>


using namespace MusicXML;
using namespace std;



int processXML(const char *file)
{
//	ofstream myfile;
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
//	myfile.open ("/tmp/xml2guido.gmn");
//	myfile << gmn << endl;
//	myfile.close();
	passStream << gmn << endl;
	NSString *data = [NSString stringWithUTF8String:passStream.str().c_str()];
	
	[data writeToFile:@"/tmp/xml2guido.gmn" atomically:YES encoding:NSUTF8StringEncoding error:NULL];

	return 1;
}



