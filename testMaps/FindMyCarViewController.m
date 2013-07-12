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
@synthesize locationManager;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (NSDictionary *)deviceLocation
{
	//	CLLocation *theLocation = [[CLLocation alloc]  initWithLatitude:self.locationManager.location.coordinate.latitude longitude:self.locationManager.location.coordinate.longitude];
	NSMutableDictionary *theLocation = [[[NSMutableDictionary alloc] init] autorelease];
	[theLocation setObject:[NSString stringWithFormat:@"%f", self.locationManager.location.coordinate.latitude] forKey:@"latitude"];
	[theLocation setObject:[NSString stringWithFormat:@"%f" ,self.locationManager.location.coordinate.longitude] forKey:@"longitude"];
    return theLocation.copy;
}

- (NSString *)currentDate
{
	NSDate *date = [NSDate date];
	NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
	[formatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
	
	NSString *stringFromDate = [formatter stringFromDate:date];
	return stringFromDate;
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

- (IBAction)parkCar:(UIButton *)button
{
	NSDictionary *currentLocation = [self deviceLocation];
	NSLog(@"current = %@", currentLocation);
	NSString *date = [self currentDate];
	NSMutableDictionary *dictionary = [[NSMutableDictionary alloc] init];
	[dictionary setObject:[currentLocation objectForKey:@"latitude"] forKey:@"latitude"];
	[dictionary setObject:[currentLocation objectForKey:@"longitude"] forKey:@"longitude"];
	[dictionary setObject:date forKey:@"date"];
	[dictionary setObject:@"01" forKey:@"carID"];
	NSLog(@"dictionary = %@", dictionary);
	//	Writting to database next
	[[CarInfoDatabase database] insertParkingSpotWithData:dictionary];
	UIAlertView *success = [[UIAlertView alloc] initWithTitle:@"Success!" message:@"Parcare realizata cu success" delegate:nil cancelButtonTitle:@"OK" otherButtonTitles:nil];
	[success show];
	[success release];
	
	[self showAnnotationOnScreen];
}

- (void)showAnnotationOnScreen
{
	self.coordinates = [[NSDictionary alloc] initWithDictionary:[[CarInfoDatabase database] getParkingSpot]];
	NSLog(@"get coord = %@", self.coordinates);
	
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

	[self.view setNeedsDisplay];
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	
	self.locationManager = [[CLLocationManager alloc] init];
	self.locationManager.distanceFilter = kCLDistanceFilterNone; // whenever we move
    self.locationManager.desiredAccuracy = kCLLocationAccuracyBest; // 100 m
    [self.locationManager startUpdatingLocation];

	
	[self showAnnotationOnScreen];

}

- (void)viewWillAppear:(BOOL)animated
{
	self.locationManager = [[CLLocationManager alloc] init];
	self.locationManager.distanceFilter = kCLDistanceFilterNone; // whenever we move
    self.locationManager.desiredAccuracy = kCLLocationAccuracyBest; // 100 m
    [self.locationManager startUpdatingLocation];
	[self showAnnotationOnScreen];
	[super viewWillAppear:animated];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
