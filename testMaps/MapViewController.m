//
//  MainViewController.m
//  testMaps
//
//  Created by Alexandru Clapa on 22.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "MapViewController.h"
#import "CSMapRouteLayerView.h"
#import "CSMapAnnotation.h"
#import "CarInfoDatabase.h"
#import "TrafficData.h"

#define NSLog(__FORMAT__, ...) TFLog((@"%s [Line %d] " __FORMAT__), __PRETTY_FUNCTION__, __LINE__, ##__VA_ARGS__)

@interface MapViewController ()

@end

@implementation MapViewController

@synthesize mapView;
@synthesize routeView;
@synthesize carDataArray;
@synthesize session;
@synthesize geoCoder;
@synthesize placeMark;
@synthesize backButton;
@synthesize backButtonImage;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (NSMutableArray *)getArrayOfPoints
{
	NSMutableArray *arrayToAdd = [NSMutableArray array];
	for (TrafficData *tdata in self.carDataArray) {
		CLLocationDegrees latitude = tdata.latitude.doubleValue;
		CLLocationDegrees longitude = tdata.longitude.doubleValue;
		CLLocation *location = [[[CLLocation alloc] initWithLatitude:latitude longitude:longitude] autorelease];
		[arrayToAdd addObject:location];
	}
	return arrayToAdd;
}

#pragma mark delegate

- (void)mapView:(MKMapView *)mapView regionWillChangeAnimated:(BOOL)animated
{
	// turn off the view of the route as the map is chaning regions. This prevents
	// the line from being displayed at an incorrect positoin on the map during the
	// transition.
	self.routeView.hidden = YES;
}
- (void)mapView:(MKMapView *)mapView regionDidChangeAnimated:(BOOL)animated
{
	// re-enable and re-poosition the route display.
	self.routeView.hidden = NO;
	[self.routeView setNeedsDisplay];
}

- (MKAnnotationView *)mapView:(MKMapView *)mapView viewForAnnotation:(id <MKAnnotation>)annotation
{
	MKAnnotationView* annotationView = nil;
	
	// determine the type of annotation, and produce the correct type of annotation view for it.
	CSMapAnnotation* csAnnotation = (CSMapAnnotation*)annotation;
	if(csAnnotation.annotationType == CSMapAnnotationTypeStart ||
	   csAnnotation.annotationType == CSMapAnnotationTypeEnd)
	{
		NSString *identifier = @"Pin";
		MKPinAnnotationView* pin = (MKPinAnnotationView*)[self.mapView dequeueReusableAnnotationViewWithIdentifier:identifier];
		
		if(nil == pin)
		{
			pin = [[[MKPinAnnotationView alloc] initWithAnnotation:csAnnotation reuseIdentifier:identifier] autorelease];
		}
		
		[pin setPinColor:(csAnnotation.annotationType == CSMapAnnotationTypeEnd) ? MKPinAnnotationColorRed : MKPinAnnotationColorGreen];
		
		annotationView = pin;
	}
	
	[annotationView setEnabled:YES];
	[annotationView setCanShowCallout:YES];
	
	return annotationView;
	
}

#pragma mark User Interaction

- (IBAction)backButtonPressed:(UIButton *)button
{
	[self.navigationController popViewControllerAnimated:YES];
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
	
	self.mapView = [[MKMapView alloc] init];
	self.geoCoder = [[CLGeocoder alloc] init];
	self.placeMark = [[CLPlacemark alloc] init];
	
	self.carDataArray = [[NSArray alloc] initWithArray:[[CarInfoDatabase database] getDataBaseInfoWithSessionID:self.session]];
	
	NSMutableArray *points = [[NSMutableArray alloc] initWithArray:[self getArrayOfPoints]];
	
		if (points.count > 0) {
		//
		// Create our map view and add it as as subview.
		//
		self.mapView = [[MKMapView alloc] initWithFrame:CGRectMake(0, 0, self.view.frame.size.width, self.view.frame.size.height)];
		[self.view addSubview:self.mapView];
		[self.mapView setDelegate:self];
		
		
		// CREATE THE ANNOTATIONS AND ADD THEM TO THE MAP
		CSMapAnnotation *annotation = nil;
		
		// create the start annotation and add it to the array
		annotation = [[[CSMapAnnotation alloc] initWithCoordinate:[[points objectAtIndex:0] coordinate]
												   annotationType:CSMapAnnotationTypeStart
															title:@"Start Point"] autorelease];
		[self.mapView addAnnotation:annotation];
		
		
		// create the end annotation and add it to the array
		annotation = [[[CSMapAnnotation alloc] initWithCoordinate:[[points objectAtIndex:points.count - 1] coordinate]
												   annotationType:CSMapAnnotationTypeEnd
															title:@"End Point"] autorelease];
		[self.mapView addAnnotation:annotation];
		self.routeView = [[CSMapRouteLayerView alloc] initWithRoute:points mapView:self.mapView];
	}
	[points release];
	
	self.backButtonImage = [[UIImageView alloc] initWithFrame:CGRectMake(248.0, 9.0, 52.0, 49.0)];
	self.backButtonImage.image = [UIImage imageNamed:@"Back@2x.png"];
	self.backButtonImage.contentMode = UIViewContentModeCenter;
	[self.mapView addSubview:self.backButtonImage];
	
	self.backButton = [UIButton buttonWithType:UIButtonTypeCustom];
	[self.backButton addTarget:self action:@selector(backButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
	self.backButton.titleLabel.text = @"";
	self.backButton.frame = CGRectMake(248.0, 9.0, 52.0, 49.0);
	[self.mapView addSubview:self.backButton];
	
	NSLog(@"size = %d", self.view.frame.size.height);
	
	/*
	CGRect imageViewFrame = CGRectMake(5.0, self.view.frame.size.height - 55, 310.0, 36.0);
	CGRect kmTitleLabelFrame = CGRectMake(10.0, self.view.frame.size.height - 70, 42.0, 21.0);
	
	UIImageView *history = [[UIImageView alloc] initWithFrame:imageViewFrame];
	history.image = [UIImage imageNamed:@"Trip-History.png"];

	UILabel *kmTitleLabel = [[UILabel alloc] initWithFrame:kmTitleLabelFrame];
	kmTitleLabel.text = @"KM";
	kmTitleLabel.font = [UIFont fontWithName:@"HelveticaNeue-Medium" size:12.0];
	kmTitleLabel.textAlignment = NSTextAlignmentCenter;
	kmTitleLabel.textColor = [UIColor whiteColor];
	
	[history addSubview:kmTitleLabel];
	
	[self.mapView addSubview:history];
	 
	*/
}

- (void)viewWillAppear:(BOOL)animated
{
	[self.navigationController setNavigationBarHidden:YES];
	
	[super viewWillAppear:animated];
	
}

- (void)viewWillDisappear:(BOOL)animated
{
	[self.navigationController setNavigationBarHidden:NO];
	
	[super viewWillDisappear:animated];
}

- (void)viewDidUnload
{
	[self.mapView release], self.mapView = nil;
	[self.routeView release], self.routeView = nil;
	[self.carDataArray release], self.carDataArray = nil;
	[self.session release], self.session = nil;
	[self.geoCoder release], self.geoCoder = nil;
	
	[super viewDidUnload];
}

- (void)dealloc
{
	[self.mapView release], self.mapView = nil;
	[self.routeView release], self.routeView = nil;
	[self.carDataArray release], self.carDataArray = nil;
	[self.session release], self.session = nil;
	[self.geoCoder release], self.geoCoder = nil;
	
	[super dealloc];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
