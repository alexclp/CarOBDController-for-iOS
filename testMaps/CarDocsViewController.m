//
//  CarDocsViewController.m
//  CarOBDController
//
//  Created by Alexandru Clapa on 26.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "CarDocsViewController.h"
#import "CarInfoDatabase.h"
#import "SubclassToDoCell.h"
#import "HHPanningTableViewCell.h"
#import "ToDoCustomCell.h"

#define BUTTON_LEFT_MARGIN 10.0
#define BUTTON_SPACING 25.0

@interface CarDocsViewController ()

@property (strong, nonatomic) NSArray *toDoRaw;
@property (strong, nonatomic) NSMutableDictionary *toDosByDates;
@property (strong, nonatomic) NSMutableArray *dates;

@property (strong, nonatomic) NSArray *buttonData;
@property (strong, nonatomic) NSMutableArray *buttons;

- (void)setupSideSwipeView;
-(UIImage*) imageFilledWith:(UIColor*)color using:(UIImage*)startImage;

@end

@implementation CarDocsViewController

@synthesize toDoRaw;
@synthesize toDosByDates;
@synthesize dates;
@synthesize buttonData;
@synthesize buttons;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (void) setupSideSwipeView
{
	// Add the background pattern
//	self.sideSwipeView.backgroundColor = [UIColor colorWithPatternImage: [UIImage imageNamed:@"dotted-pattern.png"]];
	
	// Overlay a shadow image that adds a subtle darker drop shadow around the edges
//	UIImage* shadow = [[UIImage imageNamed:@"inner-shadow.png"] stretchableImageWithLeftCapWidth:0 topCapHeight:0];
//	UIImageView* shadowImageView = [[[UIImageView alloc] initWithFrame:sideSwipeView.frame] autorelease];
//	shadowImageView.alpha = 0.6;
//	shadowImageView.image = shadow;
//	shadowImageView.autoresizingMask = UIViewAutoresizingFlexibleRightMargin | UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleBottomMargin | UIViewAutoresizingFlexibleTopMargin | UIViewAutoresizingFlexibleHeight | UIViewAutoresizingFlexibleWidth;
//	[self.sideSwipeView addSubview:shadowImageView];
	
	self.sideSwipeView.backgroundColor = [UIColor colorWithPatternImage:[UIImage imageNamed:@"Action-To-Do.png"]];
	
	// Iterate through the button data and create a button for each entry
	CGFloat leftEdge = BUTTON_LEFT_MARGIN;
	/*
	for (NSDictionary* buttonInfo in buttonData)
	{
		// Create the button
		UIButton* button = [UIButton buttonWithType:UIButtonTypeCustom];
		
		// Make sure the button ends up in the right place when the cell is resized
		button.autoresizingMask = UIViewAutoresizingFlexibleRightMargin | UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleBottomMargin | UIViewAutoresizingFlexibleTopMargin;
		
		// Get the button image
		UIImage* buttonImage = [UIImage imageNamed:[buttonInfo objectForKey:@"image"]];
		
		// Set the button's frame
		button.frame = CGRectMake(leftEdge, sideSwipeView.center.y - buttonImage.size.height/2.0, buttonImage.size.width, buttonImage.size.height);
		
		// Add the image as the button's background image
		// [button setBackgroundImage:buttonImage forState:UIControlStateNormal];
		UIImage* grayImage = [self imageFilledWith:[UIColor colorWithWhite:0.9 alpha:1.0] using:buttonImage];
		[button setImage:grayImage forState:UIControlStateNormal];
		
		// Add a touch up inside action
		[button addTarget:self action:@selector(touchUpInsideAction:) forControlEvents:UIControlEventTouchUpInside];
		
		// Keep track of the buttons so we know the proper text to display in the touch up inside action
		[buttons addObject:button];
		
		// Add the button to the side swipe view
		[self.sideSwipeView addSubview:button];
		
		// Move the left edge in prepartion for the next button
		leftEdge = leftEdge + buttonImage.size.width + BUTTON_SPACING;
	}
	*/
	for (int i = 0; i < 3; i++) {
		UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
		button.autoresizingMask = UIViewAutoresizingFlexibleRightMargin | UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleBottomMargin | UIViewAutoresizingFlexibleTopMargin;
		button.frame = CGRectMake(leftEdge, sideSwipeView.center.y - 31/2.0, 94, 31);
		
		[button addTarget:self action:@selector(touchUpInsideAction:) forControlEvents:UIControlEventTouchUpInside];
		[self.buttons addObject:button];
		[self.sideSwipeView addSubview:button];
		leftEdge = leftEdge + 94 + BUTTON_SPACING;
	}
}

