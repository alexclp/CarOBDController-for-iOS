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
#import "JASidePanelController.h"
#import "LeftViewController.h"

@implementation AppDelegate

@synthesize viewController;

- (void)dealloc
{
	[self.viewController release];
	[_window release];
    [super dealloc];
}

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions
{
    self.window = [[[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]] autorelease];
    // Override point for customization after application launch.
    self.window.backgroundColor = [UIColor whiteColor];
	
	// Disable screen dimming and eventually locking the screen
	
	[[UIApplication sharedApplication] setIdleTimerDisabled:YES];
	
	// Checking if it's the first launch of app
	
	if ([[NSUserDefaults standardUserDefaults] boolForKey:@"HasLaunchedOnce"]) {
        // app already launched
		RootViewController *rvc = [[RootViewController alloc] init];
		UINavigationController *navcon = [[UINavigationController alloc] initWithRootViewController:rvc];
		[rvc release];
//		self.window.rootViewController = navcon;
//		[self.window addSubview:navcon.view];
		self.viewController = [[JASidePanelController alloc] init];
		self.viewController.shouldDelegateAutorotateToVisiblePanel = NO;
		
		self.viewController.leftPanel = [[LeftViewController alloc] init];
		self.viewController.centerPanel = navcon;
		self.viewController.rightPanel = nil;
		
		self.window.rootViewController = self.viewController;
    } else {
        [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"HasLaunchedOnce"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        // This is the first launch ever
		SettingsViewController *settings = [[SettingsViewController alloc] init];
		settings.initialSetup = YES;
		UINavigationController *navCon = [[UINavigationController alloc] initWithRootViewController:settings];
		[settings release];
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
}

- (void)applicationWillTerminate:(UIApplication *)application
{
	// Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
}

@end
