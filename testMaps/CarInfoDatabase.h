//
//  CarInfoDatabase.h
//  CarController
//
//  Created by Alexandru Clapa on 16.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "sqlite3.h"

@class FavoriteContactsViewController;

@interface CarInfoDatabase : NSObject
{
	sqlite3 *database;
}

@property (strong, nonatomic) NSString *pathToDatabase;
@property (strong, nonatomic) NSString *currentDate;


+ (CarInfoDatabase *)database;

- (void)insertData:(NSArray *)data withSessionID:(NSString *)ID;
- (void)insertNewSessionWithDate:(NSString *)date;
- (void)insertCarDocument:(NSDictionary *)document;
- (void)insertContact:(NSDictionary *)contacts;
- (NSString *)getErrorInfo:(NSString *)error;
- (NSString *)getSessionID;
- (NSString *)getAverageSpeedFromSession:(NSString *)sessionID;
- (NSArray *)getLastSessions;
- (NSArray *)getNumberOfAccelerationsOfEverySession;
- (NSArray *)getDataBaseInfoWithSessionID:(NSString *)sessionID;
- (NSDictionary *)getCarDocument:(NSString *)document;
- (NSArray *)getCarList;
- (NSArray *)getContacts;

- (void)updateCarDocumentWithData:(NSDictionary *)data;

@end
