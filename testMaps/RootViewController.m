//
//  RootViewController.m
//  testMaps
//
//  Created by Alexandru Clapa on 25.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "RootViewController.h"
#import "MainViewController.h"
#import "MapViewController.h"
#import "SessionsViewController.h"
#import "CarDocsViewController.h"
#import "CarErrorViewController.h"
#import "SettingsViewController.h"
#import "CarInfoDatabase.h"
#import "STKSpinnerView.h"
#import "CarDocument.h"
#import "Car.h"

@interface RootViewController ()

@property (strong, nonatomic) CLPlacemark *placemark;
@property (strong, nonatomic) CLGeocoder *geocoder;
@property (strong, nonatomic) NSDictionary *dateDocs;
@property (strong, nonatomic) NSArray *sortedDocs;

@end

@implementation RootViewController

@synthesize ownerName;
@synthesize skillLevel;
@synthesize placemark;
@synthesize fConsumption;
@synthesize fFirstAddressLabel;
@synthesize fLength;
@synthesize fSecondAddressLabel;
@synthesize fSpeed;
@synthesize sConsumption;
@synthesize sFirstAddressLabel;
@synthesize sLength;
@synthesize sSecondAddressLabel;
@synthesize sSpeed;
@synthesize dateDocs;
@synthesize regularToDo2;
@synthesize regularToDo1;
@synthesize urgentToDo2;
@synthesize urgentToDo1;
@synthesize sortedDocs;
@synthesize urgentDays1;
@synthesize urgentDays2;
@synthesize regularDays1;
@synthesize regularDays2;
@synthesize dotRow1;
@synthesize dotRow2;
@synthesize dotRow3;
@synthesize dotRow4;
@synthesize scoreLabel;
@synthesize skillLabel;
@synthesize parkingLabel;
@synthesize parkingPlacemark;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (NSString *)stringFromTimeInterval:(NSTimeInterval)interval
{
    NSInteger ti = (NSInteger)interval;
    NSInteger seconds = ti % 60;
    NSInteger minutes = (ti / 60) % 60;
    NSInteger hours = (ti / 3600);
    return [NSString stringWithFormat:@"%02ih %02im %02is", hours, minutes, seconds];
}

- (void)getCarDocs
{
	NSArray *toDos = [[CarInfoDatabase database] getAllToDos];
	NSMutableArray *dates = [[NSMutableArray alloc] init];
	NSMutableDictionary *dictionary = [[NSMutableDictionary alloc] init];
	
	NSDateFormatter *dF = [[NSDateFormatter alloc] init];
	[dF setDateFormat:@"dd/MM/yyyy"];
	
	for (NSDictionary *toDo in toDos) {
		NSDate *date = [dF dateFromString:[toDo objectForKey:@"expirationDate"]];
		[dates addObject:date];
		[dictionary setObject:toDo forKey:date];
	}
	[dF release];
	
	NSSortDescriptor *descriptor = [[NSSortDescriptor alloc] initWithKey:@"self" ascending:YES];
	NSArray *descriptors = [NSArray arrayWithObject: descriptor];
	[descriptor release];
	
	self.sortedDocs = [dates sortedArrayUsingDescriptors:descriptors];
	self.dateDocs = [[NSDictionary alloc] initWithDictionary:dictionary.copy];
	[dictionary release];
	[dates release];
	
	/*
	NSArray *docs = [[CarInfoDatabase database] getAllCarDocuments];
	NSMutableArray *dates = [[NSMutableArray alloc] init];
	NSMutableDictionary *dictionary = [[NSMutableDictionary alloc] init];
	
	NSDateFormatter *dF = [[NSDateFormatter alloc] init];
	[dF setDateFormat:@"dd/MM/yyyy"];

	for (CarDocument *doc in docs) {
		NSDate *date = [dF dateFromString:doc.initialDate];
		NSCalendar *currentCalendar = [NSCalendar currentCalendar];
		NSDateComponents *dateComponent = [[[NSDateComponents alloc] init] autorelease];
		[dateComponent setMonth:doc.duration.integerValue];
		NSDate *finalDate = [currentCalendar dateByAddingComponents:dateComponent toDate:date options:0];
		doc.expirationDate = [dF stringFromDate:finalDate];
	}
	
	for (CarDocument *doc in docs) {
		NSDate *date = [dF dateFromString:doc.expirationDate];
		[dates addObject:date];
		[dictionary setObject:doc forKey:date];
	}
	[dF release];
	
	NSSortDescriptor *descriptor = [[NSSortDescriptor alloc] initWithKey:@"self" ascending:YES];
	NSArray *descriptors = [NSArray arrayWithObject: descriptor];
	[descriptor release];
	
	self.sortedDocs = [dates sortedArrayUsingDescriptors:descriptors];
	self.dateDocs = [[NSDictionary alloc] initWithDictionary:dictionary.copy];
	[dictionary release];
	[dates release];
	 */
}

