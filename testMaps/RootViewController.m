//
//  RootViewController.m
//  testMaps
//
//  Created by Alexandru Clapa on 25.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "RootViewController.h"
#import "MapViewController.h"
#import "CarDocsViewController.h"
#import "CarErrorViewController.h"
#import "SettingsViewController.h"
#import "CarInfoDatabase.h"
#import "STKSpinnerView.h"
#import "CarDocument.h"
#import "Car.h"
#import "SVProgressHUD.h"

#define IS_IPHONE_5 ( fabs( ( double )[ [ UIScreen mainScreen ] bounds ].size.height - ( double )568 ) < DBL_EPSILON )
#define NSLog(__FORMAT__, ...) TFLog((@"%s [Line %d] " __FORMAT__), __PRETTY_FUNCTION__, __LINE__, ##__VA_ARGS__)

@interface RootViewController ()

@property (strong, nonatomic) CLPlacemark *placemark;
@property (strong, nonatomic) CLGeocoder *geocoder;
@property (strong, nonatomic) NSDictionary *dateDocs;
@property (strong, nonatomic) NSMutableArray *sortedDocs;
@property (assign, nonatomic) BOOL connected;
@property (retain, nonatomic) NSTimer *connectingTimer;
@property (assign, nonatomic) BOOL showingCarModel;
@property (assign, nonatomic) BOOL showingHistory;
@property (retain, nonatomic) NSMutableArray *days;
@property (retain, nonatomic) NSMutableDictionary *toDosByTitles;

@end

@implementation RootViewController

@synthesize ownerName;
@synthesize skillLevel;
@synthesize placemark;
@synthesize fFirstAddressLabel;
@synthesize fLength;
@synthesize fSecondAddressLabel;
@synthesize fSpeed;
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
@synthesize connectionStatusImage;
@synthesize connected;
@synthesize setupFirst;
@synthesize setupSecond;
@synthesize connectingTimer;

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

- (NSString *)getNumberOfDaysFromDate:(NSString *)date
{
	NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
	[formatter setDateFormat:@"dd/MM/yyyy"];
	
	NSDate *finalDate = [formatter dateFromString:date];
	NSTimeInterval interval = [finalDate timeIntervalSinceNow];
	
	[formatter release];
	
	return [NSString stringWithFormat:@"%d", (int)interval/86400];
}

- (void)sortToDos
{
	[self.sortedDocs removeAllObjects];
	NSString *title = nil;
	for (NSString *day in self.days) {
		if (title) {
			[self.toDosByTitles removeObjectForKey:title];
		}
		for (NSString *key in self.toDosByTitles) {
			NSDictionary *value = [self.toDosByTitles objectForKey:key];
			if ([[value objectForKey:@"days"] isEqualToString:day]) {
				[self.sortedDocs addObject:[value objectForKey:@"name"]];
				title = key;
				break;
			}
		}
	}
//	NSLog(@"sorted = %@", self.sortedDocs);
}

- (void)getCarDocs
{
	NSArray *toDos = [[CarInfoDatabase database] getAllToDos];
	
	self.days = [[NSMutableArray alloc] init];
	self.toDosByTitles = [[NSMutableDictionary alloc] init];
	self.sortedDocs = [[NSMutableArray alloc] init];
	
	for (NSDictionary *toDo in toDos) {
		NSString *days = [self getNumberOfDaysFromDate:[toDo objectForKey:@"expirationDate"]];
		NSString *expirationDate = [toDo objectForKey:@"expirationDate"];
		NSString *title = [toDo objectForKey:@"name"];
		
		[self.days addObject:days];
		[self.toDosByTitles setObject:@{@"date": expirationDate, @"name": title, @"days": days} forKey:title];
	}
	
	NSMutableArray *tempArray = [NSMutableArray array];
	for (NSString *day in self.days) {
		[tempArray addObject:[NSNumber numberWithDouble:day.doubleValue]];
	}
	
	NSSortDescriptor *lowestToHighest = [NSSortDescriptor sortDescriptorWithKey:@"self" ascending:YES];
	tempArray = (NSMutableArray *)[tempArray sortedArrayUsingDescriptors:[NSArray arrayWithObject:lowestToHighest]];
	
	[self.days removeAllObjects];
	for (NSNumber *day in tempArray) {
		[self.days addObject:[NSString stringWithFormat:@"%@", day]];
	}

	
	[self sortToDos];
}

