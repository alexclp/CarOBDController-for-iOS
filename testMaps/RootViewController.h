//
//  RootViewController.h
//  testMaps
//
//  Created by Alexandru Clapa on 25.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <CoreLocation/CoreLocation.h>

@interface RootViewController : UIViewController

@property (strong, nonatomic) CLLocationManager *locationManager;

// UIView stuff

@property (strong, nonatomic) IBOutlet UILabel *carName;
@property (strong, nonatomic) IBOutlet UILabel *carVin;
@property (strong, nonatomic) IBOutlet UILabel *ownerName;

- (IBAction)pushMapsViewController:(UIButton *)button;
- (IBAction)pushGaugesViewController:(UIButton *)button;
- (IBAction)pushCarDocsViewController:(UIButton *)button;
- (IBAction)pushErrorViewController:(UIButton *)sender;
- (IBAction)pushSettingsViewController:(UIButton *)button;
- (IBAction)pushFindMyCarViewController:(UIButton *)button;

- (IBAction)parkMycar:(UIButton *)button;

@end
