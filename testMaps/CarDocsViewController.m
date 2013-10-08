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
#import "ToDoCustomCell.h"
#import "AddToDoViewController.h"

#define BUTTON_LEFT_MARGIN 10.0
#define BUTTON_SPACING 25.0
#define NSLog(__FORMAT__, ...) TFLog((@"%s [Line %d] " __FORMAT__), __PRETTY_FUNCTION__, __LINE__, ##__VA_ARGS__)
#define IS_IPHONE_5 ( fabs( ( double )[ [ UIScreen mainScreen ] bounds ].size.height - ( double )568 ) < DBL_EPSILON )

@interface CarDocsViewController ()

@property (retain, nonatomic) NSArray *toDoRaw;
@property (retain, nonatomic) NSMutableDictionary *toDosByDates;
@property (retain, nonatomic) NSMutableDictionary *toDosByTitles;
@property (retain, nonatomic) NSMutableArray *dates;
@property (retain, nonatomic) NSMutableArray *sortedToDos;
@property (retain, nonatomic) NSMutableArray *titles;

@property (retain, nonatomic) NSArray *buttonData;
@property (retain, nonatomic) NSMutableArray *buttons;

- (void)setupSideSwipeView;

@end

@implementation CarDocsViewController

@synthesize toDoRaw;
@synthesize toDosByDates;
@synthesize dates;
@synthesize buttonData;
@synthesize buttons;
@synthesize toDosByTitles;
@synthesize sortedToDos;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (NSString *)getStringFromDate:(NSDate *)date withFormat:(NSString *)format
{
	NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
	[formatter setDateFormat:format];
	
	NSString *result = [formatter stringFromDate:date];
	[formatter release];
	
	return result;
}

- (NSDate *)getDateFromString:(NSString *)string withFormat:(NSString *)format
{
	NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
	[formatter setDateFormat:format];
	
	NSDate *result = [formatter dateFromString:string];
	[formatter release];
	
	return result;
}