- (void)setupFirstTimelineFromArray:(NSArray *)array
{
	NSArray *current = [array objectAtIndex:0];
	NSMutableArray *locations = [[NSMutableArray alloc] init];
	int speedSum = 0;
	
//	NSArray *addresses = @[@{@"address": [[current objectAtIndex:0] objectForKey:@"address"]}, @{@"address": [[current objectAtIndex:array.count - 1] objectForKey:@"address"]}];
	
	NSMutableArray *temp = [[NSMutableArray alloc] init];
	
	for (NSDictionary *data in current) {
		NSString *speed = [data objectForKey:@"speed"];
		speedSum += speed.intValue;
		NSString *lng = [data objectForKey:@"longitude"];
		NSString *lat = [data objectForKey:@"latitude"];
		CLLocation *location = [[[CLLocation alloc] initWithLatitude:lng.doubleValue longitude:lat.doubleValue] autorelease];
		[locations addObject:location];
		
		[temp addObject:@{@"longitude": lng, @"latitude": lat}];
	}
	NSString *distance = [self computeDistancesFromArray:locations];
	self.fSpeed.text = [NSString stringWithFormat:@"%d", speedSum/current.count];
	self.fLength.text = [NSString stringWithFormat:@"%.2f", distance.doubleValue/1000];
	self.setupFirst = YES;
	
//	[self updateAddressesFromData:temp.copy];
	
	[self updateAddressesForTimeline:1 fromData:locations andAddresses:nil];
	
	[temp release];
}

- (void)setupSecondTimelineFromArray:(NSArray *)array
{
	NSArray *current = [array objectAtIndex:1];
	NSMutableArray *locations = [[NSMutableArray alloc] init];
	int speedSum = 0;
	
//	NSArray *addresses = @[@{@"address": [[current objectAtIndex:0] objectForKey:@"address"]}, @{@"address": [[current objectAtIndex:array.count - 1] objectForKey:@"address"]}];
	
	NSMutableArray *temp = [[NSMutableArray alloc] init];
	
	for (NSDictionary *data in current) {
		NSString *speed = [data objectForKey:@"speed"];
		speedSum += speed.intValue;
		NSString *lng = [data objectForKey:@"longitude"];
		NSString *lat = [data objectForKey:@"latitude"];
		CLLocation *location = [[[CLLocation alloc] initWithLatitude:lng.doubleValue longitude:lat.doubleValue] autorelease];
		[locations addObject:location];
		
		[temp addObject:@{@"longitude": lng, @"latitude": lat}];
	}
	
	NSString *distance = [self computeDistancesFromArray:locations];
	self.sSpeed.text = [NSString stringWithFormat:@"%d", speedSum/current.count];
	self.sLength.text = [NSString stringWithFormat:@"%.2f", distance.doubleValue/1000];
	self.setupSecond = YES;
	
//	[self updateAddressesFromData:temp.copy];
	
	[self updateAddressesForTimeline:2 fromData:locations andAddresses:nil];
	
	[temp release];
}