-(UIImage*) imageFilledWith:(UIColor*)color using:(UIImage*)startImage
{
	// Create the proper sized rect
	CGRect imageRect = CGRectMake(0, 0, CGImageGetWidth(startImage.CGImage), CGImageGetHeight(startImage.CGImage));
	
	// Create a new bitmap context
	CGContextRef context = CGBitmapContextCreate(NULL, imageRect.size.width, imageRect.size.height, 8, 0, CGImageGetColorSpace(startImage.CGImage), kCGImageAlphaPremultipliedLast);
	
	// Use the passed in image as a clipping mask
	CGContextClipToMask(context, imageRect, startImage.CGImage);
	// Set the fill color
	CGContextSetFillColorWithColor(context, color.CGColor);
	// Fill with color
	CGContextFillRect(context, imageRect);
	
	// Generate a new image
	CGImageRef newCGImage = CGBitmapContextCreateImage(context);
	UIImage* newImage = [UIImage imageWithCGImage:newCGImage scale:startImage.scale orientation:startImage.imageOrientation];
	
	// Cleanup
	CGContextRelease(context);
	CGImageRelease(newCGImage);
	
	return newImage;
}

- (NSString *)getNumberOfDaysFromDate:(NSString *)date
{
	NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
	[formatter setDateFormat:@"dd/MM/yyyy"];
	
	NSDate *finalDate = [formatter dateFromString:date];
	NSTimeInterval interval = [finalDate timeIntervalSinceNow];
	
	return [NSString stringWithFormat:@"%d", (int)interval/86400];
}

#pragma mark To Do Delegate

- (void)userDidFinishedAddingDocument
{
	self.toDoRaw = [[NSArray alloc] initWithArray:[[CarInfoDatabase database] getAllToDos]];
	
//	self.sortedToDos = [[NSMutableArray alloc] init];
//	
//	for (NSDictionary *toDo in self.toDoRaw) {
//		NSMutableDictionary *dict = [[NSMutableDictionary alloc] init];
//		[dict setObject:[toDo objectForKey:@"name"] forKey:@"name"];
//		[dict setObject:[self getNumberOfDaysFromDate:[toDo objectForKey:@"expirationDate"]] forKey:@"days"];
//
//	}
	
	self.dates = [[NSMutableArray alloc] init];
	self.toDosByDates = [[NSMutableDictionary alloc] init];
	
	for (NSDictionary *toDo in self.toDoRaw) {
		NSString *days = [self getNumberOfDaysFromDate:[toDo objectForKey:@"expirationDate"]];
		[self.dates addObject:days];
		[self.toDosByDates setObject:[toDo objectForKey:@"name"] forKey:days];
	}
	
	NSSortDescriptor *descriptor = [[NSSortDescriptor alloc] initWithKey:@"self" ascending:YES];
	NSArray *descriptors = [NSArray arrayWithObject: descriptor];
	[descriptor release];
	
	self.dates = (NSMutableArray *)[self.dates sortedArrayUsingDescriptors:descriptors];
	
	[self.tableView reloadData];
}

- (void)userDidPressCancelButton
{
	
}

#pragma mark User Interaction

- (IBAction)backButtonPressed:(UIButton *)button
{
	[self.navigationController popViewControllerAnimated:YES];
}

- (IBAction)addDoc:(UIButton *)button
{
	AddToDoViewController *vc = [[AddToDoViewController alloc] init];
	vc.delegate = self;
	UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:vc];
	
	// You can even set the style of stuff before you show it
//	navigationController.navigationBar.barStyle = UIBarStyleBlackTranslucent;
	
	// And now you want to present the view in a modal fashion
	[self presentModalViewController:navigationController animated:YES];
}

- (IBAction)deleteDoc:(UIButton *)button
{
	
}

#pragma mark UITableView Delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
	[self.tableView deselectRowAtIndexPath:indexPath animated:YES];
	
}

- (NSIndexPath *)tableView:(UITableView *)tableView willSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
	UITableViewCell *cell = [tableView cellForRowAtIndexPath:indexPath];
	
	if ([cell isKindOfClass:[SubclassToDoCell class]]) {
		SubclassToDoCell *panningTableViewCell = (SubclassToDoCell*)cell;
		
		if ([panningTableViewCell isDrawerRevealed]) {
			return nil;
		}
	}
	
	return indexPath;
}