- (void)setupSideSwipeView
{
	self.sideSwipeView.backgroundColor = [UIColor colorWithPatternImage:[UIImage imageNamed:@"Action-To-Do.png"]];

	CGFloat leftEdge = BUTTON_LEFT_MARGIN;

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

- (NSString *)getNumberOfDaysFromDate:(NSString *)date
{
	NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
	[formatter setDateFormat:@"dd/MM/yyyy"];
	
	NSDate *finalDate = [formatter dateFromString:date];
	NSTimeInterval interval = [finalDate timeIntervalSinceNow];
	
	[formatter release];
	
	return [NSString stringWithFormat:@"%d", (int)interval/86400];
}

- (void)sortToDos
{
	NSString *title = nil;
	[self.sortedToDos removeAllObjects];
	
	NSMutableDictionary *temp = [NSMutableDictionary dictionaryWithDictionary:self.toDosByTitles];
	
	for (NSString *days in self.dates) {
		if (title) {
			[self.toDosByTitles removeObjectForKey:title];
		}
		for (NSString *key in self.toDosByTitles) {
			NSDictionary *value = [self.toDosByTitles objectForKey:key];
			if ([[value objectForKey:@"days"] isEqualToString:days]) {
				[self.sortedToDos addObject:[value objectForKey:@"name"]];
				title = key;
				break;
			}
		}
	}
	
	self.toDosByTitles = temp;
	NSLog(@"sorted 2 = %@", self.sortedToDos);
	NSLog(@"days = %@", self.dates);
}

- (void)getDataFromDatabase
{
	self.toDoRaw = [[NSArray alloc] initWithArray:[[CarInfoDatabase database] getAllToDos]];
	
	self.dates = [[NSMutableArray alloc] init];
	self.toDosByDates = [[NSMutableDictionary alloc] init];
	self.toDosByTitles = [[NSMutableDictionary alloc] init];
	self.titles = [[NSMutableArray alloc] init];
	self.sortedToDos = [[NSMutableArray alloc] init];
	
	for (NSDictionary *toDo in self.toDoRaw) {
		NSString *days = [self getNumberOfDaysFromDate:[toDo objectForKey:@"expirationDate"]];
		NSString *expirationDate = [toDo objectForKey:@"expirationDate"];
		NSString *title = [toDo objectForKey:@"name"];
		NSString *description = [toDo objectForKey:@"description"];
		NSString *rowID = [toDo objectForKey:@"rowID"];
		
		[self.titles addObject:title];
		[self.dates addObject:days];
		[self.toDosByDates setObject:title forKey:days];
		[self.toDosByTitles setObject:@{@"description": description, @"date": expirationDate, @"name": title, @"rowID": rowID, @"days": days} forKey:title];
	}
	
	NSMutableArray *tempArray = [NSMutableArray array];
	for (NSString *day in self.dates) {
		[tempArray addObject:[NSNumber numberWithDouble:day.doubleValue]];
	}

	NSSortDescriptor *lowestToHighest = [NSSortDescriptor sortDescriptorWithKey:@"self" ascending:YES];
	tempArray = (NSMutableArray *)[tempArray sortedArrayUsingDescriptors:[NSArray arrayWithObject:lowestToHighest]];
	
	[self.dates removeAllObjects];
	for (NSNumber *days in tempArray) {
		[self.dates addObject:[NSString stringWithFormat:@"%@", days]];
	}
	
	[self sortToDos];
}

- (void)snoozeToDo:(NSDictionary *)toDo
{
	NSMutableDictionary *dictionary = [[NSMutableDictionary alloc] init];
	
	NSDate *date = [self getDateFromString:[toDo objectForKey:@"date"] withFormat:@"dd/MM/yyyy"];
	NSDateComponents *dateComponents = [[NSDateComponents alloc] init];
	[dateComponents setDay:1];
	NSDate *newDate = [[NSCalendar currentCalendar] dateByAddingComponents:dateComponents toDate:date options:0];
	[dateComponents release];
	
	[dictionary setObject:[self getStringFromDate:newDate withFormat:@"dd/MM/yyyy"] forKey:@"expirationDate"];
	[dictionary setObject:[self getStringFromDate:[NSDate date] withFormat:@"dd/MM/yyyy"] forKey:@"initialDate"];
	[dictionary setObject:[toDo objectForKey:@"name"] forKey:@"name"];
	[dictionary setObject:[toDo objectForKey:@"description"] forKey:@"description"];
	[dictionary setObject:[toDo objectForKey:@"rowID"] forKey:@"rowID"];
	
	[[CarInfoDatabase database] updateToDoWithInfo:dictionary];
	[dictionary release];
}

- (void)cancelNotificationFromIndexPath:(NSIndexPath *)indexPath
{
	NSString *notificationTitle = [self.toDosByDates objectForKey:[self.dates objectAtIndex:indexPath.row]];
	NSArray *arrayOfNotifications = [[UIApplication sharedApplication] scheduledLocalNotifications];
	
	for (UILocalNotification *notification in arrayOfNotifications) {
		if ([notification.alertAction isEqualToString:notificationTitle]) {
			[[UIApplication sharedApplication] cancelLocalNotification:notification];
			return;
		}
	}
}

#pragma mark To Do Delegate

- (void)userDidFinishedAddingDocument
{
	[self getDataFromDatabase];
	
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
	AddToDoViewController *vc = nil;
	
	if (IS_IPHONE_5) {
		vc = [[AddToDoViewController alloc] initWithNibName:@"AddToDoViewController" bundle:nil];
	} else {
		vc = [[AddToDoViewController alloc] initWithNibName:@"AddToDoViewController@3.5" bundle:nil];
	}
	
	vc.delegate = self;
	
	[self.navigationController pushViewController:vc animated:YES];
	[vc release];
}

#pragma mark UITableView Delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
	[self.tableView deselectRowAtIndexPath:indexPath animated:YES];	
}

- (NSIndexPath *)tableView:(UITableView *)tableView willSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
	UITableViewCell *cell = [self.tableView cellForRowAtIndexPath:indexPath];
	
	if ([cell isKindOfClass:[SubclassToDoCell class]]) {
		SubclassToDoCell *panningTableViewCell = (SubclassToDoCell *)cell;
		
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
	return rows;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
	static NSString *cellIdentifier = @"ToDoCell";
	ToDoCustomCell *cell = [self.tableView dequeueReusableCellWithIdentifier:cellIdentifier];
	if (cell == nil) {
		cell = (SubclassToDoCell *)[SubclassToDoCell cellFromNibNamed:@"SubclassToDoCell"];
	}
	
	cell.supressDeleteButton = ![self gestureRecognizersSupported];
	cell.days.text = [self.dates objectAtIndex:indexPath.row];
//	cell.toDoName.text = [self.toDosByDates objectForKey:[self.dates objectAtIndex:indexPath.row]];
	cell.toDoName.text = [self.sortedToDos objectAtIndex:indexPath.row];
	if (cell.days.text.intValue < 10) {
		cell.dot.image = [UIImage imageNamed:@"base@2x.png"];
	} else {
		cell.dot.image = [UIImage imageNamed:@"base_green@2x.png"];
	}
	
	return cell;
}