- (void)updateAddressesForTimeline:(NSInteger)index fromData:(NSArray *)array andAddresses:(NSArray *)addresses
{
	CLLocation *firstLocation = [array objectAtIndex:0];
	CLLocation *lastLocation = [array objectAtIndex:array.count - 1];
	
//	NSString *firstAddress = [[addresses objectAtIndex:0] objectForKey:@"address"];
//	NSString *secondAddress = [[addresses objectAtIndex:1] objectForKey:@"address"];
	
	NSString *firstAddress = nil;
	NSString *secondAddress = nil;
	
	self.geocoder = [[CLGeocoder alloc] init];
	self.placemark = [[CLPlacemark alloc] init];
	
	switch (index) {
		case 1: {
			if ([firstAddress isEqualToString:@"(null)"] || !firstAddress) {
				[self.geocoder reverseGeocodeLocation:firstLocation completionHandler:^(NSArray *placemarks, NSError *error) {
					if (error == nil && [placemarks count] > 0) {
						self.placemark = [placemarks lastObject];
						self.fFirstAddressLabel.text = [NSString stringWithFormat:@"%@, %@", self.placemark.thoroughfare, self.placemark.locality];
						if ([self.fFirstAddressLabel.text isEqualToString:@"(null), (null)"]) {
							self.fFirstAddressLabel.text = [NSString stringWithFormat:@"%f, %f", firstLocation.coordinate.latitude, firstLocation.coordinate.longitude];
						}
					} else {
						NSLog(@"%@", error.debugDescription);
					}
				}];
			} else {
				if ([firstAddress isEqualToString:@"(null), (null"]) {
					self.fFirstAddressLabel.text = [NSString stringWithFormat:@"%f, %f", firstLocation.coordinate.latitude, firstLocation.coordinate.longitude];
				} else {
					self.fFirstAddressLabel.text = firstAddress;
				}
			}
			
			if ([secondAddress isEqualToString:@"(null)"] || !secondAddress) {
				self.geocoder = [[CLGeocoder alloc] init];
				self.placemark = [[CLPlacemark alloc] init];
				
				[self.geocoder reverseGeocodeLocation:lastLocation completionHandler:^(NSArray *placemarks, NSError *error) {
					if (error == nil && [placemarks count] > 0) {
						self.placemark = [placemarks lastObject];
						self.fSecondAddressLabel.text = [NSString stringWithFormat:@"%@, %@", self.placemark.thoroughfare, self.placemark.locality];
						if ([self.fSecondAddressLabel.text isEqualToString:@"(null), (null)"]) {
							self.fSecondAddressLabel.text = [NSString stringWithFormat:@"%f, %f", lastLocation.coordinate.latitude, lastLocation.coordinate.longitude];
						}
					} else {
						NSLog(@"%@", error.debugDescription);
					}
				}];
			} else {
				if ([secondAddress isEqualToString:@"(null), (null"]) {
					self.fSecondAddressLabel.text = [NSString stringWithFormat:@"%f, %f", firstLocation.coordinate.latitude, lastLocation.coordinate.longitude];
				} else {
					self.fSecondAddressLabel.text = firstAddress;
				}
			}
			break;
		}
		case 2: {
			if ([firstAddress isEqualToString:@"(null)"] || !firstAddress) {
				[self.geocoder reverseGeocodeLocation:firstLocation completionHandler:^(NSArray *placemarks, NSError *error) {
					if (error == nil && [placemarks count] > 0) {
						self.placemark = [placemarks lastObject];
						self.sFirstAddressLabel.text = [NSString stringWithFormat:@"%@, %@", self.placemark.thoroughfare, self.placemark.locality];
						if ([self.sFirstAddressLabel.text isEqualToString:@"(null), (null)"]) {
							self.sFirstAddressLabel.text = [NSString stringWithFormat:@"%f, %f", firstLocation.coordinate.latitude, firstLocation.coordinate.longitude];
						}
					} else {
						NSLog(@"%@", error.debugDescription);
					}
				}];
			} else {
				if ([firstAddress isEqualToString:@"(null), (null"]) {
					self.sFirstAddressLabel.text = [NSString stringWithFormat:@"%f, %f", firstLocation.coordinate.latitude, firstLocation.coordinate.longitude];
				} else {
					self.sFirstAddressLabel.text = firstAddress;
				}
			}
			
			if ([secondAddress isEqualToString:@"(null)"] || !secondAddress) {
				self.geocoder = [[CLGeocoder alloc] init];
				self.placemark = [[CLPlacemark alloc] init];
				
				[self.geocoder reverseGeocodeLocation:lastLocation completionHandler:^(NSArray *placemarks, NSError *error) {
					if (error == nil && [placemarks count] > 0) {
						self.placemark = [placemarks lastObject];
						self.sSecondAddressLabel.text = [NSString stringWithFormat:@"%@, %@", self.placemark.thoroughfare, self.placemark.locality];
						if ([self.sSecondAddressLabel.text isEqualToString:@"(null), (null)"]) {
							self.sSecondAddressLabel.text = [NSString stringWithFormat:@"%f, %f", lastLocation.coordinate.latitude, lastLocation.coordinate.longitude];
						}
					} else {
						NSLog(@"%@", error.debugDescription);
					}
				}];
			} else {
				if ([secondAddress isEqualToString:@"(null), (null"]) {
					self.sSecondAddressLabel.text = [NSString stringWithFormat:@"%f, %f", firstLocation.coordinate.latitude, lastLocation.coordinate.longitude];
				} else {
					self.sSecondAddressLabel.text = firstAddress;
				}
			}
			
			break;
			
		}
			
		default:
			break;
	}

}

- (NSString *)computeDistancesFromArray:(NSArray *)array
{
	CLLocation *firstLocation = [array objectAtIndex:0];
	int distance = 0;
	for (int i = 1; i < array.count; i++) {
		CLLocation *secondLocation = [array objectAtIndex:i];
		distance += [secondLocation distanceFromLocation:firstLocation];
		firstLocation = secondLocation;
	}
		
	return [NSString stringWithFormat:@"%d", distance];
}

- (NSString *)computeKmMonitored
{
	NSArray *coords = [NSArray arrayWithArray:[[CarInfoDatabase database] getAllCoordinates]];

	if (coords.count == 0) {
		return @"N/A";
	}
	
	return [NSString stringWithFormat:@"%d KM", [self computeDistancesFromArray:coords].intValue / 1000];
}

- (NSString *)computeAverageSpeed
{
	NSArray *speeds = [[CarInfoDatabase database] getAllSpeeds];

	if (speeds.count == 0) {
		return @"N/A";
	}
	
	int sum = 0;
	for (NSString *speed in speeds) {
		sum += speed.intValue;
	}
	
	return [NSString stringWithFormat:@"%d KM/H", sum/speeds.count];
}

