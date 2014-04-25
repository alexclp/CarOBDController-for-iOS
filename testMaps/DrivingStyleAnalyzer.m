//
//  DrivingStyleAnalyzer.m
//  RAX
//
//  Created by Alexandru Clapa on 25.04.2014.
//  Copyright (c) 2014 Alexandru Clapa. All rights reserved.
//

#import "DrivingStyleAnalyzer.h"
#import "MotionManager.h"

#define kUpdateFrequency 100.0
#define kFilteringFactor 0.1
float accelZ;
int spikeZCount = 0;

@implementation DrivingStyleAnalyzer

- (CMMotionManager *)motionManager
{
	CMMotionManager *motionManager = nil;
	
	MotionManager *instance = [[MotionManager alloc] init];
	
	if ([instance respondsToSelector:@selector(motionManager)]) {
		motionManager = [instance motionManager];
	}
	
	return motionManager;
}

- (void)checkStyle
{
	
}

- (BOOL)aggressiveAcceleration
{
	BOOL toReturn = NO;
	
	
	
	return toReturn;
}

@end
