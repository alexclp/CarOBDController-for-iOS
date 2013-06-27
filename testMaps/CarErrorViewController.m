//
//  CarErrorViewController.m
//  CarOBDController
//
//  Created by Alexandru Clapa on 27.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "CarErrorViewController.h"
#import "CarInfoDatabase.h"

@interface CarErrorViewController ()

@end

@implementation CarErrorViewController

@synthesize errorCodeLabel;
@synthesize errorDescriptionText;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (void)getErrorInfo
{
	
}

#pragma mark User Interaction

- (IBAction)turnOffEngineLight:(UIButton *)button
{
	
}

- (IBAction)sendError:(UIButton *)button
{
	
}

#pragma mark View Lifecycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	self.title = @"Error";
	[self getErrorInfo];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
