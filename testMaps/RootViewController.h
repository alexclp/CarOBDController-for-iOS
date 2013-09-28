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

@interface RootViewController : UIViewController <CarParkedResponse, UIAlertViewDelegate>

@property (retain, nonatomic) IBOutlet UILabel *ownerName;

@property (retain, nonatomic) IBOutlet UIImageView *connectionStatusImage;

@property (retain, nonatomic) IBOutlet UILabel *kmMonitoredLabel;
@property (retain, nonatomic) IBOutlet UILabel *kmMonitoredTitleLabel;
@property (retain, nonatomic) IBOutlet UILabel *speedTitleLabel;
@property (retain, nonatomic) IBOutlet UILabel *speedLabel;

@property (strong, nonatomic) IBOutlet UILabel *fFirstAddressLabel;
@property (retain, nonatomic) IBOutlet UILabel *fSecondAddressLabel;
@property (retain, nonatomic) IBOutlet UILabel *fLength;
@property (retain, nonatomic) IBOutlet UILabel *fSpeed;

@property (retain, nonatomic) IBOutlet UILabel *sFirstAddressLabel;
@property (retain, nonatomic) IBOutlet UILabel *sSecondAddressLabel;
@property (retain, nonatomic) IBOutlet UILabel *sLength;
@property (retain, nonatomic) IBOutlet UILabel *sSpeed;

@property (retain, nonatomic) IBOutlet UILabel *urgentToDo1;
@property (retain, nonatomic) IBOutlet UILabel *urgentToDo2;
@property (retain, nonatomic) IBOutlet UILabel *regularToDo1;
@property (retain, nonatomic) IBOutlet UILabel *regularToDo2;

@property (retain, nonatomic) IBOutlet UILabel *urgentDays1;
@property (retain, nonatomic) IBOutlet UILabel *urgentDays2;
@property (retain, nonatomic) IBOutlet UILabel *regularDays1;
@property (retain, nonatomic) IBOutlet UILabel *regularDays2;

@property (retain, nonatomic) IBOutlet UILabel *scoreLabel;
@property (retain, nonatomic) IBOutlet UILabel *skillLabel;
@property (retain, nonatomic) IBOutlet UILabel *skillTitleLabel;

@property (retain, nonatomic) IBOutlet UIImageView *dotRow1;
@property (retain, nonatomic) IBOutlet UIImageView *dotRow2;
@property (retain, nonatomic) IBOutlet UIImageView *dotRow3;
@property (retain, nonatomic) IBOutlet UIImageView *dotRow4;

@property (retain, nonatomic) IBOutlet UIView *userInfoView;

@property (retain, nonatomic) IBOutlet UIImageView *compassBackground;
@property (retain, nonatomic) IBOutlet UIImageView *carBackground;

@property (retain, nonatomic) IBOutlet UILabel *parkingLabel;

@property (retain, nonatomic) IBOutlet STKSpinnerView *skillLevel;

@property (retain, nonatomic) IBOutlet UIButton *connectionButton;

@property (retain, nonatomic) CLPlacemark *parkingPlacemark;

@property (assign, nonatomic) BOOL setupFirst;
@property (assign, nonatomic) BOOL setupSecond;

- (IBAction)pushFirstSessionMaps:(UIButton *)buttton;
- (IBAction)pushSecondSessionMaps:(UIButton *)button;
- (IBAction)pushSettingsViewController:(UIButton *)button;
- (IBAction)pushParkingViewController:(UIButton *)button;
- (IBAction)pushDocsViewController:(UIButton *)button;
- (IBAction)pushErrorViewController:(UIButton *)button;
- (IBAction)showTimeElapsedFromParking:(UIButton *)button;
- (IBAction)tryConnection:(UIButton *)button;
- (IBAction)flipUserInfoView:(UIButton *)button;
- (IBAction)flipDataHistory:(UIButton *)button;

@end