#pragma mark User Interaction

- (IBAction)pushSettingsViewController:(UIButton *)button
{
	if (IS_IPHONE_5) {
		SettingsViewController *svc = [[SettingsViewController alloc] initWithNibName:@"SettingsViewController" bundle:nil];
		[self.navigationController pushViewController:svc animated:YES];
		[svc release];
	} else {
		SettingsViewController *svc = [[SettingsViewController alloc] initWithNibName:@"SettingsViewController@3.5" bundle:nil];
		[self.navigationController pushViewController:svc animated:YES];
		[svc release];
	}
}

- (IBAction)pushFirstSessionMaps:(UIButton *)buttton
{
	if (!self.setupFirst) {
		UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:@"Attention!" message:@"There is no data to show" delegate:nil cancelButtonTitle:@"OK" otherButtonTitles:nil];
		[alertView show];
		[alertView release];
		return;
	}
	
    MapViewController *vc = [[MapViewController alloc] init];
    vc.session = [[[CarInfoDatabase database] getLastTwoSessions] objectAtIndex:0];
    [self.navigationController pushViewController:vc animated:YES];
    [vc release];
}

- (IBAction)pushSecondSessionMaps:(UIButton *)button
{
	if (!self.setupSecond) {
		UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:@"Attention!" message:@"There is no data to show" delegate:nil cancelButtonTitle:@"OK" otherButtonTitles:nil];
		[alertView show];
		[alertView release];
		return;
	}
	
    MapViewController *vc = [[MapViewController alloc] init];
    vc.session = [[[CarInfoDatabase database] getLastTwoSessions] objectAtIndex:1];
    [self.navigationController pushViewController:vc animated:YES];
    [vc release];
}

- (IBAction)pushParkingViewController:(UIButton *)button
{
	if (IS_IPHONE_5) {
		FindMyCarViewController *vc = [[FindMyCarViewController alloc] initWithNibName:@"FindMyCarViewController" bundle:nil];
		vc.delegate = self;
		[self.navigationController pushViewController:vc animated:YES];
		[vc release];
	} else {
		FindMyCarViewController *vc = [[FindMyCarViewController alloc] initWithNibName:@"FindMyCarViewController@3.5" bundle:nil];
		vc.delegate = self;
		[self.navigationController pushViewController:vc animated:YES];
		[vc release];
	}
}

- (IBAction)pushDocsViewController:(UIButton *)button
{
	if (IS_IPHONE_5) {
		CarDocsViewController *vc = [[CarDocsViewController alloc] initWithNibName:@"CarDocsViewController" bundle:nil];
		[self.navigationController pushViewController:vc animated:YES];
		[vc release];
	} else {
		CarDocsViewController *vc = [[CarDocsViewController alloc] initWithNibName:@"CarDocsViewController@3.5" bundle:nil];
		[self.navigationController pushViewController:vc animated:YES];
		[vc release];
	}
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
	if ([dictionary count] == 0) {
		self.parkingLabel.font = [UIFont fontWithName:@"HelveticaNeue" size:14.0];
		self.parkingLabel.text = @"Car was not parked";
		return;
	}
	
	if ([self.parkingLabel.text isEqualToString:@"Parking"] || [self.parkingLabel.text isEqualToString:[dictionary objectForKey:@"address"]] || [self.parkingLabel.text isEqualToString:[NSString stringWithFormat:@"lat:%@, long:%@", [dictionary objectForKey:@"latitude"], [dictionary objectForKey:@"longitude"]]]) {
		NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
		[formatter setDateFormat:@"yyyy-MM-dd HH:mm:ss"];
		NSDate *dateFromString = [formatter dateFromString:[dictionary objectForKey:@"date"]];
		NSTimeInterval interval = [dateFromString timeIntervalSinceNow];
		interval *= -1;
		self.parkingLabel.font = [UIFont fontWithName:@"HelveticaNeue" size:17.0];
		self.parkingLabel.text = [self stringFromTimeInterval:interval];
		[formatter release];
	} else {
		if (![[dictionary objectForKey:@"address"] isEqualToString:@"(null)"]) {
			self.parkingLabel.font = [UIFont fontWithName:@"HelveticaNeue" size:14.0];
			self.parkingLabel.text = [dictionary objectForKey:@"address"];
		} else {
			self.parkingLabel.font = [UIFont fontWithName:@"HelveticaNeue" size:14.0];
			self.parkingLabel.text = [NSString stringWithFormat: @"lat:%@, long:%@", [dictionary objectForKey:@"latitude"], [dictionary objectForKey:@"longitude"]];
		}
	}
}

