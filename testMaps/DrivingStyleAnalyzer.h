//
//  DrivingStyleAnalyzer.h
//  RAX
//
//  Created by Alexandru Clapa on 25.04.2014.
//  Copyright (c) 2014 Alexandru Clapa. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreMotion/CoreMotion.h>

@interface DrivingStyleAnalyzer : NSObject
{
	CMMotionManager *motionManager;
}

@property (readonly, nonatomic) CMMotionManager *motionManager;

@end
