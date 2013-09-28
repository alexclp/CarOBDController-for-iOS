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

@protocol CarParkedResponse <NSObject>

- (void)carWasParked;

@end

@interface FindMyCarViewController : UIViewController <MKMapViewDelegate>

@property (retain, nonatomic) NSDictionary *coordinates;
@property (retain, nonatomic) CLLocationManager *locationManager;

@property (retain, nonatomic) IBOutlet MKMapView *mapView;

@property (retain, nonatomic) id <CarParkedResponse> delegate;

- (IBAction)getDirections:(UIButton *)button;
- (IBAction)parkCar:(UIButton *)button;
- (IBAction)popViewController:(UIButton *)button;

@end
