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


#import "NWAll.h"
#import "MIDIController.h"

#include <CoreFoundation/CoreFoundation.h>
#import <CoreMIDI/CoreMIDI.h>

#define SYSEX_LENGTH 1024
#define KEY_ON 1
#define KEY_OFF 0
#define NO_ENDPOINT -1
#define NO_DRIVER -1
#define NUM_BANKS 8
#define MAX_MIDI_PORTS 16

@implementation MIDIController

@synthesize driversIn, driversOut, notes;

static MIDIClientRef midiClient;
static MIDIPortRef inPort;
static MIDIPortRef outPort;
static MIDIEndpointRef inputEndPoint = NO_ENDPOINT;
static MIDIEndpointRef previousInputEndPoint = NO_ENDPOINT;
static MIDIEndpointRef outputEndPoint = NO_ENDPOINT;
/***********************************/
/* bankArray holds the driver index for each bank */
/* bank a would be bank[0], bank b would be bank[1] */
/* activeMIDIOutputs have info on which drivers are active (in order) */
/***********************************/

static MIDIEndpointRef endPointArray[MAX_MIDI_PORTS]= {NO_ENDPOINT, NO_ENDPOINT, NO_ENDPOINT, NO_ENDPOINT, NO_ENDPOINT, NO_ENDPOINT, NO_ENDPOINT, NO_ENDPOINT,
    NO_ENDPOINT, NO_ENDPOINT, NO_ENDPOINT, NO_ENDPOINT, NO_ENDPOINT, NO_ENDPOINT, NO_ENDPOINT, NO_ENDPOINT};
/*------------------------------------*/
/*------------------------------------*/
- (id)init {
    if (self = [super init]) {
        notes = [[NSMutableArray alloc] init];
        driversIn = [[NSMutableArray alloc] init];
        driversOut = [[NSMutableArray alloc] init];
        [self setupMidi];
    }
    return self;
}
/*------------------------------------*/
/*------------------------------------*/
- (void)setupMidi
{
    checkError(MIDIClientCreate(CFSTR("NAPro MIDI client"), NULL, NULL, &midiClient), "MIDI client creation error");
    checkError(MIDIInputPortCreate(midiClient, CFSTR("NAPro Input Port"), midiInputCallback, (__bridge_retained void *)self, &inPort), "MIDI input port error");
    checkError(MIDIOutputPortCreate(midiClient, CFSTR("NAPro Output Port"), &outPort), "MIDI input port error");
    
/*  IOS ONLY
    MIDINetworkSession* session = [MIDINetworkSession defaultSession];
    session.enabled = YES;
    session.connectionPolicy = MIDINetworkConnectionPolicy_Anyone;
*/
    [self getInputSources];
    [self getOutputSources];
}
/*------------------------------------*/
/*------------------------------------*/
- (void)getInputSources
{
    unsigned long sourceCount = MIDIGetNumberOfSources();
    [driversIn removeAllObjects];
    for (int i = 0; i < sourceCount && i < MAX_MIDI_PORTS; ++i) {
        MIDIEndpointRef endPoint = MIDIGetSource(i);
        CFStringRef endPointName = NULL;
        OSStatus err = MIDIObjectGetStringProperty(endPoint, kMIDIPropertyName, &endPointName);
        if (err == noErr) {
            MIDIEntityRef entityOfEndpoint;
            OSStatus entityError = MIDIEndpointGetEntity(endPoint, &entityOfEndpoint);
            if(entityError == noErr || entityError == -10842) {
                CFStringRef deviceName;
                MIDIDeviceRef deviceOfEntity;
                OSStatus deviceError = MIDIEntityGetDevice(entityOfEndpoint, &deviceOfEntity);
                if(deviceError == noErr) {
                    MIDIObjectGetStringProperty(deviceOfEntity, kMIDIPropertyName, &deviceName);
                    [driversIn addObject: [NSString stringWithFormat: @"%@ %@", (__bridge NSString *)deviceName, (__bridge NSString *)endPointName]];
                }
                else [driversIn addObject: (__bridge NSString *) endPointName];
            }
        }
    }
}
/*------------------------------------*/
/*------------------------------------*/
- (void)connectToInputDriverNumber:(NSInteger)whichDriver
{
    OSStatus err;
    if (whichDriver >= MIDIGetNumberOfSources()) {
        inputEndPoint = NO_ENDPOINT;
        previousInputEndPoint = NO_ENDPOINT;
    }
    else {
        if (previousInputEndPoint != NO_ENDPOINT) {
            err = MIDIPortDisconnectSource(inPort, previousInputEndPoint);
        }
        inputEndPoint = MIDIGetSource(whichDriver);
        err = MIDIPortConnectSource(inPort, inputEndPoint, NULL);
        if (err == noErr) {
            previousInputEndPoint = inputEndPoint;
        }
        else {
            inputEndPoint = NO_ENDPOINT;
            previousInputEndPoint = NO_ENDPOINT;
        }
    }
}
/*------------------------------------*/
/*------------------------------------*/
- (void)connectToOutputDriverNumber:(NSInteger)whichDriver
{
/*
    if (whichDriver >= MIDIGetNumberOfDestinations()) {
        outputEndPoint = NO_ENDPOINT;
    }
    else {
        MIDIEndpointRef endPoint = MIDIGetDestination(whichDriver);
        if (endPoint) {
            outputEndPoint = endPoint;
        }
    }
 */
}
/*------------------------------------*/
/*------------------------------------*/
- (void)getOutputSources
{
    unsigned long destCount = MIDIGetNumberOfDestinations();
    [driversOut removeAllObjects];
    for (int i = 0; i < MAX_MIDI_PORTS; ++i) endPointArray[i] = NO_ENDPOINT;
    for (int i = 0; i < destCount && i < MAX_MIDI_PORTS; ++i) {
        MIDIEndpointRef endPoint = MIDIGetDestination(i);
        CFStringRef endPointName = NULL;
        endPointArray[i] = endPoint;
        OSStatus err = MIDIObjectGetStringProperty(endPoint, kMIDIPropertyName, &endPointName);
        if (err == noErr) {
            MIDIEntityRef entityOfEndpoint;
            OSStatus entityError = MIDIEndpointGetEntity(endPoint, &entityOfEndpoint);
            if(entityError == noErr || entityError == -10842) {
                CFStringRef deviceName;
                MIDIDeviceRef deviceOfEntity;
                OSStatus deviceError = MIDIEntityGetDevice(entityOfEndpoint, &deviceOfEntity);
                if(deviceError == noErr) {
                    MIDIObjectGetStringProperty(deviceOfEntity, kMIDIPropertyName, &deviceName);
                    [driversOut addObject: [NSString stringWithFormat: @"%@ %@", (__bridge NSString *)deviceName, (__bridge NSString *)endPointName]];
                }
                else {
                    [driversOut addObject: (__bridge NSString *) endPointName];
                }
            }
        }
    }
 }