- (IBAction)tryConnection:(UIButton *)button
{
	if (!self.connected) {
		UIAlertView *connectionOptions = [[UIAlertView alloc] initWithTitle:@"Connection options" message:@"Choose your connection option" delegate:self cancelButtonTitle:@"With device" otherButtonTitles:@"Without device", nil];
		[connectionOptions show];
		[connectionOptions release];
//		[[NSNotificationCenter defaultCenter] postNotificationName:@"StartScan" object:nil];
//		self.connectingTimer = [[NSTimer alloc] init];
//		self.connectingTimer = [NSTimer scheduledTimerWithTimeInterval:15.0 target:self selector:@selector(failedConnection) userInfo:nil repeats:NO];
//		[SVProgressHUD showWithStatus:@"Connecting"];
	} else {
		[[NSNotificationCenter defaultCenter] postNotificationName:@"StopScan" object:nil];
		[[NSNotificationCenter defaultCenter] postNotificationName:@"StopMonitoringWithoutDevice" object:nil];
		
		self.connected = NO;
		self.connectionStatusImage.image = [UIImage imageNamed:@"Connection-OFF.png"];
		
	}
}

- (void)failedConnection
{
	[SVProgressHUD dismiss];
	[self.connectingTimer invalidate];
	self.connectingTimer = nil;
	
	self.connected = NO;

	[[NSNotificationCenter defaultCenter] postNotificationName:@"StopScan" object:nil];
	UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:@"Alert!" message:@"Failed to connect" delegate:nil cancelButtonTitle:@"OK" otherButtonTitles:nil];
	[alertView show];
	[alertView release];
	
	self.connectionButton.enabled = YES;
}

- (void)connectedToOBD
{
	[SVProgressHUD dismiss];
	[self.connectingTimer invalidate];
	self.connected = YES;
	self.connectionStatusImage.image = [UIImage imageNamed:@"Connection-ON.png"];
	
	self.connectionButton.enabled = YES;
}

- (void)carWasParked
{
	self.parkingPlacemark = [[CLPlacemark alloc] init];
	self.geocoder = [[CLGeocoder alloc] init];
	NSDictionary *dictionary = [[CarInfoDatabase database] getParkingSpot];

	CLLocation *location = [[CLLocation alloc] initWithLatitude:[[dictionary objectForKey:@"latitude"] doubleValue] longitude:[[dictionary objectForKey:@"longitude"] doubleValue]];
	
	[self.geocoder reverseGeocodeLocation:location completionHandler:^(NSArray *placemarks, NSError *error) {
		if (error == nil && [placemarks count] > 0) {
			self.parkingPlacemark = [placemarks lastObject];
		} else {
			NSLog(@"%@", error.debugDescription);
		}
	}];
	
	[location release];
}

- (void)setUpTimeline
{	
	NSArray *sessions = [[CarInfoDatabase database] getLastTwoSessions];

	if (sessions.count == 1) {
		[self setupFirstTimelineFromArray:[[CarInfoDatabase database] getTimelineDataFromSessions:sessions]];
	} else if (sessions.count == 2) {
		[self setupFirstTimelineFromArray:[[CarInfoDatabase database] getTimelineDataFromSessions:sessions]];
		[self setupSecondTimelineFromArray:[[CarInfoDatabase database] getTimelineDataFromSessions:sessions]];
	}
	
}

- (void)initToDoLabels
{
	NSArray *arrayOfLabels = [NSArray arrayWithObjects:self.urgentToDo1, self.urgentToDo2, self.regularToDo1, self.regularToDo2, nil];
	NSArray *arrayOfDays = [NSArray arrayWithObjects:self.urgentDays1, self.urgentDays2, self.regularDays1, self.regularDays2, nil];
	NSArray *arrayOfDots = [NSArray arrayWithObjects:self.dotRow1, self.dotRow2, self.dotRow3, self.dotRow4, nil];
	
	for (int i = 0; i < 4; i++) {
		UILabel *label = [arrayOfLabels objectAtIndex:i];
		UILabel *days = [arrayOfDays objectAtIndex:i];
		UIImageView *dotImage = [arrayOfDots objectAtIndex:i];
		
		label.text = @"";
		days.text = @"";
		dotImage.image = nil;
	}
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
		
		/*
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
		 */
		
		label.text = [self.sortedDocs objectAtIndex:i];
		days.text = [self.days objectAtIndex:i];
		
		if (days.text.intValue > 10) {
			dotImage.image = [UIImage imageNamed:@"base_green@2x.png"];
		} else {
			dotImage.image = [UIImage imageNamed:@"base@2x.png"];
		}
	}
	
	[dF release];
}

