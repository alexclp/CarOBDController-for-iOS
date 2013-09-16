//
//  CarErrorViewController.m
//  CarOBDController
//
//  Created by Alexandru Clapa on 27.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "CarErrorViewController.h"
#import "CarInfoDatabase.h"
#import "FLECUSensor.h"
#import "FLLogging.h"
#import "CarInfoDatabase.h"
#import "Car.h"

@interface CarErrorViewController ()

@property (retain, nonatomic) Car *currentCar;

@end

@implementation CarErrorViewController

@synthesize errorCode;
@synthesize errorDescrption;
@synthesize keyboardControls;
@synthesize currentCar;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

#pragma mark UITextField and BSKeyboard methods

- (void)keyboardControlsDonePressed:(BSKeyboardControls *)keyboardControls
{
    [self.keyboardControls.activeField resignFirstResponder];
}

- (void)textFieldDidBeginEditing:(UITextField *)textField
{
    [self.keyboardControls setActiveField:textField];
}

- (void)textFieldDidEndEditing:(UITextField *)textField
{
	self.errorDescrption.text = [[CarInfoDatabase database] getErrorInfo:self.errorCode.text];
}

#pragma mark FLScanTool Delegate

- (void)scanDidStart:(FLScanTool*)scanTool
{
	
}

- (void)scanDidPause:(FLScanTool*)scanTool
{
	
}

- (void)scanDidCancel:(FLScanTool*)scanTool
{
	
}

- (void)scanToolDidConnect:(FLScanTool*)scanTool
{
	
}

- (void)scanToolDidDisconnect:(FLScanTool*)scanTool
{
	
}


- (void)scanToolWillSleep:(FLScanTool*)scanTool
{
	
}

- (void)scanToolDidFailToInitialize:(FLScanTool*)scanTool
{
	
}


- (void)scanToolDidInitialize:(FLScanTool*)scanTool
{
	[self.scanTool setSensorScanTargets:[NSArray arrayWithObjects:
										 [NSNumber numberWithInt:0x02],
										 nil]];
}


- (void)scanTool:(FLScanTool*)scanTool didSendCommand:(FLScanToolCommand*)command
{
	
}


- (void)scanTool:(FLScanTool*)scanTool didReceiveResponse:(NSArray*)responses
{
	FLECUSensor *sensor	=	nil;
	
	for (FLScanToolResponse* response in responses) {
		
		[response setMode:9];
		sensor	= [FLECUSensor sensorForPID:response.pid];
		[sensor setCurrentResponse:response];
		NSLog(@"connected");
		NSLog(@"responsedata = %@", [response data]);
		
		if (response.pid == 0x02) {
			NSLog(@"entered if");
			NSLog(@"datacodes = %@", [response data]);
			NSString *string = [[NSString alloc] initWithData:[response data] encoding:NSUTF8StringEncoding];
			NSLog(@"string = %@", string);
			
		}
		else if(response.pid == 0x0D) {
			
		}
	}
	
	
	
}

- (void)scanTool:(FLScanTool*)scanTool didReceiveVoltage:(NSString*)voltage
{
	
}

- (void)scanTool:(FLScanTool*)scanTool didTimeoutOnCommand:(FLScanToolCommand*)command
{
	
}

- (void)scanTool:(FLScanTool*)scanTool didReceiveError:(NSError*)error
{
	
}

#pragma mark Car Connection

- (void)startScan
{
	self.scanTool = [FLScanTool scanToolForDeviceType:kScanToolDeviceTypeELM327];
	self.scanTool.useLocation = YES;
	self.scanTool.delegate = self;
	
	if (self.scanTool.isWifiScanTool) {
		self.scanTool.host = @"192.168.0.10";
		self.scanTool.port = 35000;
	}
	[self.scanTool startScan];
	
}

- (void)stopScan
{
	if (self.scanTool.isWifiScanTool) {
		[self.scanTool cancelScan];
	}
	self.scanTool.sensorScanTargets = nil;
	self.scanTool.delegate = nil;
}


#pragma mark User Interaction

- (IBAction)callMechanic:(UIButton *)button
{
	self.currentCar = [[Car alloc] init];
	self.currentCar = [[CarInfoDatabase database] getCurrentCar];
	
	NSString *phoneNumber = self.currentCar.mechanicNumber;
    NSString *number = [NSString stringWithFormat:@"%@",phoneNumber];
    NSURL *callUrl = [NSURL URLWithString:[NSString stringWithFormat:@"tel:%@",number]];

	NSString *phoneRegex = @"[235689][0-9]{6}([0-9]{3})?";
	NSPredicate *test = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", phoneRegex];
	BOOL matches = [test evaluateWithObject:phoneNumber];
	
	if (!matches) {
		UIAlertView *alert = [[UIAlertView alloc] initWithTitle:@"Alert" message:@"The phone number you entered in settings is not valid" delegate:self cancelButtonTitle:@"OK" otherButtonTitles:nil];
		[alert show];
		[alert release];
		return;
	}
	
	//check  Call Function available only in iphone
	if([[UIApplication sharedApplication] canOpenURL:callUrl]) {
        [[UIApplication sharedApplication] openURL:callUrl];
    } else {
        UIAlertView *alert = [[UIAlertView alloc] initWithTitle:@"ALERT" message:@"This function is only available on the iPhone"  delegate:nil cancelButtonTitle:@"OK" otherButtonTitles:nil];
		[alert show];
		[alert release];
	}
}

- (IBAction)backButtonPressed:(UIButton *)button
{
	[self.navigationController popViewControllerAnimated:YES];
}

#pragma mark View Lifecycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	self.title = @"Error";
	NSString *error = @"P0001";
	NSLog(@"description = %@", [[CarInfoDatabase database] getErrorInfo:error]);
//	[self.scanTool getTroubleCodes];
	
	self.errorCode.text = error;
	self.errorDescrption.text = [[CarInfoDatabase database] getErrorInfo:self.errorCode.text];
	
	NSString *imagePath = [[NSBundle mainBundle] pathForResource:@"Evoque-Background-Blur@2x" ofType:@"png"];
	self.view.backgroundColor = [UIColor colorWithPatternImage:[UIImage imageWithContentsOfFile:imagePath]];
	
	NSArray *textFields = [NSArray arrayWithObject:self.errorCode];
	
	[self setKeyboardControls:[[BSKeyboardControls alloc] initWithFields:textFields]];
	[self.keyboardControls setDelegate:self];
}

- (void)viewDidAppear:(BOOL)animated
{
	[self.navigationController setNavigationBarHidden:YES];
//	[self startScan];
	[super viewDidAppear:animated];
}

- (void)viewDidDisappear:(BOOL)animated
{
	[self.navigationController setNavigationBarHidden:NO];
//	[self stopScan];
	[super viewDidDisappear:animated];
}

- (void)viewDidUnload
{
	[self.scanTool release], self.scanTool = nil;
	[self.keyboardControls release], self.keyboardControls = nil;
	[self.errorCode release], self.errorCode = nil;
	[self.errorDescrption release], self.errorDescrption = nil;
	[self.currentCar release], self.currentCar = nil;
	
	[super viewDidUnload];
}

- (void)dealloc
{
	[self.scanTool release], self.scanTool = nil;
	[self.keyboardControls release], self.keyboardControls = nil;
	[self.errorCode release], self.errorCode = nil;
	[self.errorDescrption release], self.errorDescrption = nil;
	[self.currentCar release], self.currentCar = nil;
	
	[super dealloc];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
