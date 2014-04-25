//
//  MotionManager.m
//  RAX
//
//  Created by Alexandru Clapa on 25.04.2014.
//  Copyright (c) 2014 Alexandru Clapa. All rights reserved.
//

#import "MotionManager.h"

@implementation MotionManager

- (CMMotionManager *)motionManager
{
	if (!motionManager) {
		motionManager = [[CMMotionManager alloc] init];
	}
	return motionManager;
}

@end