- (void)updateAddressesFromData:(NSDictionary *)data
{
	NSMutableDictionary *dict = [[NSMutableDictionary alloc] init];
	
	[dict setObject:[data objectForKey:@"latitude"] forKey:@"latitude"];
	[dict setObject:[data objectForKey:@"longitude"] forKey:@"longitude"];
	
	self.geocoder = [[CLGeocoder alloc] init];
	self.placemark = [[CLPlacemark alloc] init];
	
	CLLocation *location = [[CLLocation alloc] initWithLatitude:[[data objectForKey:@"latitude"] doubleValue] longitude:[[data objectForKey:@"longitude"] doubleValue]];
	
	[self.geocoder reverseGeocodeLocation:location completionHandler:^(NSArray *placemarks, NSError *error) {
		if (error == nil && [placemarks count] > 0) {
			self.placemark = [placemarks lastObject];
			NSString *address = [NSString stringWithFormat:@"%@, %@", self.placemark.thoroughfare, self.placemark.locality];
			[dict setObject:address forKey:@"address"];
			[[CarInfoDatabase database] updateTrafficDataWithAddress:dict];
			[dict release];
		}
	}];
}

- (IBAction)flipUserInfoView:(UIButton *)button
{
	/*
	UIView *holderView = [[UIView alloc] initWithFrame:CGRectMake(163, 5.0, 152.0, 130)];

	holderView.backgroundColor = [UIColor greenColor];

	[UIView transitionFromView:self.userInfoView
						toView:holderView
					  duration:1.0f
					   options:UIViewAnimationOptionTransitionFlipFromRight
					completion:^(BOOL finished) {}];
	
	[UIView beginAnimations:nil context:nil];
	[UIView setAnimationDuration:1.0];
	[UIView setAnimationTransition:UIViewAnimationTransitionFlipFromLeft forView:self.userInfoView cache:true];
	 
	[self.userInfoView removeFromSuperview];
	[self.view addSubview:holderView];
	[self.view sendSubviewToBack:self.userInfoView];
	
	
	
	[UIView commitAnimations];
	*/
		
	if (self.showingCarModel) {
		self.showingCarModel = NO;
		self.carBackground.hidden = YES;
		self.skillTitleLabel.text = @"SKILL";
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
		
		if (score.intValue <= 0) {
			self.scoreLabel.text = @"N/A";
			self.skillLabel.text = @"N/A";
		}
	} else {
		
		self.showingCarModel = YES;
		
		self.carBackground.hidden = NO;
		
		Car *currentCar = [[CarInfoDatabase database] getCurrentCar];
		
		NSString *toShow = nil;
		if ([currentCar.makeName isEqualToString:@"(null)"] && [currentCar.modelName isEqualToString:@"(null)"]) {
			toShow = @"N/A";
		} else if ([currentCar.modelName isEqualToString:@"(null)"]) {
			toShow = [NSString stringWithFormat:@"%@", currentCar.makeName];
		} else {
			toShow = [NSString stringWithFormat:@"%@ %@", currentCar.makeName, currentCar.modelName];
		}
		self.skillTitleLabel.text = @"CAR";
		self.skillLabel.text = toShow;
		
		self.skillTitleLabel.hidden = NO;
		self.skillLabel.hidden = NO;
	}
}

- (IBAction)flipDataHistory:(UIButton *)button
{
	if (self.showingHistory) {
		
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
		
		if (score.intValue <= 0) {
			self.scoreLabel.text = @"N/A";
			self.skillLabel.text = @"N/A";
		}
	
		self.compassBackground.hidden = YES;
		
		self.showingHistory = NO;
		
		self.kmMonitoredTitleLabel.hidden = YES;
		self.kmMonitoredLabel.hidden = YES;
		self.speedTitleLabel.hidden = YES;
		self.speedLabel.hidden = YES;
		self.skillLevel.hidden = NO;
		self.scoreLabel.hidden = NO;
	} else {
		self.showingHistory = YES;
		
		self.compassBackground.hidden = NO;
		
		self.skillLevel.hidden = YES;
		self.scoreLabel.hidden = YES;
		
		self.kmMonitoredLabel.text = [self computeKmMonitored];
		self.kmMonitoredTitleLabel.hidden = NO;
		self.kmMonitoredLabel.hidden = NO;
		
		self.speedTitleLabel.hidden = NO;
		self.speedLabel.hidden = NO;
		self.speedLabel.text = [self computeAverageSpeed];
	}
}

- (UIStatusBarStyle)preferredStatusBarStyle
{
	return UIStatusBarStyleLightContent;
}

