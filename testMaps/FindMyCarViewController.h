//
//  FindMyCarViewController.h
//  CarOBDController
//
//  Created by Alexandru Clapa on 11.07.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <MapKit/MapKit.h>
#import <CoreLocation/CoreLocation.h>

@class FindMyCarViewController;

@interface FindMyCarViewController : UIViewController

@property (strong, nonatomic) NSDictionary *coordinates;
@property (strong, nonatomic) CLLocationManager *locationManager;

@property (strong, nonatomic) IBOutlet MKMapView *mapView;

- (IBAction)getDirections:(UIButton *)button;
- (IBAction)parkCar:(UIButton *)button;

@end