/*------------------------------------*/
/*------------------------------------*/
OSStatus connectMIDIInputSource(MIDIPortRef inputPort) {
    unsigned long sourceCount = MIDIGetNumberOfSources();
    for (int i = 0; i < sourceCount; ++i) {
        
        
        MIDIEndpointRef endPoint = MIDIGetSource(i);
        CFStringRef endPointName = NULL;
        CFStringRef deviceName = NULL;
        OSStatus err =  MIDIObjectGetStringProperty(endPoint, kMIDIPropertyName, &endPointName);
        err =  MIDIObjectGetStringProperty(endPoint, kMIDIPropertyName, &deviceName);
        checkError(MIDIPortConnectSource(inputPort, endPoint, NULL), "MIDI not connected");
    }

    return noErr;
}
/*------------------------------------*/
/*------------------------------------*/
void midiInputCallback(const MIDIPacketList *list, void *procRef, void *srcRef) {
    MIDIController *midiController = (__bridge MIDIController*)procRef;

    UInt16 nBytes;
    const MIDIPacket *packet = &list->packet[0]; //gets first packet in list

    for(unsigned int i = 0; i < list->numPackets; i++) {
        nBytes = packet->length; //number of bytes in a packet

        handleMIDIStatus(packet, midiController);

        packet = MIDIPacketNext(packet);
    }
}
/*------------------------------------*/
/*------------------------------------*/
void handleMIDIStatus(const MIDIPacket *packet, MIDIController *midiController)
{
    int packetCounter = 0;
    int nBytes = packet->length;
    while (packetCounter < nBytes) {
        int status = packet->data[packetCounter];
        switch (status & 0xF0) {
            case MIDI_NOTEOFF:
                keyboardEvent(midiController, MIDI_NOTEOFF, packet->data[packetCounter + 1], 0);
                packetCounter += 3;
                break;
            case MIDI_NOTEON:
                 if (packet->data[packetCounter + 2] != 0) {
                     keyboardEvent(midiController, MIDI_NOTEON, packet->data[packetCounter + 1], packet->data[packetCounter + 2]);
                    packetCounter += 3;
                }
                else {
                    keyboardEvent(midiController, MIDI_NOTEOFF, packet->data[packetCounter + 1], 0);
                    packetCounter += 3;
                }
                break;
            case MIDI_PROGRAM:
            case MIDI_CHANPRES:
                packetCounter += 2; break;
            case MIDI_POLYPRES:
            case MIDI_CONTROL:
            case MIDI_PITCH:
                packetCounter +=3; break;
            case MIDI_SYSTEM:
                packetCounter += nBytes;break;
            default:
                packetCounter += nBytes; break;
        }
    }
}
/*------------------------------------*/
void keyboardEvent(MIDIController *midiController, int status, int pitch, int vel)
{
    NSMutableArray *notes = [midiController notes];
    if (status == MIDI_NOTEON ) {
        [notes addObject:[NSNumber numberWithInt:pitch]];
        [midiController.player performSelectorOnMainThread:@selector(newPlayNoteOn:) withObject:@[[NSNumber numberWithInt:pitch], [NSNumber numberWithInt:vel]] waitUntilDone:NO];
    }
    else if (status == MIDI_NOTEOFF) {
        [midiController.player performSelectorOnMainThread:@selector(playNoteOff:) withObject:[NSNumber numberWithInt:pitch] waitUntilDone:NO];
        if ([notes count] > 0) {
            if (midiController.player) {
                [midiController.player performSelectorOnMainThread:@selector(passNotes:) withObject:notes waitUntilDone:YES];
                [notes removeAllObjects];
            }
        }
    }
}
/*------------------------------------*/
/*------------------------------------*/
void checkError(OSStatus error, const char* task) {
    if(error == noErr) return;

    char errorString[20];
    *(UInt32 *)(errorString + 1) = CFSwapInt32BigToHost(error);
    if(isprint(errorString[1]) && isprint(errorString[2]) && isprint(errorString[3]) && isprint(errorString[4])) {
        errorString[0] = errorString[5] = '\'';
        errorString[6] = '\0';
    }
    else
        sprintf(errorString, "%d", (int)error);

    fprintf(stderr, "Error: %s (%s)\n", task, errorString);
    exit(1);
}
/*------------------------------------*/
/*------------------------------------*/
- (void)midiNoteOnTestOnBank:(NSInteger)bank
{
    outputEndPoint = endPointArray[bank];
    if (outputEndPoint != NO_ENDPOINT) {
        MIDITimeStamp timestamp = 0;
        Byte buffer[32];
        MIDIPacketList *packetList = (MIDIPacketList*)buffer;
        MIDIPacket *currentPacket = MIDIPacketListInit(packetList);
        Byte noteon[3] = {0x90, 60, 90};
        currentPacket = MIDIPacketListAdd(packetList, sizeof(buffer),
              currentPacket, timestamp, 3, noteon);
        
        MIDISend(outPort, outputEndPoint, packetList);
    }
}
/*------------------------------------*/
/*------------------------------------*/
- (void)playMidiOnDevice:(Byte)status :(Byte)data1 :(Byte)data2 :(Byte)channel :(int)device
{
    if (channel > 16) channel = channel % 16;
    if (channel < 1) channel = 1;
    status = status | channel - 1;
    outputEndPoint = endPointArray[device];
    if (outPort && outputEndPoint != -1) {
        MIDITimeStamp timestamp = 0;
        Byte buffer[32];
        MIDIPacketList *packetList = (MIDIPacketList*)buffer;
        MIDIPacket *currentPacket = MIDIPacketListInit(packetList);
        Byte message[3] = {status, data1, data2};
        currentPacket = MIDIPacketListAdd(packetList, sizeof(buffer),
              currentPacket, timestamp, 3, message);
        MIDISend(outPort, outputEndPoint, packetList);
    }
}
/*------------------------------------*/
/*------------------------------------*/
- (void)playMidiProgramOnDevice:(Byte)status :(Byte)data1 :(Byte)channel :(int)device
{
    if (channel > 16) channel = channel % 16;
    if (channel < 1) channel = 1;
    status = status | channel - 1;
    outputEndPoint = endPointArray[device];
    if (outPort && outputEndPoint != -1) {
        MIDITimeStamp timestamp = 0;
        Byte buffer[32];
        MIDIPacketList *packetList = (MIDIPacketList*)buffer;
        MIDIPacket *currentPacket = MIDIPacketListInit(packetList);
        Byte message[3] = {status, data1};
        currentPacket = MIDIPacketListAdd(packetList, sizeof(buffer),
              currentPacket, timestamp, 2, message);
        MIDISend(outPort, outputEndPoint, packetList);
    }
}

