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

/*
 PSYDataScanner.m
 Created by Remy Demarest on 20/07/2010.
 
 Copyright (c) 2010 Remy Demarest
 
 Permission is hereby granted, free of charge, to any person obtaining a copy
 of this software and associated documentation files (the "Software"), to deal
 in the Software without restriction, including without limitation the rights
 to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 copies of the Software, and to permit persons to whom the Software is
 furnished to do so, subject to the following conditions:
 
 The above copyright notice and this permission notice shall be included in
 all copies or substantial portions of the Software.
 
 THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
 THE SOFTWARE.
 */

#import "PSYDataScanner.h"


@implementation PSYDataScanner

+ (id)scannerWithData:(NSData *)dataToScan
{
    return [[self alloc] initWithData:dataToScan];
}

- (id)init
{
    return nil;
}

- (id)initWithData:(NSData *)dataToScan
{
    if((self = [super init]))
    {
        _scannedData = [dataToScan copy];
        _dataLength  = (int)[_scannedData length];
    }
    return self;
}

- (void)dealloc
{
}

- (BOOL)scanInt8:(uint8_t *)value
{
    int length = sizeof(*value);
    if(_scanLocation + length > _dataLength) return NO;
    
    if(value != NULL) [_scannedData getBytes:value range:NSMakeRange(_scanLocation, length)];
    
    _scanLocation += length;
    return YES;
}

- (BOOL)scanLittleEndianInt16:(uint16_t *)value
{
    int length = sizeof(*value);
    if(_scanLocation + length > _dataLength) return NO;
    
    if(value != NULL)
    {
        [_scannedData getBytes:value range:NSMakeRange(_scanLocation, length)];
        *value = CFSwapInt16LittleToHost(*value);
    }
    
    _scanLocation += length;
    return YES;
}

- (BOOL)scanLittleEndianInt32:(uint32_t *)value
{
    int length = sizeof(*value);
    if(_scanLocation + length > _dataLength) return NO;
    
    if(value != NULL)
    {
        [_scannedData getBytes:value range:NSMakeRange(_scanLocation, length)];
        *value = CFSwapInt32LittleToHost(*value);
    }
    
    _scanLocation += length;
    return YES;
}

- (BOOL)scanLittleEndianInt64:(uint64_t *)value
{
    int length = sizeof(*value);
    if(_scanLocation + length > _dataLength) return NO;
    
    if(value != NULL)
    {
        [_scannedData getBytes:value range:NSMakeRange(_scanLocation, length)];
        *value = CFSwapInt64LittleToHost(*value);
    }
    
    _scanLocation += length;
    return YES;
}

- (BOOL)scanBigEndianInt16:(uint16_t *)value
{
    int length = sizeof(*value);
    if(_scanLocation + length > _dataLength) return NO;
    
    if(value != NULL)
    {
        [_scannedData getBytes:value range:NSMakeRange(_scanLocation, length)];
        *value = CFSwapInt16BigToHost(*value);
    }
    
    _scanLocation += length;
    return YES;
}

- (BOOL)scanBigEndianInt32:(uint32_t *)value
{
    int length = sizeof(*value);
    if(_scanLocation + length > _dataLength) return NO;
    
    if(value != NULL)
    {
        [_scannedData getBytes:value range:NSMakeRange(_scanLocation, length)];
        *value = CFSwapInt32BigToHost(*value);
    }
    
    _scanLocation += length;
    return YES;
}

- (BOOL)scanBigEndianInt64:(uint64_t *)value
{
    int length = sizeof(*value);
    if(_scanLocation + length > _dataLength) return NO;
    
    if(value != NULL)
    {
        [_scannedData getBytes:value range:NSMakeRange(_scanLocation, length)];
        *value = CFSwapInt64BigToHost(*value);
    }
    
    _scanLocation += length;
    return YES;
}

- (BOOL)scanFloat:(float *)value
{
    int length = sizeof(*value);
    if(_scanLocation + length > _dataLength) return NO;
    
    if(value != NULL) [_scannedData getBytes:value range:NSMakeRange(_scanLocation, length)];
    
    _scanLocation += length;
    return YES;
}

- (BOOL)scanDouble:(double *)value
{
    int length = sizeof(*value);
    if(_scanLocation + length > _dataLength) return NO;
    
    if(value != NULL) [_scannedData getBytes:value range:NSMakeRange(_scanLocation, length)];
    
    _scanLocation += length;
    return YES;
}