#pragma mark User Interaction

- (IBAction)touchUpInsideAction:(UIButton *)button
{	
	NSUInteger index = [self.buttons indexOfObject:button];
	NSIndexPath *indexPath = [tableView indexPathForCell:sideSwipeCell];
	
	AddToDoViewController *vc = nil;
	
	if (index == 0) {
		if (IS_IPHONE_5) {
			vc = [[AddToDoViewController alloc] initWithNibName:@"AddToDoViewController" bundle:nil];
		} else {
			vc = [[AddToDoViewController alloc] initWithNibName:@"AddToDoViewController@3.5" bundle:nil];
		}
 		vc.formData = [[NSMutableDictionary alloc] initWithDictionary:[self.toDosByTitles objectForKey:[self.sortedToDos objectAtIndex:indexPath.row]]];
		[self.navigationController pushViewController:vc animated:YES];
		[vc release];
	} else if (index == 1) {
		[self snoozeToDo:[self.toDosByTitles objectForKey:[self.sortedToDos objectAtIndex:indexPath.row]]];
		[self getDataFromDatabase];
		[self.tableView reloadData];
	} else {
		[self cancelNotificationFromIndexPath:indexPath];
		[[CarInfoDatabase database] deleteToDoWithData:[self.toDosByTitles objectForKey:[self.sortedToDos objectAtIndex:indexPath.row]]];
		[self getDataFromDatabase];
		[self.tableView reloadData];
	}
	
	[self removeSideSwipeView:YES];
}

#pragma mark View Lifecycle

- (UIStatusBarStyle)preferredStatusBarStyle
{
	return UIStatusBarStyleLightContent;
}

- (void)viewWillAppear:(BOOL)animated
{
	[self.navigationController setNavigationBarHidden:YES animated:YES];
	
	[self userDidFinishedAddingDocument];
	
	[super viewWillAppear:animated];
}

- (void)viewWillDisappear:(BOOL)animated
{	
	[super viewWillDisappear:animated];
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	
	NSString *imagePath = [[NSBundle mainBundle] pathForResource:@"Evoque-Background@2x" ofType:@"png"];
	self.view.backgroundColor = [UIColor colorWithPatternImage:[UIImage imageWithContentsOfFile:imagePath]];

	[self getDataFromDatabase];
	
	self.buttons = [[NSMutableArray alloc] initWithCapacity:4];
	
	self.sideSwipeView = [[UIView alloc] initWithFrame:CGRectMake(self.tableView.frame.origin.x/100, self.tableView.frame.origin.y/100, self.tableView.frame.size.width, 50)];
	[self setupSideSwipeView];
}

- (void)viewDidUnload
{
	[self.sortedToDos release], self.sortedToDos = nil;
	[self.titles release], self.titles = nil;
//	[self.dates release], self.dates = nil;
//	[self.tableView release], self.tableView = nil;
	[self.toDoRaw release], self.toDoRaw = nil;
	[self.toDosByDates release], self.toDosByDates = nil;
//	[self.toDosByTitles release], self.toDosByTitles = nil;
	[self.buttonData release], self.buttonData = nil;
	[self.buttons release], self.buttons = nil;
	
	[super viewDidUnload];
}

- (void)dealloc
{
	[self.sortedToDos release], self.sortedToDos = nil;
	[self.titles release], self.titles = nil;
//	[self.dates release], self.dates = nil;
//	[self.tableView release], self.tableView = nil;
	[self.toDoRaw release], self.toDoRaw = nil;
	[self.toDosByDates release], self.toDosByDates = nil;
//	[self.toDosByTitles release], self.toDosByTitles = nil;
	[self.buttonData release], self.buttonData = nil;
	[self.buttons release], self.buttons = nil;
	
	[super dealloc];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
