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

#pragma mark UITableView Data Source

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
	NSInteger rows = self.toDoRaw.count;
	return rows;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
	static NSString *cellIdentifier = @"ToDoCell";
	SubclassToDoCell *cell = [self.tableView dequeueReusableCellWithIdentifier:cellIdentifier];
	if (cell == nil) {
		cell = (SubclassToDoCell *)[SubclassToDoCell cellFromNibNamed:@"SubclassToDoCell"];
	}
	
	NSDictionary *current = [self.toDoRaw objectAtIndex:indexPath.row];
	
	cell.toDoName.text = [current objectForKey:@"name"];
	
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