#pragma mark UITableView Data Source

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
	NSInteger rows = self.toDoRaw.count;
	NSLog(@"rows = %d", rows);
	return rows;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
	static NSString *cellIdentifier = @"ToDoCell";
	ToDoCustomCell *cell = [self.tableView dequeueReusableCellWithIdentifier:cellIdentifier];
//	HHPanningTableViewCell *cell = [self.tableView dequeueReusableCellWithIdentifier:cellIdentifier];
	if (cell == nil) {
		cell = (SubclassToDoCell *)[SubclassToDoCell cellFromNibNamed:@"SubclassToDoCell"];
//		cell = [[HHPanningTableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIdentifier];
//		cell = [[ToDoCustomCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIdentifier];
		UIView *drawerView = [[UIView alloc] initWithFrame:cell.frame];
		drawerView.backgroundColor = [UIColor greenColor];
		
//		cell.drawerView = drawerView;
	}
//	cell.delegate = self;
	
//	cell.directionMask = HHPanningTableViewCellDirectionLeft + HHPanningTableViewCellDirectionRight;
	
	cell.supressDeleteButton = ![self gestureRecognizersSupported];
	cell.days.text = [self.dates objectAtIndex:indexPath.row];
	cell.toDoName.text = [self.toDosByDates objectForKey:[self.dates objectAtIndex:indexPath.row]];
	if (cell.days.text.intValue < 10) {
		cell.dot.image = [UIImage imageNamed:@"base@2x.png"];
	} else {
		cell.dot.image = [UIImage imageNamed:@"base_green@2x.png"];
	}

//	cell.textLabel.text = [self.toDosByDates objectForKey:[self.dates objectAtIndex:indexPath.row]];
	
	return cell;
}

#pragma mark User Interaction

- (IBAction) touchUpInsideAction:(UIButton*)button
{
	NSIndexPath* indexPath = [tableView indexPathForCell:sideSwipeCell];
	
	NSUInteger index = [buttons indexOfObject:button];
	NSDictionary* buttonInfo = [buttonData objectAtIndex:index];
	[[[[UIAlertView alloc] initWithTitle:[NSString stringWithFormat: @"%@ on cell %d", [buttonInfo objectForKey:@"title"], indexPath.row]
								 message:nil
								delegate:nil
					   cancelButtonTitle:nil
					   otherButtonTitles:@"OK", nil] autorelease] show];
	
	[self removeSideSwipeView:YES];
}


#pragma mark View Lifecycle

- (void)viewWillAppear:(BOOL)animated
{
	[self.navigationController setNavigationBarHidden:YES animated:YES];
	
	[self userDidFinishedAddingDocument];
	
	[super viewWillAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated
{
	[self.navigationController setNavigationBarHidden:NO animated:YES];
	
	[super viewWillDisappear:animated];
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	
	[self.tableView registerNib:[UINib nibWithNibName:@"SubclassToDoCell"
											   bundle:nil] forCellReuseIdentifier:@"ToDoCell"];
	NSString *imagePath = [[NSBundle mainBundle] pathForResource:@"Evoque-Background@2x" ofType:@"png"];
	self.view.backgroundColor = [UIColor colorWithPatternImage:[UIImage imageWithContentsOfFile:imagePath]];

	
	
	// Setup the title and image for each button within the side swipe view
	self.buttonData = [[NSArray arrayWithObjects:
				   [NSDictionary dictionaryWithObjectsAndKeys:@"Reply", @"title", @"reply.png", @"image", nil],
				   [NSDictionary dictionaryWithObjectsAndKeys:@"Retweet", @"title", @"retweet-outline-button-item.png", @"image", nil],
				   [NSDictionary dictionaryWithObjectsAndKeys:@"Favorite", @"title", @"star-hollow.png", @"image", nil],
				   [NSDictionary dictionaryWithObjectsAndKeys:@"Profile", @"title", @"person.png", @"image", nil],
				   [NSDictionary dictionaryWithObjectsAndKeys:@"Links", @"title", @"paperclip.png", @"image", nil],
				   [NSDictionary dictionaryWithObjectsAndKeys:@"Action", @"title", @"action.png", @"image", nil],
                   nil] retain];
	buttons = [[NSMutableArray alloc] initWithCapacity:buttonData.count];
	
	self.sideSwipeView = [[UIView alloc] initWithFrame:CGRectMake(self.tableView.frame.origin.x/100, self.tableView.frame.origin.y/100, self.tableView.frame.size.width, 50)];
	[self setupSideSwipeView];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
