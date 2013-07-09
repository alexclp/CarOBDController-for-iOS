//
//  ContactsViewController.h
//  CarOBDController
//
//  Created by Alexandru Clapa on 09.07.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <AddressBook/AddressBook.h>
#import <AddressBook/ABAddressBook.h>
#import <AddressBook/ABPerson.h>

@class FavoriteContactsViewController;

@interface ContactsViewController : UIViewController <UITableViewDataSource, UITableViewDelegate>

@property (strong, nonatomic) IBOutlet UITableView *tableView;

@property (strong, nonatomic) NSMutableDictionary *allContacts;
@property (strong, nonatomic) NSArray *contactList;
@property (strong, nonatomic) NSMutableArray *contactsToAdd;
@property (strong, nonatomic) NSMutableSet *selectedContacts;
@property (strong, nonatomic) FavoriteContactsViewController *fvc;

@end
