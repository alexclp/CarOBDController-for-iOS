//
//  DocsDataViewController.m
//  CarOBDController
//
//  Created by Alexandru Clapa on 27.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "DocsDataViewController.h"
#import "CarInfoDatabase.h"

@interface DocsDataViewController ()

@end

@implementation DocsDataViewController

@synthesize documentData;
@synthesize expirationDate;
@synthesize datePicker;
@synthesize textField;
@synthesize saveButton;
@synthesize durationButton;
@synthesize initialDate;
@synthesize duration;
@synthesize editing;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (NSDate *)getDateFromString:(NSString *)string withFormat:(NSString *)format
{
	NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
	[formatter setDateFormat:format];
	
	NSDate *converted = [formatter dateFromString:string];
	return converted;
}

- (NSString *)getStringFromDate:(NSDate *)date withFormat:(NSString *)format
{
	NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
	[formatter setDateFormat:format];
	
	NSString *converted = [formatter stringFromDate:date];
	return converted;
}

- (NSDate *)substractWeeks:(NSInteger)weeks fromDate:(NSString *)date
{
	NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
	[dateFormatter setDateFormat:@"dd/MM/yyyy"];
	NSDate *dateFromString = [dateFormatter dateFromString:date];
	
	NSCalendar *currentCalendar = [NSCalendar currentCalendar];
	NSDateComponents *dateComp = [[NSDateComponents alloc] init];
	[dateComp setMonth:weeks];
	NSDate *finalDate = [currentCalendar dateByAddingComponents:dateComp toDate:dateFromString options:0];
	return finalDate;
}

- (void)scheduleNotification
{
	UILocalNotification *localNotification = [[UILocalNotification alloc] init];
	localNotification.timeZone = [NSTimeZone defaultTimeZone];
	localNotification.alertBody = [NSString stringWithFormat:@"%@ expired", [self.documentData objectForKey:@"title"]];
	localNotification.alertAction = @"OK";
	localNotification.soundName = UILocalNotificationDefaultSoundName;
	localNotification.applicationIconBadgeNumber = 1;
	
	for (int i = 4; i >= 0; i --) {
		localNotification.fireDate = [self substractWeeks:i fromDate:self.expirationDate.text];
		[[UIApplication sharedApplication] scheduleLocalNotification:localNotification];
	}
	
	[localNotification release];
}

- (NSString *)getExpirationDateFromDate:(NSString *)date andDuration:(NSString *)dur
{
	NSDateFormatter *dF = [[[NSDateFormatter alloc] init] autorelease];
	[dF setDateFormat:@"dd/MM/yyyy"];
	NSDate *initialDate = [dF dateFromString:date];
	NSCalendar *currentCalendar = [NSCalendar currentCalendar];
	NSDateComponents *dateComponent = [[[NSDateComponents alloc] init] autorelease];
	[dateComponent setMonth:dur.integerValue];
	NSDate *finalDate = [currentCalendar dateByAddingComponents:dateComponent toDate:initialDate options:0];
	return [dF stringFromDate:finalDate];
}

- (void)checkForDocumentInDatabase
{
	NSString *documentTitle = [self.documentData objectForKey:@"title"];
	NSDictionary *document = [[NSDictionary alloc] initWithDictionary:[[CarInfoDatabase database] getCarDocument:documentTitle]];
	self.documentData = [NSMutableDictionary dictionaryWithDictionary:document];
	[self.documentData setObject:self.title forKey:@"title"];
	if ([document objectForKey:@"initialDate"]) {
		NSString *expiration = [self getExpirationDateFromDate:[document objectForKey:@"initialDate"] andDuration:[document objectForKey:@"duration"]];
		NSString *durationRo = [NSString string];
		if ([[document objectForKey:@"duration"] isEqualToString:@"6"]) {
			durationRo = @"Trimestrial";
		} else {
			durationRo = @"Anual";
		}
		
		self.saveButton.hidden = YES;
		self.durationButton.hidden = YES;
		self.textField.hidden = YES;
		
		self.duration.hidden = NO;
		self.initialDate.hidden = NO;
		self.expirationDate.hidden = NO;
		
		self.expirationDate.text = expiration;
		self.duration.text = durationRo;
		self.initialDate.text = [document objectForKey:@"initialDate"];
		
		[self scheduleNotification];
	}
}



#pragma mark UIActionSheet protocol

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex
{
	NSLog(@"settttt");
	if (buttonIndex == 0) {
		[self.documentData setObject:@"6" forKey:@"duration"];
	} else if (buttonIndex == 1) {
		[self.documentData setObject:@"12" forKey:@"duration"];
	}
}

#pragma mark User Interaction

- (void)selectedInitialDate
{
	NSDate *date = self.datePicker.date;
	NSDateFormatter *df = [[NSDateFormatter alloc] init];
	[df setDateFormat:@"dd/MM/yyyy"];
	NSString *stringFromDate = [df stringFromDate:date];
	NSLog(@"string from date = %@", stringFromDate);
	[self.documentData setObject:stringFromDate forKey:@"initialDate"];
	self.textField.text = stringFromDate;
}

- (void)editInfo
{
	self.editing = YES;
	
	self.saveButton.hidden = NO;
	self.durationButton.hidden = NO;
	self.textField.hidden = NO;
	self.datePicker.hidden = NO;
	
	self.duration.hidden = YES;
	self.initialDate.hidden = YES;
//	self.expirationDate.hidden = YES;
	
	self.textField.text = [self.documentData objectForKey:@"initialDate"];
	
	UIBarButtonItem *doneButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(editDone)];
	self.navigationItem.rightBarButtonItem = doneButton;

	[self.datePicker setDate:[self getDateFromString:[self.documentData objectForKey:@"initialDate"] withFormat:@"dd/MM/yyyy"]];
}

- (void)editDone
{
	self.datePicker.hidden = YES;
	[self checkForDocumentInDatabase];
	UIBarButtonItem *editButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemEdit target:self action:@selector(editInfo)];
	self.navigationItem.rightBarButtonItem = editButton;
}

- (IBAction)selectDuration:(UIButton *)button
{
	UIActionSheet *actionSheet = [[UIActionSheet alloc] initWithTitle:@"Durata" delegate:self cancelButtonTitle:@"Cancel" destructiveButtonTitle:nil otherButtonTitles:@"6 luni", @"1 an", nil];
	[actionSheet showInView:self.view];
}

- (IBAction)saveData:(UIButton *)button;
{
	if (self.editing == YES) {
		[[CarInfoDatabase database] updateCarDocumentWithData:self.documentData];
	} else {
		if ([self.documentData objectForKey:@"duration"] && [self.documentData objectForKey:@"initialDate"]) {
			[[CarInfoDatabase database] insertCarDocument:self.documentData];
			NSLog(@"saved");
		} else {
			UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:@"Atentie!" message:@"Nu ati selectat toate datele" delegate:nil cancelButtonTitle:@"OK" otherButtonTitles:nil];
			[alertView show];
			[alertView release];
		}

	}
}

#pragma mark View Lifecycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	self.title = [self.documentData objectForKey:@"title"];
	self.editing = NO;
	[self checkForDocumentInDatabase];
	
	self.datePicker = [[[UIDatePicker alloc] init] autorelease];
	self.datePicker.datePickerMode = UIDatePickerModeDate;
	[self.datePicker addTarget:self action:@selector(selectedInitialDate) forControlEvents:UIControlEventValueChanged];
	self.textField.inputView = datePicker;
	
	UIBarButtonItem *editButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemEdit target:self action:@selector(editInfo)];
	self.navigationItem.rightBarButtonItem = editButton;
	
	
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
