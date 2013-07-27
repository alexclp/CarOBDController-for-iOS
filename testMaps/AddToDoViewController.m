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

@interface AddToDoViewController ()

@end

@implementation AddToDoViewController

@synthesize delegate;
@synthesize name;
@synthesize expirationDate;
@synthesize datePicker;
@synthesize formData;
@synthesize description;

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
	
	return [formatter stringFromDate:date];
}

- (NSDate *)getDateFromString:(NSString *)string withFormat:(NSString *)format
{
	NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
	[formatter setDateFormat:format];
	
	return [formatter dateFromString:format];
}

- (void)selectedExpirationDate
{
	self.expirationDate.text = [self getStringFromDate:self.datePicker.date withFormat:@"dd/MM/yyyy"];
}

- (void)formDone
{
	[self.formData setObject:self.name.text forKey:@"name"];
	[self.formData setObject:self.expirationDate.text forKey:@"expirationDate"];
	[self.formData setObject:self.description.text forKey:@"description"];
	[self.formData setObject:[self getStringFromDate:[NSDate date] withFormat:@"dd/MM/yyyy"] forKey:@"initialDate"];
	
	if (!self.name.text || !self.expirationDate.text) {
		UIAlertView *alertView = [[UIAlertView alloc] initWithTitle:@"Atentie!" message:@"Completati toate campurile!" delegate:self cancelButtonTitle:@"OK" otherButtonTitles:nil];
		[alertView show];
		[alertView release];
	}
	
	[[CarInfoDatabase database] insertToDo:self.formData];
	
	[self.formData release];
	
	[self.delegate userDidFinishedAddingDocument];
	
	[self dismissModalViewControllerAnimated:YES];
}

- (void)formCancelled
{
	[self.formData release];
	
	[self dismissModalViewControllerAnimated:YES];
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	UIBarButtonItem *doneButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(formDone)];
	self.navigationItem.rightBarButtonItem = doneButton;
	[doneButton release];
	
	UIBarButtonItem *cancelButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel target:self action:@selector(formCancelled)];
	self.navigationItem.leftBarButtonItem = cancelButton;
	[cancelButton release];
	
	self.formData = [[NSMutableDictionary alloc] init];
	
	self.datePicker = [[UIDatePicker alloc] init];
	[self.datePicker addTarget:self action:@selector(selectedExpirationDate) forControlEvents:UIControlEventValueChanged];
	self.datePicker.datePickerMode = UIDatePickerModeDate;
	self.expirationDate.inputView = datePicker;
	
	self.description.placeholder = @"Description";
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