- (BOOL)scanSwappedFloat:(float *)value
{
    int length = sizeof(*value);
    if(_scanLocation + length > _dataLength) return NO;
    
    if(value != NULL)
    {
        CFSwappedFloat32 scan;
        [_scannedData getBytes:&scan range:NSMakeRange(_scanLocation, length)];
        *value = CFConvertFloatSwappedToHost(scan);
    }
    
    _scanLocation += length;
    return YES;
}

- (BOOL)scanSwappedDouble:(double *)value
{
    int length = sizeof(*value);
    if(_scanLocation + length > _dataLength) return NO;
    
    if(value != NULL)
    {
        CFSwappedFloat64 scan;
        [_scannedData getBytes:&scan range:NSMakeRange(_scanLocation, length)];
        *value = CFConvertDoubleSwappedToHost(scan);
    }
    
    _scanLocation += length;
    return YES;
}

- (BOOL)scanData:(NSData *__autoreleasing *)data ofLength:(int)length
{
    if(_scanLocation + length > _dataLength) return NO;
    
    if(data != NULL) *data = [_scannedData subdataWithRange:NSMakeRange(_scanLocation, length)];
    
    _scanLocation += length;
    
    return YES;
}

- (BOOL)scanData:(NSData *)data intoData:(NSData * __autoreleasing *)dataValue
{
    NSInteger length = [data length];
    if(_scanLocation + length > _dataLength) return NO;
    
    if(length > 0)
    {
        NSData *subdata = [_scannedData subdataWithRange:NSMakeRange(_scanLocation, length)];
        
        if([subdata isEqualToData:data])
        {
            if(dataValue != NULL) *dataValue = subdata;
            
            _scanLocation += length;
            return YES;
        }
    }
    
    return NO;
}

- (BOOL)scanUpToData:(NSData *)stopData intoData:(NSData * __autoreleasing *)dataValue
{
    NSInteger length = [stopData length];
	NSInteger scannedLoc;
    NSRange scannedRange = NSMakeRange(_scanLocation, 0);
 	NSInteger stopLoc;
    if(length == 0 || _scanLocation + length > _dataLength)
        scannedRange.length = _dataLength - _scanLocation;
    else
    {
        const unsigned char *scannedBuffer = [_scannedData bytes];
        const unsigned char *stopBuffer    = [stopData bytes];
        
        BOOL hasFoundData = NO;
        
        for( scannedLoc = _scanLocation; scannedLoc + length <= _dataLength; scannedLoc++)
        {
            hasFoundData = YES;
            for( stopLoc = 0; stopLoc < length; stopLoc++)
                if(scannedBuffer[scannedLoc + stopLoc] != stopBuffer[stopLoc])
                {
                    hasFoundData = NO;
                    break;
                }
            
            if(hasFoundData)
            {
                scannedRange.length = scannedLoc - _scanLocation;
                break;
            }
        }
        
        if(!hasFoundData) scannedRange.length = _dataLength - _scanLocation;
    }
    
    if(scannedRange.length == 0) return NO;
    
    if(dataValue != NULL) *dataValue = [_scannedData subdataWithRange:scannedRange];
    
    _scanLocation = (int)NSMaxRange(scannedRange);
    
    return YES;
}
// KAH added this -- must have a null termination at the end of the string..
- (BOOL)scanString:(NSString * __autoreleasing *)value usingEncoding:(NSStringEncoding)encoding
{
	int counter = 0;
	int length = 0;
	char c = 0;
    if(_scanLocation + length > _dataLength) return NO;
    
    if(value != NULL) {
	 	counter = _scanLocation;
		[_scannedData getBytes:&c range:NSMakeRange(counter, 1)];
		while ( c ) {
			counter++;
			[_scannedData getBytes:&c range:NSMakeRange(counter, 1)];
		}
		length = (counter - _scanLocation);
        NSData *subdata = [_scannedData subdataWithRange:NSMakeRange(_scanLocation, length)];
        *value = [[NSString alloc] initWithData:subdata encoding:encoding];
    }
    _scanLocation += length;
    return YES;
}

- (BOOL)scanString:(NSString * __autoreleasing *)value ofLength:(int)length usingEncoding:(NSStringEncoding)encoding
{
    if(_scanLocation + length > _dataLength) return NO;
    
    if(length > 0 && value != NULL)
    {
        NSData *subdata = [_scannedData subdataWithRange:NSMakeRange(_scanLocation, length)];
        *value = [[NSString alloc] initWithData:subdata encoding:encoding] ;
    }
    
    _scanLocation += length;
    return YES;
}
- (int)scanLocation { return _scanLocation; }
- (void)setScanLocation:(int)loc { _scanLocation = loc; }

@end
