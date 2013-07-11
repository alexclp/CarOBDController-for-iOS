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

@interface RootViewController ()

@end

@implementation RootViewController

@synthesize carName;
@synthesize carVin;
@synthesize ownerName;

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
}

- (IBAction)pushGaugesViewController:(UIButton *)button
{
	MainViewController *mvc = [[MainViewController alloc] init];
	[self.navigationController pushViewController:mvc animated:YES];
}

- (IBAction)pushCarDocsViewController:(UIButton *)button
{
	CarDocsViewController *cvc = [[CarDocsViewController alloc] init];
	[self.navigationController pushViewController:cvc animated:YES];
}

- (IBAction)pushErrorViewController:(UIButton *)sender
{
	CarErrorViewController *err = [[CarErrorViewController alloc] init];
	[self.navigationController pushViewController:err animated:YES];
}

- (IBAction)pushSettingsViewController:(UIButton *)button
{
	SettingsViewController *svc = [[SettingsViewController alloc] init];
	[self.navigationController pushViewController:svc animated:YES];
}

- (IBAction)pushFindMyCarViewController:(UIButton *)button
{
	
}

#pragma mark View Lifecycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	self.navigationItem.hidesBackButton = YES;
	self.title = @"Choose action";
	NSString *imagePath = [[NSBundle mainBundle] pathForResource:@"rrevb" ofType:@"jpg"];
	self.view.backgroundColor = [UIColor colorWithPatternImage:[UIImage imageWithContentsOfFile:imagePath]];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
