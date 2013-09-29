//
//  AppDelegate.m
//  testMaps
//
//  Created by Alexandru Clapa on 22.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "AppDelegate.h"
#import "RootViewController.h"
#import "SettingsViewController.h"
#import "IQKeyBoardManager.h"
#import "CustomNavController.h"
#import "CarInfoDatabase.h"
#import "LoadingScreenViewController.h"
#import "TestFlight.h"

#define IS_IPHONE_5 ( fabs( ( double )[ [ UIScreen mainScreen ] bounds ].size.height - ( double )568 ) < DBL_EPSILON )

@implementation AppDelegate

- (void)dealloc
{
	[_window release];
    [super dealloc];
}

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
	[TestFlight setDeviceIdentifier:[[UIDevice currentDevice] uniqueIdentifier]];
	[TestFlight takeOff:@"40a2c7ef-1549-4155-83a0-9a6684cfc05d"];
	
	[IQKeyBoardManager installKeyboardManager];
    self.window = [[[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]] autorelease];
	
	if ([[[UIDevice currentDevice] systemVersion] floatValue] >= 7) {
		
		[application setStatusBarStyle:UIStatusBarStyleLightContent];
		
        self.window.clipsToBounds =YES;
		
        self.window.frame =  CGRectMake(0,20,self.window.frame.size.width,self.window.frame.size.height-20);
    }
	
    // Override point for customization after application launch.
    self.window.backgroundColor = [UIColor whiteColor];
	
	UILocalNotification *aNotification = [launchOptions objectForKey: UIApplicationLaunchOptionsLocalNotificationKey];
	
    if (aNotification) {
        //if we're here, than we have a local notification. Add the code to display it to the user
		[UIApplication sharedApplication].applicationIconBadgeNumber = 0;
		[[UIApplication sharedApplication] cancelLocalNotification:aNotification];
    }

	// Disable screen dimming and eventually locking the screen
	
	[[UIApplication sharedApplication] setIdleTimerDisabled:YES];
	
//	[IQKeyBoardManager installKeyboardManager];
	
	// Checking if it's the first launch of app
	
	if ([[NSUserDefaults standardUserDefaults] boolForKey:@"HasLaunchedOnce"]) {
        // app already launched
		CustomNavController *frontViewController = nil;
		if (IS_IPHONE_5 ) {
			frontViewController = [[CustomNavController alloc] initWithRootViewController:[[RootViewController alloc] initWithNibName:@"RootViewController" bundle:[NSBundle mainBundle]]];
		} else {
			frontViewController = [[CustomNavController alloc] initWithRootViewController:[[RootViewController alloc] initWithNibName:@"RootViewController@3.5" bundle:[NSBundle mainBundle]]];
		}
		self.window.rootViewController = frontViewController;
		[self.window addSubview:frontViewController.view];
	} else {
        [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"HasLaunchedOnce"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        // This is the first launch ever
		
		CustomNavController *navCon = nil;
		
		if (IS_IPHONE_5) {
			LoadingScreenViewController *loading = [[LoadingScreenViewController alloc] initWithNibName:@"LoadingScreenViewController" bundle:nil];
			
//			SettingsViewController *settings = [[SettingsViewController alloc] initWithNibName:@"SettingsViewController" bundle:nil];
//			settings.initialSetup = YES;
			navCon = [[CustomNavController alloc] initWithRootViewController:loading];
//			[settings release];
			[loading release];
		} else {
			LoadingScreenViewController *loading = [[LoadingScreenViewController alloc] initWithNibName:@"LoadingScreenViewController" bundle:nil];
//			SettingsViewController *settings = [[SettingsViewController alloc] initWithNibName:@"SettingsViewController@3.5" bundle:nil];
//			settings.initialSetup = YES;
			navCon = [[CustomNavController alloc] initWithRootViewController:loading];
//			[settings release];
			[loading release];
		}
		self.window.rootViewController = navCon;
		[self.window addSubview:navCon.view];
    }
	
    [self.window makeKeyAndVisible];
	
    return YES;
}

- (void)applicationWillResignActive:(UIApplication *)application
{
	// Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
	// Use this method to pause ongoing tasks, disable timers, and throttle down OpenGL ES frame rates. Games should use this method to pause the game.
}

- (void)applicationDidEnterBackground:(UIApplication *)application
{
	// Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later. 
	// If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
}

- (void)applicationWillEnterForeground:(UIApplication *)application
{
	// Called as part of the transition from the background to the inactive state; here you can undo many of the changes made on entering the background.
}

- (void)applicationDidBecomeActive:(UIApplication *)application
{
	// Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
	
	NSArray *paths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
	NSString *documentsDirectory = [paths objectAtIndex:0];
	
	NSString *pathFile = [documentsDirectory stringByAppendingPathComponent:@"connectionstatus.txt"];
	NSString *status = [NSString stringWithContentsOfFile:pathFile encoding:NSUTF8StringEncoding error:nil];
	
	if ([status isEqualToString:@"YES"]) {
		[[NSNotificationCenter defaultCenter] postNotificationName:@"StartScan" object:nil];
	}
}

- (void)applicationWillTerminate:(UIApplication *)application
{
	// Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
}

- (void)application:(UIApplication *)application didReceiveLocalNotification:(UILocalNotification *)notification
{
	//if we're here, than we have a local notification. Add the code to display it to the user
	[UIApplication sharedApplication].applicationIconBadgeNumber = 0;
	[[UIApplication sharedApplication] cancelLocalNotification:notification];
}

@end
