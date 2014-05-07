//
//  CustomNavController.h
//  CarOBDController
//
//  Created by Alexandru Clapa on 09.08.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "FLScanTool.h"
#import <CoreLocation/CoreLocation.h>
#import <CoreMotion/CoreMotion.h>
#import <AVFoundation/AVFoundation.h>

@interface CustomNavController : UINavigationController <FLScanToolDelegate, CLLocationManagerDelegate, UIAlertViewDelegate>

@property (strong, nonatomic) FLScanTool *scanTool;

@property (strong, nonatomic) NSArray *carInfo;

@property (strong, nonatomic) NSMutableArray *carData;
@property (strong, nonatomic) CLLocationManager *locationManager;
@property (strong, nonatomic) CLLocation *lastLocation;
@property (strong, nonatomic) NSString *sessionID;

@property (assign, nonatomic) BOOL connected;
@property (strong, nonatomic) NSTimer *timer;

@property (strong, nonatomic) AVAudioPlayer *audioPlayer;

@end