#pragma mark UIAlertView Delegate

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex
{
	if (buttonIndex == 0) {
		NSLog(@"with device");
		[[NSNotificationCenter defaultCenter] postNotificationName:@"StartScan" object:nil];
		self.connectingTimer = [[NSTimer alloc] init];
		self.connectingTimer = [NSTimer scheduledTimerWithTimeInterval:15.0 target:self selector:@selector(failedConnection) userInfo:nil repeats:NO];
		[SVProgressHUD showWithStatus:@"Connecting"];
		self.connectionButton.enabled = NO;
	} else {
		NSLog(@"without device");
		[[NSNotificationCenter defaultCenter] postNotificationName:@"MonitorWithoutDevice" object:nil];
		self.connectionStatusImage.image = [UIImage imageNamed:@"Connection-ON"];
		self.connected = YES;
		
		self.showingCarModel = YES;
		
		self.carBackground.hidden = NO;
		
		Car *currentCar = [[CarInfoDatabase database] getCurrentCar];
		
		NSString *toShow = nil;
		if ([currentCar.makeName isEqualToString:@"(null)"] && [currentCar.modelName isEqualToString:@"(null)"]) {
			toShow = @"N/A";
		} else if ([currentCar.modelName isEqualToString:@"(null)"]) {
			toShow = [NSString stringWithFormat:@"%@", currentCar.makeName];
		} else {
			toShow = [NSString stringWithFormat:@"%@ %@", currentCar.makeName, currentCar.modelName];
		}
		self.skillTitleLabel.text = @"CAR";
		self.skillLabel.text = toShow;
		
		self.skillTitleLabel.hidden = NO;
		self.skillLabel.hidden = NO;
		
		self.kmMonitoredLabel.text = [self computeKmMonitored];
		self.kmMonitoredTitleLabel.hidden = NO;
		self.kmMonitoredLabel.hidden = NO;
	}
}

#pragma mark View Lifecycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	
	[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(connectedToOBD) name:@"ConnectedToOBD" object:nil];
	
	self.connected = NO;
	
	[self setUpTimeline];
	[self getCarDocs];
	[self setUpToDos];
	
	NSString *imagePath = [[NSBundle mainBundle] pathForResource:@"Evoque-Background@2x" ofType:@"png"];
	self.view.backgroundColor = [UIColor colorWithPatternImage:[UIImage imageWithContentsOfFile:imagePath]];
		
	/*
	NSString *score = [[CarInfoDatabase database] getCurrentScore];

	self.skillLevel.progress = score.doubleValue / 100;
	self.skillLevel.color = [UIColor colorWithRed:20/255.0 green:185/255.0 blue:214/255.0 alpha:1.0];
	self.scoreLabel.text = [NSString stringWithFormat:@"%@", score];
	self.scoreLabel.text = [self.scoreLabel.text stringByAppendingString:@"%"];
	
	NSLog(@"score = %d", score.intValue);
	
	if (score.intValue <= 50) {
		self.skillLabel.text = @"Beginner";
	} else if (score.intValue <= 70) {
		self.skillLabel.text = @"Intermidiate";
	} else {
		self.skillLabel.text = @"Advanced";
	}
	
	if (score.intValue <= 0) {
		self.scoreLabel.text = @"N/A";
		self.skillLabel.text = @"N/A";
	}
	
	Car *currentCar = [[CarInfoDatabase database] getCurrentCar];
	self.ownerName.text = currentCar.ownerName;
	*/
	
	self.carBackground.hidden = NO;
	
	Car *currentCar = [[CarInfoDatabase database] getCurrentCar];
	
	NSString *toShow = nil;
	if ([currentCar.makeName isEqualToString:@"(null)"] && [currentCar.modelName isEqualToString:@"(null)"]) {
		toShow = @"N/A";
	} else if ([currentCar.modelName isEqualToString:@"(null)"]) {
		toShow = [NSString stringWithFormat:@"%@", currentCar.makeName];
	} else {
		toShow = [NSString stringWithFormat:@"%@ %@", currentCar.makeName, currentCar.modelName];
	}
	self.skillTitleLabel.text = @"CAR";
	self.skillLabel.text = toShow;
	
	self.showingHistory = YES;
	self.showingCarModel = YES;
	
	self.compassBackground.hidden = NO;
	
	self.skillLevel.hidden = YES;
	self.scoreLabel.hidden = YES;
	
	self.kmMonitoredLabel.text = [self computeKmMonitored];
	self.kmMonitoredTitleLabel.hidden = NO;
	self.kmMonitoredLabel.hidden = NO;
	
	self.speedTitleLabel.hidden = NO;
	self.speedLabel.hidden = NO;
	self.speedLabel.text = [self computeAverageSpeed];
}

