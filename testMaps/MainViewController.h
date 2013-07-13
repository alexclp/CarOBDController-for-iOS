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

@class ModalViewController;
@class F3BarGauge;

@interface MainViewController : UIViewController <FLScanToolDelegate, CLLocationManagerDelegate>

@property (strong, nonatomic) FLScanTool *scanTool;
@property (strong, nonatomic) NSArray *carInfo;

@property (strong, nonatomic) IBOutlet F3BarGauge *rpmBar;
@property (strong, nonatomic) IBOutlet F3BarGauge *fuelBar;
@property (strong, nonatomic) IBOutlet UILabel *speedLabel;
@property (strong, nonatomic) IBOutlet UILabel *rpmLabel;
@property (strong, nonatomic) IBOutlet UILabel *coolantTemp;
@property (strong, nonatomic) IBOutlet UILabel *oilTemp;
@property (strong, nonatomic) IBOutlet UILabel *batteryVoltage;
@property (strong, nonatomic) IBOutlet UILabel *fuelPercentage;

@property (strong, nonatomic) NSMutableArray *carData;
@property (strong, nonatomic) CLLocationManager *locationManager;
@property (strong, nonatomic) CLLocation *lastLocation;
@property (strong, nonatomic) ModalViewController *modalVC;
@property (strong, nonatomic) NSString *sessionID;

@property (assign, nonatomic) BOOL connected;
@property (strong, nonatomic) NSTimer *timer;

- (void)startScan;
- (void)stopScan;

@end
