//
//  MainViewController.h
//  testMaps
//
//  Created by Alexandru Clapa on 22.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <CoreLocation/CoreLocation.h>
#import <MapKit/MapKit.h>

@class CSMapRouteLayerView;

@interface MapViewController : UIViewController <MKMapViewDelegate>

@property (retain, nonatomic) MKMapView *mapView;
@property (retain, nonatomic) CSMapRouteLayerView *routeView;
@property (retain, nonatomic) NSArray *carDataArray;
@property (retain, nonatomic) NSString *session;
@property (retain, nonatomic) CLGeocoder *geoCoder;
@property (retain, nonatomic) CLPlacemark *placeMark;

@property (retain, nonatomic) UIButton *backButton;
@property (retain, nonatomic) UIImageView *backButtonImage;

- (IBAction)backButtonPressed:(UIButton *)button;

@end
