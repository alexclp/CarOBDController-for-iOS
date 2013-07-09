//
//  ContactsViewController.m
//  CarOBDController
//
//  Created by Alexandru Clapa on 09.07.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "ContactsViewController.h"
#import "CarInfoDatabase.h"
#import "FavoriteContactsViewController.h"

@interface ContactsViewController ()

@end

@implementation ContactsViewController

@synthesize tableView;
@synthesize allContacts;
@synthesize contactList;
@synthesize contactsToAdd;
@synthesize selectedContacts;
@synthesize fvc;

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Custom initialization
    }
    return self;
}

- (void)dismiss
{
//	[self.fvc reloadAllData];
	[self dismissModalViewControllerAnimated:YES];
}

- (void)getContacts
{
	self.allContacts = [[NSMutableDictionary alloc] init];
	ABAddressBookRef addressBook = ABAddressBookCreate();
	
	CFArrayRef allPeople = ABAddressBookCopyArrayOfAllPeople(addressBook);
	CFIndex nPeople = ABAddressBookGetPersonCount(addressBook);
	
	for (int i = 0 ;i < nPeople; i++) {
        ABRecordRef ref = CFArrayGetValueAtIndex(allPeople,i);
		
        //For username and surname
        ABMultiValueRef phones =(NSString*)ABRecordCopyValue(ref, kABPersonPhoneProperty);
        CFStringRef firstName, lastName;
        firstName = ABRecordCopyValue(ref, kABPersonFirstNameProperty);
        lastName  = ABRecordCopyValue(ref, kABPersonLastNameProperty);
		
		NSString *fullName;
		
		if (!lastName) {
			fullName = [NSString stringWithFormat:@"%@", firstName];
		} else {
			fullName = [NSString stringWithFormat:@"%@ %@", firstName, lastName];
		}
		
        //For Phone number
        NSString *mobileLabel;
        for(CFIndex i = 0; i < ABMultiValueGetCount(phones); i++) {
            mobileLabel = (NSString*)ABMultiValueCopyLabelAtIndex(phones, i);
            if([mobileLabel isEqualToString:(NSString *)kABPersonPhoneMobileLabel])
            {
                [self.allContacts setObject:(NSString*)ABMultiValueCopyValueAtIndex(phones, i) forKey:fullName];
            }
            else if ([mobileLabel isEqualToString:(NSString*)kABPersonPhoneIPhoneLabel])
            {
                [self.allContacts setObject:(NSString*)ABMultiValueCopyValueAtIndex(phones, i) forKey:fullName];
                break ;
            }
		}
	}
	self.contactList = [[NSArray alloc] initWithArray:[[self.allContacts allKeys] sortedArrayUsingSelector:@selector(localizedCompare:)]];
}

- (void)getAccess
{
	ABAddressBookRef addressBookRef = ABAddressBookCreateWithOptions(NULL, NULL);
	
	if (ABAddressBookGetAuthorizationStatus() == kABAuthorizationStatusNotDetermined) {
		ABAddressBookRequestAccessWithCompletion(addressBookRef, ^(bool granted, CFErrorRef error) {
			//			First time access has been granted
		});
	} else if (ABAddressBookGetAuthorizationStatus() == kABAuthorizationStatusAuthorized) {
		//		User has previously granted access
		[self getContacts];
	} else {
		//		User has previously denied access
	}
}

#pragma mark UITableView Delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
	UITableViewCell *cell = [self.tableView cellForRowAtIndexPath:indexPath];
	
    if (cell.accessoryType == UITableViewCellAccessoryCheckmark) {
        cell.accessoryType = UITableViewCellAccessoryNone;
		[self.contactsToAdd removeObject:[self.contactList objectAtIndex:indexPath.row]];
		[self.selectedContacts removeObject:[self.contactList objectAtIndex:indexPath.row]];
    } else {
        cell.accessoryType = UITableViewCellAccessoryCheckmark;
		[self.contactsToAdd addObject:[self.contactList objectAtIndex:indexPath.row]];
		[self.selectedContacts addObject:[self.contactList objectAtIndex:indexPath.row]];
    }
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
	
	cell.selectionStyle = UITableViewCellSelectionStyleGray;
	cell.textLabel.text = [self.contactList objectAtIndex:indexPath.row];
	return cell;
}

#pragma mark View Lifecycle

- (void)viewDidLoad
{
    [super viewDidLoad];
    // Do any additional setup after loading the view from its nib.
	
	self.fvc = [[FavoriteContactsViewController alloc] init];
	
	[self getAccess];
 	self.contactsToAdd = [[NSMutableArray alloc] init];
	self.selectedContacts = [[NSMutableSet alloc] init];
	self.title = @"All contacts";
	UIBarButtonItem *doneButton = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(dismiss)];
	self.navigationItem.rightBarButtonItem = doneButton;
}

- (void)viewWillDisappear:(BOOL)animated
{
	NSLog(@"lala");
	NSMutableDictionary *dictionary = [NSMutableDictionary dictionary];
	for (NSString *name in self.contactsToAdd) {
		NSString *phone = [self.allContacts objectForKey:name];
		[dictionary setObject:name forKey:@"name"];
		[dictionary setObject:phone forKey:@"phone"];
		[[CarInfoDatabase database] insertContact:dictionary];
	}
//	[self.fvc reloadAllData];
	[super viewWillDisappear:animated];
}

- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
