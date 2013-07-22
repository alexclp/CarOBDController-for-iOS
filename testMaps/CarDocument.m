//
//  CarDocument.m
//  CarOBDController
//
//  Created by Alexandru Clapa on 22.07.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "CarDocument.h"

@implementation CarDocument

@synthesize name;
@synthesize duration;
@synthesize initialDate;
@synthesize expirationDate;

+ (CarDocument *)carDocumentNamed:(NSString *)name withInitialDate:(NSString *)initial andDuration:(NSString *)duration
{
	CarDocument *doc = [[CarDocument alloc] init];
	
	doc.name = name;
	doc.initialDate = initial;
	doc.duration = duration;
	
	return doc;
}

@end
