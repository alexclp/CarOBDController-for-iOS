//
//  LoadingScreenViewController.m
//  RAX
//
//  Created by Alexandru Clapa on 16.09.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "LoadingScreenViewController.h"
#import "SVProgressHUD.h"
#import "SettingsViewController.h"
#import "CarInfoDatabase.h"
#import "RootViewController.h"
#import "IQKeyBoardManager.h"

#define NSLog(__FORMAT__, ...) TFLog((@"%s [Line %d] " __FORMAT__), __PRETTY_FUNCTION__, __LINE__, ##__VA_ARGS__)

#define IS_IPHONE_5 ( fabs( ( double )[ [ UIScreen mainScreen ] bounds ].size.height - ( double )568 ) < DBL_EPSILON )

@interface LoadingScreenViewController ()

@property (assign, nonatomic) BOOL finishedCreatingDatabase;
@property (assign, nonatomic) BOOL finishedCreatingKeyboardTools;

@end

@implementation LoadingScreenViewController

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (void)databaseCreated
{
	self.finishedCreatingDatabase = YES;
	[self pushSettings];
}

- (void)keyboardToolsCreated
{
	self.finishedCreatingKeyboardTools = YES;
	[self pushSettings];
}

- (void)pushSettings
{
//	if (self.finishedCreatingKeyboardTools && self.finishedCreatingDatabase) {
		[SVProgressHUD dismiss];
		
		if (IS_IPHONE_5) {
			SettingsViewController *settings = [[SettingsViewController alloc] initWithNibName:@"SettingsViewController" bundle:nil];
			settings.initialSetup = YES;
			[self.navigationController pushViewController:settings animated:NO];
			[settings release];
		} else {
			SettingsViewController *settings = [[SettingsViewController alloc] initWithNibName:@"SettingsViewController@3.5" bundle:nil];
			settings.initialSetup = YES;
			[self.navigationController pushViewController:settings animated:NO];
			[settings release];
		}
//	}
}

- (void)checkForDatabase
{
	[[CarInfoDatabase database] checkIfDatabaseExists];
}

- (UIStatusBarStyle)preferredStatusBarStyle
{
	return UIStatusBarStyleLightContent;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	NSString *imagePath = [[NSBundle mainBundle] pathForResource:@"Evoque-Background@2x" ofType:@"png"];
	self.view.backgroundColor = [UIColor colorWithPatternImage:[UIImage imageWithContentsOfFile:imagePath]];
	
	[[NSNotificationCenter defaultCenter] postNotificationName:@"StopScan" object:nil];
	
	[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(databaseCreated) name:@"DatabaseWasCreated" object:nil];
	[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardToolsCreated) name:@"KeyboardInstalled" object:nil];
	[self.navigationController setNavigationBarHidden:YES];
	
	[self performSelectorInBackground:@selector(checkForDatabase) withObject:nil];
}

- (void)viewDidAppear:(BOOL)animated
{
	[SVProgressHUD showWithStatus:@"Creating database. Please don't close the app."];
	
	[super viewDidAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated
{
	[SVProgressHUD dismiss];
	
	[super viewWillDisappear:animated];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
