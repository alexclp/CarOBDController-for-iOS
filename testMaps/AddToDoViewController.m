//
//  AddToDoViewController.m
//  CarOBDController
//
//  Created by Alexandru Clapa on 26.07.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "AddToDoViewController.h"
#import "CarInfoDatabase.h"
#import "UIPlaceHolderTextView.h"
#import "CarDocsViewController.h"

#define NSLog(__FORMAT__, ...) TFLog((@"%s [Line %d] " __FORMAT__), __PRETTY_FUNCTION__, __LINE__, ##__VA_ARGS__)

@interface AddToDoViewController ()

@end

@implementation AddToDoViewController

@synthesize delegate;
@synthesize name;
@synthesize expirationDate;
@synthesize datePicker;
@synthesize formData;
@synthesize description;
//@synthesize keyboardControls;
@synthesize initial;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (NSString *)getStringFromDate:(NSDate *)date withFormat:(NSString *)format
{
	NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
	[formatter setDateFormat:format];
	
	NSString *result = [formatter stringFromDate:date];
	[formatter release];
	
	return result;
}

- (NSDate *)getDateFromString:(NSString *)string withFormat:(NSString *)format
{
	NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
	[formatter setDateFormat:format];
	
	NSDate *result = [formatter dateFromString:string];
	[formatter release];
	
	return result;
}

- (void)selectedExpirationDate
{
	self.expirationDate.text = [self getStringFromDate:self.datePicker.date withFormat:@"dd/MM/yyyy"];
}

- (void)scheduleNotification
{
	UILocalNotification *notification = [[UILocalNotification alloc] init];
	notification.fireDate = [self getDateFromString:[self.formData objectForKey:@"expirationDate"] withFormat:@"dd/MM/yyyy"];
	notification.timeZone = [NSTimeZone defaultTimeZone];
	
	notification.alertAction = [self.formData objectForKey:@"name"];
	[[UIApplication sharedApplication] scheduleLocalNotification:notification];
	[notification release];
}

- (IBAction)formDone:(UIButton *)button
{
	if (!self.name.text || !self.expirationDate.text || !self.description.text) {
		UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:@"Atentie!" message:@"Completati toate campurile!" delegate:self cancelButtonTitle:@"OK" otherButtonTitles:nil];
		[alertView show];
		[alertView release];
		
		return;
	}
	[self.formData setObject:self.name.text forKey:@"name"];
	[self.formData setObject:self.expirationDate.text forKey:@"expirationDate"];
	[self.formData setObject:self.description.text forKey:@"description"];
	[self.formData setObject:[self getStringFromDate:[NSDate date] withFormat:@"dd/MM/yyyy"] forKey:@"initialDate"];

	if (self.initial) {
		[[CarInfoDatabase database] insertToDo:self.formData];
	} else {
		[[CarInfoDatabase database] updateToDoWithInfo:self.formData];
	}
	
	[self scheduleNotification];
	
	[self.formData release];
	
	[self.delegate userDidFinishedAddingDocument];
	
	[self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)formCanceled:(UIButton *)button
{
	[self.formData release];
	[self.delegate userDidPressCancelButton];
	[self.navigationController popViewControllerAnimated:YES];
}

- (void)dismissKeyboard
{
	[self.view endEditing:YES];
}

#pragma mark UITextField Delegate

- (void)textFieldDidEndEditing:(UITextField *)textField
{
	if ([textField isEqual:self.title]) {
		[self.formData setObject:self.name.text forKey:@"name"];
	} else if ([textField isEqual:self.expirationDate]) {
		[self.formData setObject:self.expirationDate.text forKey:@"expirationDate"];
		[self.formData setObject:[self getStringFromDate:[NSDate date] withFormat:@"dd/MM/yyyy"] forKey:@"initialDate"];
	}
}

#pragma mark BSKeyboardControls

- (UIStatusBarStyle)preferredStatusBarStyle
{
	return UIStatusBarStyleLightContent;
}

- (void)textViewDidBeginEditing:(UITextView *)textView
{
//    [self.keyboardControls setActiveField:textView];
}

#pragma mark View Lifecycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	
	NSString *imagePath = [[NSBundle mainBundle] pathForResource:@"Evoque-Background@2x" ofType:@"png"];
	self.view.backgroundColor = [UIColor colorWithPatternImage:[UIImage imageWithContentsOfFile:imagePath]];

	UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]
								   initWithTarget:self
								   action:@selector(dismissKeyboard)];
	
	[self.view addGestureRecognizer:tap];
	
	UIColor *whiteColor = [UIColor whiteColor];
	self.name.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"To Do Name" attributes:@{NSForegroundColorAttributeName: whiteColor}];
	self.expirationDate.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"Expiration Date" attributes:@{NSForegroundColorAttributeName: whiteColor}];

	self.initial = NO;
	
	if (!self.formData) {
		self.formData = [[NSMutableDictionary alloc] init];
		self.initial = YES;
	}
			
	self.datePicker = [[UIDatePicker alloc] init];
	[self.datePicker addTarget:self action:@selector(selectedExpirationDate) forControlEvents:UIControlEventValueChanged];
	self.datePicker.datePickerMode = UIDatePickerModeDate;
	self.expirationDate.inputView = datePicker;
	self.datePicker.minimumDate = [NSDate date];
	
	self.description.placeholderColor = [UIColor whiteColor];
	self.description.placeholder = @"Description";
	
//	NSArray *textFields = [NSArray arrayWithObjects:self.name, self.description, self.expirationDate, nil];
//	[self setKeyboardControls:[[BSKeyboardControls alloc] initWithFields:textFields]];
//	[self.keyboardControls setDelegate:self];
	
	self.name.text = [self.formData objectForKey:@"name"];
	self.description.text = [self.formData objectForKey:@"description"];
	self.expirationDate.text = [self.formData objectForKey:@"date"];
}

- (void)viewWillAppear:(BOOL)animated
{
	self.navigationController.navigationBarHidden = YES;
	
	[super viewWillAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated
{	
	[super viewWillDisappear:animated];
}

- (void)viewDidUnload
{
	[self.datePicker release], self.datePicker = nil;
	
//	[self.name release], self.name = nil;
//	[self.expirationDate release], self.expirationDate = nil;
//	[self.description release], self.description = nil;
	
	[super viewDidUnload];
}

- (void)dealloc
{
	[self.datePicker release], self.datePicker = nil;
	
//	[self.name release], self.name = nil;
//	[self.expirationDate release], self.expirationDate = nil;
//	[self.description release], self.description = nil;
	
	[super dealloc];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
