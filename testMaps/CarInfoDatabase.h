//
//  CarInfoDatabase.h
//  CarController
//
//  Created by Alexandru Clapa on 16.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "sqlite3.h"

@interface CarInfoDatabase : NSObject
{
	sqlite3 *database;
}

@property (strong, nonatomic) NSString *pathToDatabase;
@property (strong, nonatomic) NSString *currentDate;

+ (CarInfoDatabase *)database;
- (NSArray *)getDataBaseInfoWithSessionID:(NSString *)sessionID;
- (void)insertData:(NSArray *)data withSessionID:(NSString *)ID;
- (void)updateDataWithData:(NSArray *)data;
- (void)createNewSessionWithDate:(NSString *)date;
- (NSString *)getSessionID;
- (NSString *)getAverageSpeedFromSession:(NSString *)sessionID;
- (NSArray *)getLastSessions;
- (NSArray *)getNumberOfAccelerationsOfEverySession;
- (void)insertCarDocument:(NSDictionary *)document;
- (NSString *)getErrorInfo:(NSString *)error;

@end
