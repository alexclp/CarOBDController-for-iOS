//
//  CarDocsViewController.m
//  CarOBDController
//
//  Created by Alexandru Clapa on 26.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "CarDocsViewController.h"
#import "DocsDataViewController.h"
#import "CarInfoDatabase.h"

@interface CarDocsViewController ()

@end

@implementation CarDocsViewController

@synthesize tableView;
@synthesize rcaButton;
@synthesize cascoButton;
@synthesize itpButton;
@synthesize vignetteButton;
@synthesize editing;
@synthesize initialDatePicker;
@synthesize expirationTextField;
@synthesize initialDateLabel;
@synthesize expirationDateLabel;
@synthesize contractorName;
@synthesize contractorTextField;
@synthesize contractorTitle;
@synthesize expirationDatePicker;
@synthesize documentData;
@synthesize selectedDocument;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

#pragma mark View Lifecycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	
	self.editing = NO;
	
	NSString *imagePath = [[NSBundle mainBundle] pathForResource:@"Evoque-Background@2x" ofType:@"png"];
	self.view.backgroundColor = [UIColor colorWithPatternImage:[UIImage imageWithContentsOfFile:imagePath]];

}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
