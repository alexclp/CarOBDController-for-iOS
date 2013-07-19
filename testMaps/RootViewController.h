//
//  RootViewController.h
//  testMaps
//
//  Created by Alexandru Clapa on 25.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <CoreLocation/CoreLocation.h>

@class STKSpinnerView;

@interface RootViewController : UIViewController

// UIView stuff

@property (strong, nonatomic) IBOutlet UILabel *carName;
@property (strong, nonatomic) IBOutlet UILabel *carVin;
@property (strong, nonatomic) IBOutlet UILabel *ownerName;

@property (strong, nonatomic) IBOutlet UILabel *firstSessionAddress;
@property (strong, nonatomic) IBOutlet UILabel *firstSessionLength;
@property (strong, nonatomic) IBOutlet UILabel *firstSessionSpeed;
@property (strong, nonatomic) IBOutlet UILabel *firstSessionConsumption;

@property (strong, nonatomic) IBOutlet UILabel *secondSessionAddress;
@property (strong, nonatomic) IBOutlet UILabel *secondSessionLength;
@property (strong, nonatomic) IBOutlet UILabel *secondSessionSpeed;
@property (strong, nonatomic) IBOutlet UILabel *secondSessionConsumption;

@property (strong, nonatomic) IBOutlet STKSpinnerView *skillLevel;


- (IBAction)pushMapsViewController:(UIButton *)button;
- (IBAction)pushGaugesViewController:(UIButton *)button;
- (IBAction)pushCarDocsViewController:(UIButton *)button;
- (IBAction)pushErrorViewController:(UIButton *)sender;
- (IBAction)pushSettingsViewController:(UIButton *)button;
- (IBAction)pushFindMyCarViewController:(UIButton *)button;

@end
