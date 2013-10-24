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

#define IS_IPHONE_5 ( fabs( ( double )[ [ UIScreen mainScreen ] bounds ].size.height - ( double )568 ) < DBL_EPSILON )
#define NSLog(__FORMAT__, ...) TFLog((@"%s [Line %d] " __FORMAT__), __PRETTY_FUNCTION__, __LINE__, ##__VA_ARGS__)

@interface FindMyCarViewController ()

@property (retain, nonatomic) CLPlacemark *parkingPlacemark;

@end

@implementation FindMyCarViewController

@synthesize mapView;
@synthesize coordinates;
@synthesize locationManager;
@synthesize delegate;
@synthesize parkingPlacemark;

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
	[formatter release];
	
	return stringFromDate;
}

- (IBAction)popViewController:(UIButton *)button
{
	[self.navigationController popViewControllerAnimated:YES];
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
		
		[placemark release];
		
		// Set the directions mode to "Walking"
		// Can use MKLaunchOptionsDirectionsModeDriving instead
		NSDictionary *launchOptions = @{MKLaunchOptionsDirectionsModeKey : MKLaunchOptionsDirectionsModeDriving};
		// Get the "Current User Location" MKMapItem
		MKMapItem *currentLocationMapItem = [MKMapItem mapItemForCurrentLocation];
		// Pass the current location and destination map items to the Maps app
		// Set the direction mode in the launchOptions dictionary
		[MKMapItem openMapsWithItems:@[currentLocationMapItem, mapItem]
					   launchOptions:launchOptions];
		[mapItem release];
	}
}

- (IBAction)parkCar:(UIButton *)button
{
	NSDictionary *currentLocation = [self deviceLocation];
	NSString *date = [self currentDate];
	NSMutableDictionary *dictionary = [[NSMutableDictionary alloc] init];
	[dictionary setObject:[currentLocation objectForKey:@"latitude"] forKey:@"latitude"];
	[dictionary setObject:[currentLocation objectForKey:@"longitude"] forKey:@"longitude"];
	[dictionary setObject:date forKey:@"date"];
	[dictionary setObject:@"01" forKey:@"carID"];
	
	self.parkingPlacemark = [[CLPlacemark alloc] init];
	CLGeocoder *geocoder = [[CLGeocoder alloc] init];
	
	CLLocation *location = [[CLLocation alloc] initWithLatitude:[[dictionary objectForKey:@"latitude"] doubleValue] longitude:[[dictionary objectForKey:@"longitude"] doubleValue]];
	
	[geocoder reverseGeocodeLocation:location completionHandler:^(NSArray *placemarks, NSError *error) {
		if (error == nil && [placemarks count] > 0) {
			self.parkingPlacemark = [placemarks lastObject];
			[dictionary setObject:[NSString stringWithFormat:@"%@ %@", self.parkingPlacemark.subThoroughfare, self.parkingPlacemark.thoroughfare] forKey:@"address"];
			
			NSLog(@"address = %@", [dictionary objectForKey:@"address"]);
			
			//	Writing to database next
			[[CarInfoDatabase database] insertParkingSpotWithData:dictionary];
			[dictionary release];

		} else {
			NSLog(@"%@", error.debugDescription);
		}
	}];

		
	UIAlertView *success = [[UIAlertView alloc] initWithTitle:@"Success!" message:@"Parcare realizata cu success" delegate:nil cancelButtonTitle:@"OK" otherButtonTitles:nil];
	[success show];
	[success release];
	
	[self showAnnotationOnScreen];
//	[self.delegate carWasParked];
}

- (void)showAnnotationOnScreen
{
	self.coordinates = [[NSDictionary alloc] initWithDictionary:[[CarInfoDatabase database] getParkingSpot]];
	
	NSLog(@"coord = %@", self.coordinates);
	
	if (self.coordinates.count == 0) {
		self.mapView.showsUserLocation = YES;
		return;
	}
	
	CLLocationCoordinate2D zoomLocation;
	zoomLocation.latitude = [[self.coordinates objectForKey:@"latitude"] doubleValue];
	zoomLocation.longitude = [[self.coordinates objectForKey:@"longitude"] doubleValue];
	
	// 2
    MKCoordinateRegion viewRegion = MKCoordinateRegionMakeWithDistance(zoomLocation, 0.5*METERS_PER_MILE, 0.5*METERS_PER_MILE);
	
    // 3
    [self.mapView setRegion:viewRegion animated:YES];
	
	CLLocationCoordinate2D annotationCoord;

	annotationCoord.latitude = [[self.coordinates objectForKey:@"latitude"] doubleValue];
	annotationCoord.longitude = [[self.coordinates objectForKey:@"longitude"] doubleValue];
	
	MKPointAnnotation *annotationPoint = [[MKPointAnnotation alloc] init];
	annotationPoint.coordinate = annotationCoord;
	annotationPoint.title = @"Your car";
	[self.mapView addAnnotation:annotationPoint];

	[self.view setNeedsDisplay];
}

- (void)mapView:(MKMapView *)mapView didUpdateUserLocation:(MKUserLocation *)userLocation
{
    MKCoordinateRegion mapRegion;
    mapRegion.center = self.mapView.userLocation.coordinate;
    mapRegion.span.latitudeDelta = 0.001;
    mapRegion.span.longitudeDelta = 0.001;
	
    [self.mapView setRegion:mapRegion animated: YES];
}

#pragma mark View Lifecycle

- (UIStatusBarStyle)preferredStatusBarStyle
{
	return UIStatusBarStyleLightContent;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	
//	self.mapView = [[MKMapView alloc] init];
	self.mapView.delegate = self;
	
	[self.mapView setCenterCoordinate:self.mapView.userLocation.location.coordinate animated:YES];
	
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
	
	[self.navigationController setNavigationBarHidden:YES];
	
	[super viewWillAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated
{	
	[super viewWillDisappear:animated];
}

- (void)viewDidUnload
{
	[self.coordinates release], self.coordinates = nil;
//	[self.locationManager release], self.locationManager = nil;
//	[self.mapView release], self.mapView = nil;
	
	[super viewDidUnload];
}

- (void)dealloc
{
	[self.coordinates release], self.coordinates = nil;
//	[self.locationManager release], self.locationManager = nil;
//	[self.mapView release], self.mapView = nil;
	
	[super dealloc];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
