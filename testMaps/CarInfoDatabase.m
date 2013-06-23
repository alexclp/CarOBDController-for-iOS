//
//  CarInfoDatabase.m
//  CarController
//
//  Created by Alexandru Clapa on 16.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "CarInfoDatabase.h"
#import "TrafficData.h"

@implementation CarInfoDatabase

static CarInfoDatabase *database;

@synthesize pathToDatabase;

+ (CarInfoDatabase *)database
{
	if (database == nil) {
		database = [[CarInfoDatabase alloc] init];
	}
	return database;
}

- (id)init
{
	if (self = [super init]) {
		NSString *sqlDb = [[NSBundle mainBundle] pathForResource:@"CarData" ofType:@"db"];
		if (sqlite3_open([sqlDb UTF8String], &database) != SQLITE_OK) {
			NSLog(@"Failed to open database!");
		}
	}
	return self;
}

- (void)dealloc
{
	sqlite3_close(database);
	[super dealloc];
}

- (void)insertData:(NSArray *)data
{
	sqlite3_stmt *statement;
	
	self.pathToDatabase = [[NSBundle mainBundle] pathForResource:@"CarData" ofType:@"db"];
	NSLog(@"path = %@", self.pathToDatabase);
	const char *dbpath = [self.pathToDatabase UTF8String];
	
	NSLog(@"cardata = %@", data);
	if (sqlite3_open(dbpath, &database) == SQLITE_OK)
	{
		NSString *insertSQL = [NSString stringWithFormat:@"INSERT INTO TrafficData (carID, date, lng, lat, speed, rpm, consumption) VALUES (\"%@\", \"%@\", \"%@\", \"%@\", \"%@\", \"%@\", \"%@\")", [data objectAtIndex:0], [data objectAtIndex:1], [data objectAtIndex:2], [data objectAtIndex:3], [data objectAtIndex:4], [data objectAtIndex:5], [data objectAtIndex:6]];
		NSLog(@"insert = %@", insertSQL);
		
		const char *insert_stmt = [insertSQL UTF8String];
		
		sqlite3_prepare_v2(database, insert_stmt, -1, &statement, NULL);
		NSLog(@"statement = %d", sqlite3_step(statement));
		if (sqlite3_step(statement) == SQLITE_DONE)
		{
			NSLog(@"added data");
		} else {
			NSLog(@"failed to add data");
		}
		sqlite3_finalize(statement);
		sqlite3_close(database);
	}
}

- (void)updateDataWithData:(NSArray *)data
{
	sqlite3_stmt *statement;
	NSString *sqlDb = [[NSBundle mainBundle] pathForResource:@"CARdata" ofType:@"sqlite"];
	if (sqlite3_open([sqlDb UTF8String], &database) == SQLITE_OK) {
		NSString *updateSQL = [NSString stringWithFormat:@""];
	}
}

- (NSArray *)dataBaseInfo
{
	NSMutableArray *toAdd = [[NSMutableArray alloc] init];
	NSString *query = @"SELECT carID, date, lng, lat, speed, rpm, consumption FROM TrafficData";
	sqlite3_stmt *statement;
	self.pathToDatabase = [[NSBundle mainBundle] pathForResource:@"CarData" ofType:@"db"];
	NSLog(@"path = %@", self.pathToDatabase);
	const char *dbpath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbpath, &database) == SQLITE_OK)
	{
		if (sqlite3_prepare_v2(database, [query UTF8String], -1, &statement, nil) == SQLITE_OK) {
			while (sqlite3_step(statement) == SQLITE_ROW) {
				/*
				char *carIDChar = (char *) sqlite3_column_text(statement, 0);
				char *carCodeChar = (char *)sqlite3_column_text(statement, 1);
				char *descriptionChar = (char *)sqlite3_column_text(statement, 2);
	//			char *formulaChar = (char *)sqlite3_column_text(statement, 3);
				NSString *carID = [NSString stringWithUTF8String:carIDChar];
				NSString *carCode = [NSString stringWithUTF8String:carCodeChar];
				NSString *description = [NSString stringWithUTF8String:descriptionChar];
	//			NSString *formula = [NSString stringWithUTF8String:formulaChar];
				Car *currentCar = [Car createCarWithID:carID carCode:carCode description:description andFormula:nil];
				[toAdd addObject:currentCar];
				 */
				NSString *carID = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 0)];
				NSString *date = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 1)];
				NSString *lng = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 2)];
				NSString *lat = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 3)];
		//		NSString *speed = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 4)];
		//		NSString *rpm = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 5)];
				NSString *consumption = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 6)];
				TrafficData *trafficData = [TrafficData trafficDataWithCarID:carID date:date latitude:lat longitude:lng speed:nil RPM:nil andConsumption:consumption];
				[toAdd addObject:trafficData];
			}
			sqlite3_finalize(statement);
		}
	}
	return toAdd.copy;
}

@end
