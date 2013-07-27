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

@interface CarDocsViewController ()

@property (strong, nonatomic) NSArray *toDoRaw;

@end

@implementation CarDocsViewController

@synthesize toDoRaw;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}


#pragma mark To Do Delegate

- (void)userDidFinishedAddingDocument
{
	self.toDoRaw = [[NSArray alloc] initWithArray:[[CarInfoDatabase database] getAllToDos]];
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

#pragma mark UITableView Data Source

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
	NSInteger rows = 5;
	return rows;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
	/*
	
	 static NSString *CellIdentifier = @"SessionCell";
	 SubclassSessionCell *cell = [self.tableView dequeueReusableCellWithIdentifier:CellIdentifier];
	 if (cell == nil) {
	 cell = (SubclassSessionCell *)[SubclassSessionCell cellFromNibNamed:@"SubclassSessionCell"];
	 }
	 
	 int accelerations;
	 
	 cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
	 cell.averageSpeed.text = [NSString stringWithFormat:@"%d km/h", [[self.averageSpeeds objectAtIndex:indexPath.row] intValue]];
	 cell.distance.text = [NSString stringWithFormat:@"%d m", [[self.distancesArray objectAtIndex:indexPath.row] intValue]];
	 if (self.numberOfSessions - indexPath.row - 1 < self.accelerationsArray.count) {
	 cell.numberOfAccelerations.text = [NSString stringWithFormat:@"%@", [self.accelerationsArray objectAtIndex:self.numberOfSessions - indexPath.row - 1]];
	 accelerations = cell.numberOfAccelerations.text.intValue;
	 } else {
	 accelerations = 0;
	 }
	 if (accelerations) {
	 cell.warningDot.image = [UIImage imageNamed:@"reddot.jpg"];
	 } else {
	 cell.warningDot.image = [UIImage imageNamed:@"greendot.png"];
	 }
	 
	 return cell;
	 
	*/
	
	static NSString *cellIdentifier = @"ToDoCell";
	SubclassToDoCell *cell = [self.tableView dequeueReusableCellWithIdentifier:cellIdentifier];
	if (cell == nil) {
		cell = (SubclassToDoCell *)[SubclassToDoCell cellFromNibNamed:@"SubclassToDoCell"];
	}
	
	cell.toDoName.text = @"testing";
	cell.days.text = @"10";
	cell.dot.image = [UIImage imageNamed:@"base_green@2x.png"];
	
	return cell;
}

#pragma mark View Lifecycle

- (void)viewWillAppear:(BOOL)animated
{
	[self.navigationController setNavigationBarHidden:YES animated:YES];
	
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
	
	NSString *imagePath = [[NSBundle mainBundle] pathForResource:@"Evoque-Background@2x" ofType:@"png"];
	self.view.backgroundColor = [UIColor colorWithPatternImage:[UIImage imageWithContentsOfFile:imagePath]];

}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
