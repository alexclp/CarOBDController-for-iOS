//
//  RootViewController.h
//  testMaps
//
//  Created by Alexandru Clapa on 25.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <CoreLocation/CoreLocation.h>

@class RoundProgressBar;

@interface RootViewController : UIViewController

// UIView stuff

@property (strong, nonatomic) IBOutlet UILabel *carName;
@property (strong, nonatomic) IBOutlet UILabel *carVin;
@property (strong, nonatomic) IBOutlet UILabel *ownerName;

@property (strong, nonatomic) IBOutlet RoundProgressBar *skillProgress;

- (IBAction)pushMapsViewController:(UIButton *)button;
- (IBAction)pushGaugesViewController:(UIButton *)button;
- (IBAction)pushCarDocsViewController:(UIButton *)button;
- (IBAction)pushErrorViewController:(UIButton *)sender;
- (IBAction)pushSettingsViewController:(UIButton *)button;
- (IBAction)pushFindMyCarViewController:(UIButton *)button;

@end
