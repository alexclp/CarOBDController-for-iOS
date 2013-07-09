//
//  FavoriteContactsViewController.m
//  CarOBDController
//
//  Created by Alexandru Clapa on 09.07.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "FavoriteContactsViewController.h"
#import "ContactsViewController.h"
#import "CarInfoDatabase.h"

@interface FavoriteContactsViewController ()

@end

@implementation FavoriteContactsViewController

@synthesize tableView;
@synthesize contactList;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (IBAction)reloadData:(UIButton *)sender;
{
//	NSLog(@"got here");
	[self getFavoriteContacts];
	[self.tableView reloadData];
}

- (void)getFavoriteContacts
{
	NSMutableArray *arrayToAdd = [[[NSMutableArray alloc] init] autorelease];
	NSArray *array = [[NSArray alloc] initWithArray:[[CarInfoDatabase database] getContacts]];
	for (NSDictionary *dictionary in array) {
//		NSLog(@"dict = %@", dictionary);
		[arrayToAdd addObject:[dictionary objectForKey:@"name"]];
	}
	self.contactList = [[NSArray alloc] initWithArray:arrayToAdd.copy];
//	NSLog(@"contact list = %@", self.contactList);
	[self.tableView reloadData];
}

- (void)pushContactList
{
	ContactsViewController *vc = [[ContactsViewController alloc] init];
	UINavigationController *navCon = [[UINavigationController alloc] initWithRootViewController:vc];
	[vc release];
	[self presentModalViewController:navCon animated:YES];
	[navCon release];
}

#pragma mark UITableView Delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
	[self.tableView deselectRowAtIndexPath:indexPath animated:YES];
}

#pragma mark UITableView Data Source

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
	NSInteger rows = self.contactList.count;
	return rows;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
	UITableViewCell *cell = nil;
	static NSString *identifier = @"cell";
	
	cell = [self.tableView dequeueReusableCellWithIdentifier:identifier];
	if (cell == nil) {
		cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:identifier];
	}
	
	cell.textLabel.text = [self.contactList objectAtIndex:indexPath.row];
	
	return cell;
}

#pragma mark View Lifecycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	self.title = @"Favorites";
	UIBarButtonItem *plusButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd target:self action:@selector(pushContactList)];
	self.navigationItem.rightBarButtonItem = plusButton;
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
