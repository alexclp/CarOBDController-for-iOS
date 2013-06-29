//
//  DocsDataViewController.m
//  CarOBDController
//
//  Created by Alexandru Clapa on 27.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "DocsDataViewController.h"

@interface DocsDataViewController ()

@end

@implementation DocsDataViewController

@synthesize documentData;
@synthesize duration;
@synthesize expirationDate;
@synthesize datePicker;
@synthesize textField;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (void)selectedInitialDate
{
	NSDate *date = self.datePicker.date;
	NSDateFormatter *df = [[NSDateFormatter alloc] init];
	[df setDateFormat:@"dd/MM/yyyy"];
	NSString *stringFromDate = [df stringFromDate:date];
	[self.documentData setObject:stringFromDate forKey:@"initial date"];
	self.textField.text = stringFromDate;
}

#pragma mark UIActionSheet protocol

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex
{
	if (buttonIndex == 0) {
		[self.documentData setObject:@"6" forKey:@"duration"];
	} else if (buttonIndex == 1) {
		[self.documentData setObject:@"12" forKey:@"duration"];
	}
}

#pragma mark User Interaction

- (IBAction)selectDate:(UIButton *)button
{
	self.datePicker = [[UIDatePicker alloc] initWithFrame:CGRectMake(0, 0, 200, 100)];
	self.datePicker.datePickerMode = UIDatePickerModeDate;
	self.datePicker.hidden = NO;
    self.datePicker.date = [NSDate date];
	self.datePicker.maximumDate = [NSDate date];
	[self.datePicker addTarget:self action:@selector(selectedInitialDate) forControlEvents:UIControlEventValueChanged];
	[self.view addSubview:self.datePicker];
}

- (IBAction)selectDuration:(UIButton *)button
{
	UIActionSheet *actionSheet = [[UIActionSheet alloc] initWithTitle:@"Durata" delegate:self cancelButtonTitle:@"Cancel" destructiveButtonTitle:nil otherButtonTitles:@"6 luni", @"1 an", nil];
	[actionSheet showInView:self.view];
}

- (IBAction)saveData:(UIButton *)button;
{
	
}

#pragma mark View Lifecycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	self.title = [self.documentData objectForKey:@"title"];
	
	self.datePicker = [[[UIDatePicker alloc] init] autorelease];
	self.datePicker.datePickerMode = UIDatePickerModeDate;
	[self.datePicker addTarget:self action:@selector(selectedInitialDate) forControlEvents:UIControlEventValueChanged];
	self.textField.inputView = datePicker;
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
