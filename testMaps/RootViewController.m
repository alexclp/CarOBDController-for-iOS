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
#import "FindMyCarViewController.h"
#import "CarInfoDatabase.h"
#import "RoundProgressBar.h"

@interface RootViewController ()

@end

@implementation RootViewController

@synthesize carName;
@synthesize carVin;
@synthesize ownerName;
@synthesize skillProgress;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

#pragma mark User Interaction

- (IBAction)pushMapsViewController:(UIButton *)button
{
	SessionsViewController *svc = [[SessionsViewController alloc] init];
	[self.navigationController pushViewController:svc animated:YES];
	[svc release];
}

- (IBAction)pushGaugesViewController:(UIButton *)button
{
	MainViewController *mvc = [[MainViewController alloc] init];
	[self.navigationController pushViewController:mvc animated:YES];
	[mvc release];
}

- (IBAction)pushCarDocsViewController:(UIButton *)button
{
	CarDocsViewController *cvc = [[CarDocsViewController alloc] init];
	[self.navigationController pushViewController:cvc animated:YES];
	[cvc release];
}

- (IBAction)pushErrorViewController:(UIButton *)sender
{
	CarErrorViewController *err = [[CarErrorViewController alloc] init];
	[self.navigationController pushViewController:err animated:YES];
	[err release];
}

- (IBAction)pushSettingsViewController:(UIButton *)button
{
	SettingsViewController *svc = [[SettingsViewController alloc] init];
	[self.navigationController pushViewController:svc animated:YES];
	[svc release];
}

- (IBAction)pushFindMyCarViewController:(UIButton *)button
{
	FindMyCarViewController *fvc = [[FindMyCarViewController alloc] init];
	[self.navigationController pushViewController:fvc animated:YES];
	[fvc release];
}

#pragma mark View Lifecycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	self.navigationItem.hidesBackButton = YES;

	
	self.title = @"Choose action";
	
	NSString *imagePath = [[NSBundle mainBundle] pathForResource:@"Evoque-Background@2x" ofType:@"png"];
	self.view.backgroundColor = [UIColor colorWithPatternImage:[UIImage imageWithContentsOfFile:imagePath]];
	
	/*
	self.skillProgress.maxValue = 100;
	self.skillProgress.BarColor = [UIColor blueColor];
	self.skillProgress.value = 31;
	*/
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