/*------------------------------------*/
/*------------------------------------*/
- (void)midiNoteOffTestOnBank:(NSInteger)bank
{
    outputEndPoint = endPointArray[bank];
    if (outPort && outputEndPoint != -1) {
        MIDITimeStamp timestamp = 0;
        Byte buffer[32];
        MIDIPacketList *packetList = (MIDIPacketList*)buffer;
        MIDIPacket *currentPacket = MIDIPacketListInit(packetList);
        Byte noteon[3] = {0x80, 60, 0};
        currentPacket = MIDIPacketListAdd(packetList, sizeof(buffer),
              currentPacket, timestamp, 3, noteon);
        MIDISend(outPort, outputEndPoint, packetList);
    }
}
/*------------------------------------*/
/*------------------------------------*/
- (void)shutDownMidi
{
    OSStatus err;
    if (previousInputEndPoint != -1) {
        err = MIDIPortDisconnectSource(inPort, previousInputEndPoint);
        previousInputEndPoint = -1;
    }
    if (inPort) MIDIPortDispose(inPort);
    if (outPort) MIDIPortDispose(outPort);
    if (midiClient) MIDIClientDispose(midiClient);
}
/*------------------------------------*/
/*------------------------------------*/
- (void) dealloc
{
    [self shutDownMidi];
}
@end