- (void)viewWillAppear:(BOOL)animated
{
//	[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(connectedToOBD) name:@"lala" object:nil];
	[self.navigationController setNavigationBarHidden:YES];
	
	[self setUpTimeline];
	[self getCarDocs];
	[self initToDoLabels];
	[self setUpToDos];

	Car *currentCar = [[CarInfoDatabase database] getCurrentCar];
	self.ownerName.text = currentCar.ownerName;
	if ([currentCar.ownerName isEqualToString:@"(null)"]) {
		self.ownerName.text = nil;
	}
}

- (void)viewWillDisappear:(BOOL)animated
{
	[[NSNotificationCenter defaultCenter] removeObserver:self name:@"ConnectedToOBD" object:nil];
}

- (void)viewDidUnload
{
//	[self.parkingPlacemark release], self.parkingPlacemark = nil;
//	[self.placemark release], self.placemark = nil;
	[self.geocoder release], self.geocoder = nil;
	[self.dateDocs release], self.dateDocs = nil;
//	[self.sortedDocs release], self.sortedDocs = nil;
	[self.connectingTimer release], self.connectingTimer = nil;
	[self.days release], self.days = nil;
	[self.sortedDocs release], self.sortedDocs = nil;
	
	[self.ownerName release], self.ownerName = nil;
	[self.fFirstAddressLabel release], self.fFirstAddressLabel = nil;
	[self.fSecondAddressLabel release], self.fSecondAddressLabel = nil;
	[self.fLength release], self.fLength = nil;
	[self.fSpeed release], self.fSpeed = nil;
	[self.sFirstAddressLabel release], self.sFirstAddressLabel = nil;
	[self.sSecondAddressLabel release], self.sSecondAddressLabel = nil;
	[self.sLength release], self.sLength = nil;
	[self.sSpeed release], self.sSpeed = nil;
	[self.urgentDays1 release], self.urgentDays1 = nil;
	[self.urgentDays2 release], self.urgentDays2 = nil;
	[self.urgentToDo1 release], self.urgentToDo1 = nil;
	[self.urgentToDo2 release], self.urgentToDo2 = nil;
	[self.regularDays1 release], self.regularDays1 = nil;
	[self.regularDays2 release], self.regularDays2 = nil;
	[self.regularToDo1 release], self.regularToDo1 = nil;
	[self.regularToDo2 release], self.regularToDo2 = nil;
	[self.scoreLabel release], self.scoreLabel = nil;
	[self.skillLabel release], self.skillLabel = nil;
	[self.dotRow1 release], self.dotRow1 = nil;
	[self.dotRow2 release], self.dotRow2 = nil;
	[self.dotRow3 release], self.dotRow3 = nil;
	[self.dotRow4 release], self.dotRow4 = nil;
	[self.parkingLabel release], self.parkingLabel = nil;
	[self.skillLevel release], self.skillLevel = nil;
	
	[super viewDidUnload];
}
 

- (void)dealloc
{
	[self.geocoder release], self.geocoder = nil;
	[self.dateDocs release], self.dateDocs = nil;
	[self.connectingTimer release], self.connectingTimer = nil;
	[self.days release], self.days = nil;
	[self.sortedDocs release], self.sortedDocs = nil;
	
	[self.ownerName release], self.ownerName = nil;
	[self.fFirstAddressLabel release], self.fFirstAddressLabel = nil;
	[self.fSecondAddressLabel release], self.fSecondAddressLabel = nil;
	[self.fLength release], self.fLength = nil;
	[self.fSpeed release], self.fSpeed = nil;
	[self.sFirstAddressLabel release], self.sFirstAddressLabel = nil;
	[self.sSecondAddressLabel release], self.sSecondAddressLabel = nil;
	[self.sLength release], self.sLength = nil;
	[self.sSpeed release], self.sSpeed = nil;
	[self.urgentDays1 release], self.urgentDays1 = nil;
	[self.urgentDays2 release], self.urgentDays2 = nil;
	[self.urgentToDo1 release], self.urgentToDo1 = nil;
	[self.urgentToDo2 release], self.urgentToDo2 = nil;
	[self.regularDays1 release], self.regularDays1 = nil;
	[self.regularDays2 release], self.regularDays2 = nil;
	[self.regularToDo1 release], self.regularToDo1 = nil;
	[self.regularToDo2 release], self.regularToDo2 = nil;
	[self.scoreLabel release], self.scoreLabel = nil;
	[self.skillLabel release], self.skillLabel = nil;
	[self.dotRow1 release], self.dotRow1 = nil;
	[self.dotRow2 release], self.dotRow2 = nil;
	[self.dotRow3 release], self.dotRow3 = nil;
	[self.dotRow4 release], self.dotRow4 = nil;
	[self.parkingLabel release], self.parkingLabel = nil;
	[self.skillLevel release], self.skillLevel = nil;
	
	[super dealloc];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
