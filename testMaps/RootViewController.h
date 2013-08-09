//
//  RootViewController.h
//  testMaps
//
//  Created by Alexandru Clapa on 25.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <CoreLocation/CoreLocation.h>
#import "FindMyCarViewController.h"

@class STKSpinnerView;

@interface RootViewController : UIViewController <CarParkedResponse>

@property (strong, nonatomic) IBOutlet UILabel *ownerName;

@property (strong, nonatomic) IBOutlet UIImageView *connectionStatusImage;

@property (strong, nonatomic) IBOutlet UILabel *fFirstAddressLabel;
@property (strong, nonatomic) IBOutlet UILabel *fSecondAddressLabel;
@property (strong, nonatomic) IBOutlet UILabel *fLength;
@property (strong, nonatomic) IBOutlet UILabel *fSpeed;
@property (strong, nonatomic) IBOutlet UILabel *fConsumption;

@property (strong, nonatomic) IBOutlet UILabel *sFirstAddressLabel;
@property (strong, nonatomic) IBOutlet UILabel *sSecondAddressLabel;
@property (strong, nonatomic) IBOutlet UILabel *sLength;
@property (strong, nonatomic) IBOutlet UILabel *sSpeed;
@property (strong, nonatomic) IBOutlet UILabel *sConsumption;

@property (strong, nonatomic) IBOutlet UILabel *urgentToDo1;
@property (strong, nonatomic) IBOutlet UILabel *urgentToDo2;
@property (strong, nonatomic) IBOutlet UILabel *regularToDo1;
@property (strong, nonatomic) IBOutlet UILabel *regularToDo2;

@property (strong, nonatomic) IBOutlet UILabel *urgentDays1;
@property (strong, nonatomic) IBOutlet UILabel *urgentDays2;
@property (strong, nonatomic) IBOutlet UILabel *regularDays1;
@property (strong, nonatomic) IBOutlet UILabel *regularDays2;

@property (strong, nonatomic) IBOutlet UILabel *scoreLabel;
@property (strong, nonatomic) IBOutlet UILabel *skillLabel;

@property (strong, nonatomic) IBOutlet UIImageView *dotRow1;
@property (strong, nonatomic) IBOutlet UIImageView *dotRow2;
@property (strong, nonatomic) IBOutlet UIImageView *dotRow3;
@property (strong, nonatomic) IBOutlet UIImageView *dotRow4;

@property (strong, nonatomic) IBOutlet UILabel *parkingLabel;

@property (strong, nonatomic) IBOutlet STKSpinnerView *skillLevel;

@property (strong, nonatomic) CLPlacemark *parkingPlacemark;

- (IBAction)pushFirstSessionMaps:(UIButton *)buttton;
- (IBAction)pushSecondSessionMaps:(UIButton *)button;
- (IBAction)pushSettingsViewController:(UIButton *)button;
- (IBAction)pushParkingViewController:(UIButton *)button;
- (IBAction)pushDocsViewController:(UIButton *)button;
- (IBAction)pushErrorViewController:(UIButton *)button;
- (IBAction)showTimeElapsedFromParking:(UIButton *)button;
- (IBAction)tryConnection:(UIButton *)button;

@end