- (void)computeDataFrom:(NSArray *)array
{
	NSArray *current = [array objectAtIndex:0];
	NSMutableArray *locations = [[NSMutableArray alloc] init];
	int speedSum = 0;
	int consumptionSum = 0;
	for (NSDictionary *data in current) {
		NSString *speed = [data objectForKey:@"speed"];
		speedSum += speed.intValue;
		NSString *consumption = [data objectForKey:@"consumption"];
		consumptionSum += consumption.intValue;
		NSString *lng = [data objectForKey:@"longitude"];
		NSString *lat = [data objectForKey:@"latitude"];
		CLLocation *location = [[CLLocation alloc] initWithLatitude:lng.doubleValue longitude:lat.doubleValue];
		[locations addObject:location];
	}
	NSString *distance = [self computeDistancesFromArray:locations andTimeline:1];
	self.fConsumption.text = [NSString stringWithFormat:@"%d", consumptionSum/current.count];
	self.fSpeed.text = [NSString stringWithFormat:@"%d", speedSum/current.count];
	self.fLength.text = [NSString stringWithFormat:@"%.2f", distance.doubleValue/1000];
	
	current = [array objectAtIndex:1];
	locations = [[NSMutableArray alloc] init];
	speedSum = 0;
	consumptionSum = 0;
	for (NSDictionary *data in current) {
		NSString *speed = [data objectForKey:@"speed"];
		speedSum += speed.intValue;
		NSString *consumption = [data objectForKey:@"consumption"];
		consumptionSum += consumption.intValue;
		NSString *lng = [data objectForKey:@"longitude"];
		NSString *lat = [data objectForKey:@"latitude"];
		CLLocation *location = [[CLLocation alloc] initWithLatitude:lng.doubleValue longitude:lat.doubleValue];
		[locations addObject:location];
	}
	distance = [self computeDistancesFromArray:locations andTimeline:2];
	self.sConsumption.text = [NSString stringWithFormat:@"%d", consumptionSum/current.count];
	self.sSpeed.text = [NSString stringWithFormat:@"%d", speedSum/current.count];
	self.sLength.text = [NSString stringWithFormat:@"%.2f", distance.doubleValue/1000];
}

- (NSString *)computeDistancesFromArray:(NSArray *)array andTimeline:(NSInteger)index
{
	CLLocation *firstLocation = [array objectAtIndex:0];
	int distance = 0;
	for (int i = 1; i < array.count; i++) {
		CLLocation *secondLocation = [array objectAtIndex:i];
		distance += [secondLocation distanceFromLocation:firstLocation];
		firstLocation = secondLocation;
	}
	firstLocation = [array objectAtIndex:0];
	CLLocation *lastLocation = [array objectAtIndex:array.count - 1];
	
	self.geocoder = [[CLGeocoder alloc] init];
	self.placemark = [[CLPlacemark alloc] init];
	
	switch (index) {
		case 1: {
			[self.geocoder reverseGeocodeLocation:firstLocation completionHandler:^(NSArray *placemarks, NSError *error) {
				if (error == nil && [placemarks count] > 0) {
					self.placemark = [placemarks lastObject];
					self.fFirstAddressLabel.text = [NSString stringWithFormat:@"%@, %@", self.placemark.thoroughfare, self.placemark.locality];
				} else {
					NSLog(@"%@", error.debugDescription);
				}
			}];
		
			self.geocoder = [[CLGeocoder alloc] init];
			self.placemark = [[CLPlacemark alloc] init];
			
			[self.geocoder reverseGeocodeLocation:lastLocation completionHandler:^(NSArray *placemarks, NSError *error) {
				if (error == nil && [placemarks count] > 0) {
					self.placemark = [placemarks lastObject];
					self.fSecondAddressLabel.text = [NSString stringWithFormat:@"%@, %@", self.placemark.thoroughfare, self.placemark.locality];
				} else {
					NSLog(@"%@", error.debugDescription);
				}
			}];
			break;
		}
		case 2: {
			[self.geocoder reverseGeocodeLocation:firstLocation completionHandler:^(NSArray *placemarks, NSError *error) {
				if (error == nil && [placemarks count] > 0) {
					self.placemark = [placemarks lastObject];
					self.sFirstAddressLabel.text = [NSString stringWithFormat:@"%@, %@", self.placemark.thoroughfare, self.placemark.locality];
				} else {
					NSLog(@"%@", error.debugDescription);
				}
			}];
			
			self.geocoder = [[CLGeocoder alloc] init];
			self.placemark = [[CLPlacemark alloc] init];
			
			[self.geocoder reverseGeocodeLocation:lastLocation completionHandler:^(NSArray *placemarks, NSError *error) {
				if (error == nil && [placemarks count] > 0) {
					self.placemark = [placemarks lastObject];
					self.sSecondAddressLabel.text = [NSString stringWithFormat:@"%@, %@", self.placemark.thoroughfare, self.placemark.locality];
				} else {
					NSLog(@"%@", error.debugDescription);
				}
			}];
			break;

		}
			
		default:
			break;
	}
	
	return [NSString stringWithFormat:@"%d", distance];
}

