//
//  CarInfoDatabase.h
//  CarController
//
//  Created by Alexandru Clapa on 16.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "/usr/include/sqlite3.h"

@interface CarInfoDatabase : NSObject
{
	sqlite3 *database;
}

@property (strong, nonatomic) NSString *pathToDatabase;

+ (CarInfoDatabase *)database;
- (NSArray *)dataBaseInfo;
- (void)insertData:(NSArray *)data;
- (void)updateDataWithData:(NSArray *)data;

@end
