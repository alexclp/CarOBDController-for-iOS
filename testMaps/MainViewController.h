//
//  MainViewController.h
//  CarController
//
//  Created by Alexandru Clapa on 16.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "FLScanTool.h"
#import <CoreLocation/CoreLocation.h>

@class MeterView;
@class ModalViewController;

@interface MainViewController : UIViewController <FLScanToolDelegate, CLLocationManagerDelegate>

@property (strong, nonatomic) FLScanTool *scanTool;
@property (strong, nonatomic) NSArray *carInfo;

@property (strong, nonatomic) IBOutlet MeterView *speedometerView;
@property (strong, nonatomic) IBOutlet MeterView *rpmView;

@property (strong, nonatomic) NSMutableArray *carData;
@property (strong, nonatomic) CLLocationManager *locationManager;
@property (strong, nonatomic) CLLocation *lastLocation;
@property (strong, nonatomic) ModalViewController *modalVC;
@property (strong, nonatomic) NSString *sessionID;

@property (assign, nonatomic) BOOL connected;

- (void)startScan;
- (void)stopScan;

@end