#pragma mark User Interaction

- (IBAction)pushSettingsViewController:(UIButton *)button
{
	SettingsViewController *svc = [[SettingsViewController alloc] init];
	[self.navigationController pushViewController:svc animated:YES];
	[svc release];
}

- (IBAction)pushFirstSessionMaps:(UIButton *)buttton
{
    MapViewController *vc = [[MapViewController alloc] init];
    vc.session = [[[CarInfoDatabase database] getLastTwoSessions] objectAtIndex:0];
    [self.navigationController pushViewController:vc animated:YES];
    [vc release];
}

- (IBAction)pushSecondSessionMaps:(UIButton *)button
{
    MapViewController *vc = [[MapViewController alloc] init];
    vc.session = [[[CarInfoDatabase database] getLastTwoSessions] objectAtIndex:1];
    [self.navigationController pushViewController:vc animated:YES];
    [vc release];
}

- (IBAction)pushParkingViewController:(UIButton *)button
{
	FindMyCarViewController *vc = [[FindMyCarViewController alloc] init];
	vc.delegate = self;
	[self.navigationController pushViewController:vc animated:YES];
	[vc release];
}

- (IBAction)pushDocsViewController:(UIButton *)button
{
	CarDocsViewController *vc = [[CarDocsViewController alloc] init];
	[self.navigationController pushViewController:vc animated:YES];
	[vc release];
}

- (IBAction)pushErrorViewController:(UIButton *)button
{
	CarErrorViewController *vc = [[CarErrorViewController alloc] init];
	[self.navigationController pushViewController:vc animated:YES];
	[vc release];
}

