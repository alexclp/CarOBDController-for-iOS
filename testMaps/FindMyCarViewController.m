//
//  FindMyCarViewController.m
//  CarOBDController
//
//  Created by Alexandru Clapa on 11.07.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "FindMyCarViewController.h"
#import "CarInfoDatabase.h"

#define METERS_PER_MILE 1609.344

@interface FindMyCarViewController ()

@end

@implementation FindMyCarViewController

@synthesize mapView;
@synthesize coordinates;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (IBAction)getDirections:(UIButton *)button
{
	Class mapItemClass = [MKMapItem class];
	if (mapItemClass && [mapItemClass respondsToSelector:@selector(openMapsWithItems:launchOptions:)]) {
		NSString *latitute = [self.coordinates objectForKey:@"latitude"];
		NSString *longitude = [self.coordinates objectForKey:@"longitude"];
		CLLocationCoordinate2D coordinate = CLLocationCoordinate2DMake(latitute.doubleValue, longitude.doubleValue);
		MKPlacemark *placemark = [[MKPlacemark alloc] initWithCoordinate:coordinate
													   addressDictionary:nil];
		MKMapItem *mapItem = [[MKMapItem alloc] initWithPlacemark:placemark];
		[mapItem setName:@"My car"];
		
		// Set the directions mode to "Walking"
		// Can use MKLaunchOptionsDirectionsModeDriving instead
		NSDictionary *launchOptions = @{MKLaunchOptionsDirectionsModeKey : MKLaunchOptionsDirectionsModeDriving};
		// Get the "Current User Location" MKMapItem
		MKMapItem *currentLocationMapItem = [MKMapItem mapItemForCurrentLocation];
		// Pass the current location and destination map items to the Maps app
		// Set the direction mode in the launchOptions dictionary
		[MKMapItem openMapsWithItems:@[currentLocationMapItem, mapItem]
					   launchOptions:launchOptions];
	}
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	
	self.coordinates = [[NSDictionary alloc] initWithDictionary:[[CarInfoDatabase database] getParkingSpot]];
	
	CLLocationCoordinate2D zoomLocation;
	zoomLocation.latitude = [[self.coordinates objectForKey:@"latitude"] doubleValue];
	zoomLocation.longitude = [[self.coordinates objectForKey:@"longitude"] doubleValue];
	
	// 2
    MKCoordinateRegion viewRegion = MKCoordinateRegionMakeWithDistance(zoomLocation, 0.5*METERS_PER_MILE, 0.5*METERS_PER_MILE);
	
    // 3
    [self.mapView setRegion:viewRegion animated:YES];
	
	CLLocationCoordinate2D annotationCoord;
	
	//	annotationCoord.latitude = self.cinemaToShow.latitude.doubleValue;
	//	annotationCoord.longitude = self.cinemaToShow.longitude.doubleValue;
	
	annotationCoord.latitude = [[self.coordinates objectForKey:@"latitude"] doubleValue];
	annotationCoord.longitude = [[self.coordinates objectForKey:@"longitude"] doubleValue];
	
	MKPointAnnotation *annotationPoint = [[MKPointAnnotation alloc] init];
	annotationPoint.coordinate = annotationCoord;
	annotationPoint.title = @"Your car";
	[self.mapView addAnnotation:annotationPoint];
	

}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
