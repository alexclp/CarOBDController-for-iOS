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

@interface StatsViewController : UIViewController <MKMapViewDelegate>

@property (strong, nonatomic) MKMapView *mapView;
@property (strong, nonatomic) CSMapRouteLayerView *routeView;
@property (strong, nonatomic) NSArray *carDataArray;

@end