- (IBAction)showTimeElapsedFromParking:(UIButton *)button
{
	NSDictionary *dictionary = [[CarInfoDatabase database] getParkingSpot];
	NSLog(@"dict = %@", dictionary);
	if ([self.parkingLabel.text isEqualToString:@"Parking"] || [self.parkingLabel.text isEqualToString:[NSString stringWithFormat:@"%@ %@", self.placemark.subThoroughfare, self.placemark.thoroughfare]] || [self.parkingLabel.text isEqualToString:[NSString stringWithFormat:@"lat:%@, long:%@", [dictionary objectForKey:@"latitude"], [dictionary objectForKey:@"longitude"]]]) {
		NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
		[formatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
		NSDate *dateFromString = [formatter dateFromString:[dictionary objectForKey:@"date"]];
		NSTimeInterval interval = [dateFromString timeIntervalSinceNow];
		interval *= -1;
		self.parkingLabel.font = [UIFont fontWithName:@"HelveticaNeue" size:17.0];
		self.parkingLabel.text = [self stringFromTimeInterval:interval];
	} else if (self.placemark) {
		if (self.placemark.thoroughfare && self.placemark.locality) {
			self.parkingLabel.font = [UIFont fontWithName:@"HelveticaNeue" size:14.0];
			self.parkingLabel.text = [NSString stringWithFormat:@"%@ %@", self.placemark.subThoroughfare, self.placemark.thoroughfare];
		} else {
			self.parkingLabel.font = [UIFont fontWithName:@"HelveticaNeue" size:14.0];
			self.parkingLabel.text = [NSString stringWithFormat: @"lat:%@, long:%@", [dictionary objectForKey:@"latitude"], [dictionary objectForKey:@"longitude"]];
		}
	} else {
		self.parkingLabel.text = @"Parking";
	}
}

- (void)testingMode
{
	MainViewController *vc = [[MainViewController alloc] init];
	[self.navigationController pushViewController:vc animated:YES];
	[vc release];
}

- (void)carWasParked
{
	self.parkingPlacemark = [[CLPlacemark alloc] init];
	self.geocoder = [[CLGeocoder alloc] init];
	NSDictionary *dictionary = [[CarInfoDatabase database] getParkingSpot];
	
	CLLocation *location = [[CLLocation alloc] initWithLatitude:[[dictionary objectForKey:@"latitude"] doubleValue] longitude:[[dictionary objectForKey:@"longitude"] doubleValue]];
	
	[self.geocoder reverseGeocodeLocation:location completionHandler:^(NSArray *placemarks, NSError *error) {
		if (error == nil && [placemarks count] > 0) {
			self.placemark = [placemarks lastObject];
		} else {
			NSLog(@"%@", error.debugDescription);
		}
	}];
}

#pragma mark View Lifecycle

- (void)setUpTimeline
{
	NSArray *sessionsData = [[CarInfoDatabase database] getTimelineDataFromSessions:[[CarInfoDatabase database] getLastTwoSessions]];
	
	[self computeDataFrom:sessionsData];
}

- (void)setUpToDos
{	
	NSArray *arrayOfLabels = [NSArray arrayWithObjects:self.urgentToDo1, self.urgentToDo2, self.regularToDo1, self.regularToDo2, nil];
	NSArray *arrayOfDays = [NSArray arrayWithObjects:self.urgentDays1, self.urgentDays2, self.regularDays1, self.regularDays2, nil];
	NSArray *arrayOfDots = [NSArray arrayWithObjects:self.dotRow1, self.dotRow2, self.dotRow3, self.dotRow4, nil];
	NSDateFormatter *dF = [[NSDateFormatter alloc] init];
	[dF setDateFormat:@"dd/MM/yyyy"];
	
	
	for (int i = 0; i < self.sortedDocs.count; i++) {
		UILabel *label = [arrayOfLabels objectAtIndex:i];
		UILabel *days = [arrayOfDays objectAtIndex:i];
		UIImageView *dotImage = [arrayOfDots objectAtIndex:i];
//		CarDocument *doc = [self.dateDocs objectForKey:[self.sortedDocs objectAtIndex:i]];
//		label.text = doc.name;
		
		NSDictionary *todo = [self.dateDocs objectForKey:[self.sortedDocs objectAtIndex:i]];
		label.text = [todo objectForKey:@"name"];
		
		NSDate *date = [dF dateFromString:[todo objectForKey:@"expirationDate"]];
		NSTimeInterval interval = [date timeIntervalSinceNow];
		days.text = [NSString stringWithFormat:@"%d", (int)interval/86400];
		if (days.text.intValue > 10) {
			dotImage.image = [UIImage imageNamed:@"base_green@2x.png"];
		} else {
			dotImage.image = [UIImage imageNamed:@"base@2x.png"];
		}
	}
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	self.navigationItem.hidesBackButton = YES;
	
	[self setUpTimeline];
	[self getCarDocs];
	[self setUpToDos];
	self.title = @"Choose action";
	NSString *imagePath = [[NSBundle mainBundle] pathForResource:@"Evoque-Background@2x" ofType:@"png"];
	self.view.backgroundColor = [UIColor colorWithPatternImage:[UIImage imageWithContentsOfFile:imagePath]];
		
	NSString *score = [[CarInfoDatabase database] getCurrentScore];
	self.skillLevel.progress = score.doubleValue / 100;
	self.skillLevel.color = [UIColor colorWithRed:20/255.0 green:185/255.0 blue:214/255.0 alpha:1.0];
	self.scoreLabel.text = [NSString stringWithFormat:@"%@", score];
	self.scoreLabel.text = [self.scoreLabel.text stringByAppendingString:@"%"];
	
	if (score.intValue <= 50) {
		self.skillLabel.text = @"Beginner";
	} else if (score.intValue <= 70) {
		self.skillLabel.text = @"Intermidiate";
	} else {
		self.skillLabel.text = @"Advanced";
	}
	
	Car *currentCar = [[CarInfoDatabase database] getCurrentCar];
	self.ownerName.text = currentCar.ownerName;
	
	UIBarButtonItem *testingButton = [[UIBarButtonItem alloc] initWithTitle:@"Testing" style:UIBarButtonItemStyleBordered target:self action:@selector(testingMode)];
	self.navigationItem.rightBarButtonItem = testingButton;
	[testingButton release];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
