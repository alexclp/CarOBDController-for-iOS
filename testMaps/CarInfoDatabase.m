//
//  CarInfoDatabase.m
//  CarController
//
//  Created by Alexandru Clapa on 16.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import "CarInfoDatabase.h"
#import "TrafficData.h"
#import "Car.h"
#import "CarDocument.h"

#define NSLog(__FORMAT__, ...) TFLog((@"%s [Line %d] " __FORMAT__), __PRETTY_FUNCTION__, __LINE__, ##__VA_ARGS__)

@implementation CarInfoDatabase

static CarInfoDatabase *database;

@synthesize pathToDatabase;
@synthesize currentDate;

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
		
		NSString *docsDir;
		NSArray *dirPaths;
		
		// Get the documents directory
		dirPaths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
		
		docsDir = [dirPaths objectAtIndex:0];
		
		// Build the path to the database file
		NSString *databasePath = [[NSString alloc] initWithString:[docsDir stringByAppendingPathComponent:@"CarData.db"]];
		self.pathToDatabase = [[NSString alloc] initWithString:databasePath];
		
		NSLog(@"path = %@", self.pathToDatabase);
		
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

- (void)checkIfDatabaseExists
{
	NSString *docsDir;
	NSArray *dirPaths;
	
	// Get the documents directory
	dirPaths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
	
	docsDir = [dirPaths objectAtIndex:0];
	
	// Build the path to the database file
	NSString *databasePath = [[NSString alloc] initWithString:[docsDir stringByAppendingPathComponent:@"CarData.db"]];
	self.pathToDatabase = [[NSString alloc] initWithString:databasePath];
	
	NSFileManager *filemgr = [NSFileManager defaultManager];
	
	if ([filemgr fileExistsAtPath:databasePath] == NO) {
		[self createDatabaseAtPath:databasePath];
	}

	[filemgr release];
	[databasePath release];
}

- (void)createDatabaseAtPath:(NSString *)path
{
	const char *dbPath = [path UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		char *errorMessage;
		
		NSString *appFile = [[NSBundle mainBundle] pathForResource:@"db" ofType:@"txt"];
		
		NSString *createStatement = [NSString stringWithContentsOfFile:appFile encoding:NSUTF8StringEncoding error:nil];
		const char *sql_stmt = [createStatement UTF8String];
		
		if (sqlite3_exec(database, sql_stmt, NULL, NULL, &errorMessage) == SQLITE_OK) {
			NSLog(@"Creating database...");
		} else {
			NSLog(@"Failed to create database");
			NSLog(@"%d", sqlite3_exec(database, sql_stmt, NULL, NULL, &errorMessage));
			NSLog(@"error = %s", errorMessage);
		}
		sqlite3_close(database);
	}
	
	[[NSNotificationCenter defaultCenter] postNotificationName:@"DatabaseWasCreated" object:nil];
}

#pragma mark Delete Database

- (void)deleteToDoWithData:(NSDictionary *)data
{
	sqlite3_stmt *statement;
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		NSString *deleteSQL = [NSString stringWithFormat:@"delete from car_doc where rowid = \"%@\"", [data objectForKey:@"rowID"]];
		const char *delete_stmt = [deleteSQL UTF8String];
		
		sqlite3_prepare_v2(database, delete_stmt, -1, &statement, NULL);
		if (sqlite3_step(statement) == SQLITE_DONE) {
			NSLog(@"to do deleted");
		} else {
			NSLog(@"to do failed to delete");
		}
	}
}

#pragma mark Update Database

- (void)updateCarDocumentWithData:(NSDictionary *)data
{
	sqlite3_stmt *statement;
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		NSString *updateSQL = [NSString stringWithFormat:@"UPDATE Car_DOC set Car_id = \"1\", DOC = \"%@\", Init = \"%@\", Interval = \"%@\" where DOC = \"%@\"", [data objectForKey:@"title"], [data objectForKey:@"initialDate"], [data objectForKey:@"duration"], [data objectForKey:@"title"]];
		const char *update_stmt = [updateSQL UTF8String];
		
		sqlite3_prepare_v2(database, update_stmt, -1, &statement, NULL);
		if (sqlite3_step(statement) == SQLITE_DONE) {
			NSLog(@"Document updated");
		} else {
			NSLog(@"Document update failed");
		}
		sqlite3_finalize(statement);
		sqlite3_close(database);
	}
}

- (void)updateToDoWithInfo:(NSDictionary *)data
{
	sqlite3_stmt *statement;
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		NSString *updateSQL = [NSString stringWithFormat:@"update car_doc set carid = \"01\", description = \"%@\", initial_date = \"%@\", expiration_date = \"%@\", name = \"%@\" where row_id = \"%@\"", [data objectForKey:@"description"], [data objectForKey:@"initialDate"], [data objectForKey:@"expirationDate"], [data objectForKey:@"name"], [data objectForKey:@"rowID"]];
		NSLog(@"update = %@", updateSQL);
		const char *update_stmt = [updateSQL UTF8String];
		
		sqlite3_prepare_v2(database, update_stmt, -1, &statement, NULL);
		if (sqlite3_step(statement) == SQLITE_DONE) {
			NSLog(@"ToDo updated");
		} else {
			NSLog(@"ToDo update failed");
		}
		sqlite3_finalize(statement);
		sqlite3_close(database);
	}
}

- (void)updateCarInfoWithData:(Car *)car
{
	sqlite3_stmt *statement;
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		NSString *updateSQL = [NSString stringWithFormat:@"update Cars set owner_name = \"%@\", car_maker = \"%@\", fuel_type = \"%@\", car_model = \"%@\", vin = \"%@\", chassis_no = \"%@\", year = \"%@\", mechanic_tel = \"%@\", car_model_id = \"%@\", car_fuel_id = \"%@\", carID = \"%@\" where owner_id = \"01\"", car.ownerName, car.makeName, car.fuelType, car.modelName, car.vinCode, car.chasisCode, car.carYear, car.mechanicNumber, car.carModelID, car.fuelID, car.carMakeID];
		const char *update_stmt = [updateSQL UTF8String];
		
		sqlite3_prepare_v2(database, update_stmt, -1, &statement, NULL);
		if (sqlite3_step(statement) == SQLITE_DONE) {
			NSLog(@"Car info updated");
		} else {
			NSLog(@"Car info failed to update");
		}
		sqlite3_finalize(statement);
		sqlite3_close(database);
	}
}

- (void)updateTrafficDataWithAddress:(NSDictionary *)data
{
	sqlite3_stmt *statement;
	const char *dbPath = [self.pathToDatabase UTF8String];
			
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		NSString *updateSQL = [NSString stringWithFormat:@"update TrafficData set address = \"%@\" where latitude = \"%@\" and where longitude = \"%@\"", [data objectForKey:@"address"], [data objectForKey:@"latitude"], [data objectForKey:@"longitude"]];
		const char *update_stmt = [updateSQL UTF8String];
		
		sqlite3_prepare_v2(database, update_stmt, -1, &statement, NULL);
		if (sqlite3_step(statement) == SQLITE_OK) {
			NSLog(@"Address updated");
		} else {
			NSLog(@"Address update failed");
		}
		sqlite3_finalize(statement);
		sqlite3_close(database);
	}
}

#pragma Insert To Database

- (void)insertParkingSpotWithData:(NSDictionary *)data
{
	sqlite3_stmt *statement;
	const char *dbPath = [self.pathToDatabase UTF8String];
	NSLog(@"path = %s", dbPath);

	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		NSString *insertSQL = [NSString stringWithFormat:@"INSERT INTO CarPark (carID, date, lng, lat, address) VALUES (\"%@\", \"%@\", \"%@\", \"%@\", \"%@\")", [data objectForKey:@"carID"] , [data objectForKey:@"date"], [data objectForKey:@"longitude"], [data objectForKey:@"latitude"], [data objectForKey:@"address"]];
//		NSString *insertSQL = [NSString stringWithFormat:@"INSERT INTO CarPark (carID, date, lng, lat) VALUES (\"%@\", \"%@\", \"%@\", \"%@\")", [data objectForKey:@"carID"] , [data objectForKey:@"date"], [data objectForKey:@"longitude"], [data objectForKey:@"latitude"]];
		const char *insert_stmt = [insertSQL UTF8String];
		NSLog(@"insert = %s", insert_stmt);
		
		sqlite3_prepare_v2(database, insert_stmt, -1, &statement, NULL);
		if (sqlite3_step(statement) == SQLITE_DONE) {
			NSLog(@"Parking spot added");
		} else {
			NSLog(@"Parking spot failed to add = %s", sqlite3_errmsg(database));
		}
		sqlite3_finalize(statement);
		sqlite3_close(database);
	}
}

- (void)insertCar:(Car *)car
{
	sqlite3_stmt *statement;
	
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		
		const char *insert_stmt = [[NSString stringWithFormat:@"insert into cars (carid, owner_name, car_maker, fuel_type, owner_id, car_model, vin, chassis_no, year, mechanic_tel, car_model_id, car_fuel_id) values (\"%@\", \"%@\", \"%@\", \"%@\", \"%@\", \"%@\", \"%@\", \"%@\", \"%@\", \"%@\", \"%@\", \"%@\")", car.carMakeID, car.ownerName, car.makeName, car.fuelType, @"01", car.modelName, car.vinCode, car.chasisCode, car.carYear, car.mechanicNumber, car.carModelID, car.fuelID] UTF8String];
		
		sqlite3_prepare_v2(database, insert_stmt, -1, &statement, NULL);
		if (sqlite3_step(statement) == SQLITE_DONE) {
			NSLog(@"Car added");
		} else {
			NSLog(@"Car failed to add");
		}
		sqlite3_finalize(statement);
		sqlite3_close(database);
	}
}

- (void)insertContact:(NSDictionary *)contacts
{
	sqlite3_stmt *statement;
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		NSString *insertSQL = [NSString stringWithFormat:@"INSERT INTO Contacts (name, phone) VALUES (\"%@\", \"%@\")", [contacts objectForKey:@"name"], [contacts objectForKey:@"phone"]];
		const char *insert_stmt = [insertSQL UTF8String];
		
		sqlite3_prepare_v2(database, insert_stmt, -1, &statement, NULL);
		if (sqlite3_step(statement) == SQLITE_DONE) {
			NSLog(@"Contact added");
		} else {
			NSLog(@"Contact failed to add");
		}
		sqlite3_finalize(statement);
		sqlite3_close(database);
	}
}

- (void)insertNewSessionWithDate:(NSString *)date
{
	self.currentDate = [[NSString alloc] initWithString:date];
	sqlite3_stmt *statement;
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		NSString *insertSQL = [NSString stringWithFormat:@"INSERT INTO Session (session_date) VALUES (\"%@\")", date];
		const char *insert_stmt = [insertSQL UTF8String];
		
		sqlite3_prepare_v2(database, insert_stmt, -1, &statement, NULL);
		if (sqlite3_step(statement) == SQLITE_DONE) {
//			added data
			NSLog(@"SESSION ADDED");
		} else {
//			failed to add data
			NSLog(@"session failed to add");
		}
		sqlite3_finalize(statement);
		sqlite3_close(database);
	}
}

- (void)insertData:(NSArray *)data withSessionID:(NSString *)ID
{
	sqlite3_stmt *statement;
	
	const char *dbpath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbpath, &database) == SQLITE_OK)
	{
		NSString *insertSQL = [NSString stringWithFormat:@"INSERT INTO TrafficData (carID, date, lng, lat, speed, rpm, consumption, session_id) VALUES (\"%@\", \"%@\", \"%@\", \"%@\", \"%@\", \"%@\", \"%@\", \"%@\")", [data objectAtIndex:0], [data objectAtIndex:1], [data objectAtIndex:2], [data objectAtIndex:3], [data objectAtIndex:4], [data objectAtIndex:5], [data objectAtIndex:6], ID];
		
		const char *insert_stmt = [insertSQL UTF8String];
		
		sqlite3_prepare_v2(database, insert_stmt, -1, &statement, NULL);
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

- (void)insertCarDocument:(NSDictionary *)document
{
	sqlite3_stmt *statement;
	const char *dbPath = [self.pathToDatabase UTF8String];

	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		NSString *insertSQL = [NSString stringWithFormat:@"INSERT INTO Car_DOC (Car_id, DOC, Init, Interval) VALUES (\"01\", \"%@\", \"%@\", \"%@\")", [document objectForKey:@"title"], [document objectForKey:@"initialDate"], [document objectForKey:@"duration"]];
		const char *insert_stmt = [insertSQL UTF8String];
		sqlite3_prepare_v2(database, insert_stmt, -1, &statement, NULL);
		if (sqlite3_step(statement) == SQLITE_DONE) {
			
		} else {
			
		}
		sqlite3_finalize(statement);
		sqlite3_close(database);
	}
}

- (void)insertToDo:(NSDictionary *)toDo
{
	sqlite3_stmt *statement;
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		NSString *insertSQL = [NSString stringWithFormat:@"INSERT INTO Car_DOC (Carid, Description, Initial_Date, Expiration_Date, Name) VALUES (\"01\", \"%@\", \"%@\", \"%@\", \"%@\")", [toDo objectForKey:@"description"], [toDo objectForKey:@"initialDate"], [toDo objectForKey:@"expirationDate"], [toDo objectForKey:@"name"]];
		const char *insert_stmt = [insertSQL UTF8String];
		sqlite3_prepare_v2(database, insert_stmt, -1, &statement, NULL);
		if (sqlite3_step(statement) == SQLITE_DONE) {
			NSLog(@"Added to do");
		} else {
			NSLog(@"Failed to add to do");
		}
		sqlite3_finalize(statement);
		sqlite3_close(database);
	}
}

#pragma mark Select From Database

- (NSString *)getAverageSpeedFromSession:(NSString *)sessionID
{
	NSString *averageSpeed = [NSString string];
	NSString *query = [NSString stringWithFormat:@"SELECT avg(replace(speed,\"km/h\",\"\")) FROM TrafficData WHERE session_id=%@", sessionID];
	sqlite3_stmt *statement;
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		if (sqlite3_prepare_v2(database, [query UTF8String], -1, &statement, nil) == SQLITE_OK) {
			if (sqlite3_step(statement) == SQLITE_ROW) {
				averageSpeed = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 0)];
			}
		}
	}
	return averageSpeed;
}

- (NSArray *)getDataBaseInfoWithSessionID:(NSString *)sessionID;
{
	NSMutableArray *toAdd = [[NSMutableArray alloc] init];
	NSString *query = [NSString stringWithFormat:@"SELECT carID, date, lng, lat, speed, rpm, consumption FROM TrafficData WHERE session_id=%@ order by date", sessionID];
	sqlite3_stmt *statement;
	const char *dbpath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbpath, &database) == SQLITE_OK)
	{
		if (sqlite3_prepare_v2(database, [query UTF8String], -1, &statement, nil) == SQLITE_OK) {
			while (sqlite3_step(statement) == SQLITE_ROW) {
				@try {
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
				@catch (NSException *exception) {

				}
				@finally {

				}
			}
			sqlite3_finalize(statement);
		}
	}
	return toAdd.copy;
}

- (NSString *)getSessionID
{
	NSString *sessionID = [NSString string];
	sqlite3_stmt *statement;
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		NSString *querySQL = [NSString stringWithFormat:@"SELECT session_id FROM Session where session_date = \"%@\"", self.currentDate];
		const char *query_stmt = [querySQL UTF8String];
		
		if (sqlite3_prepare_v2(database, query_stmt, -1, &statement, NULL) == SQLITE_OK) {
			if (sqlite3_step(statement) == SQLITE_ROW) {
				sessionID = [NSString stringWithUTF8String:(const char *) sqlite3_column_text(statement, 0)];
			} else {
				NSLog(@"failed to get data");
			}
			sqlite3_finalize(statement);
		}
		sqlite3_close(database);
	}
	return sessionID;
}

- (NSArray *)getLastSessions
{
	NSMutableArray *array = [NSMutableArray array];
	sqlite3_stmt *statement;
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		NSString *query = @"select session_id from (select session_id from trafficdata group by session_id order by session_id desc) limit 5";
		const char *query_stmt = [query UTF8String];
		
		if (sqlite3_prepare_v2(database, query_stmt, -1, &statement, NULL) == SQLITE_OK) {
			while (sqlite3_step(statement) == SQLITE_ROW) {
				
				@try {
					NSString *sessionID = [NSString stringWithUTF8String:(char *) sqlite3_column_text(statement, 0)];
					[array addObject:sessionID];
				}
				@catch (NSException *exception) {
					NSString *sessionID = nil;
					[array addObject:sessionID];
				}
				@finally {
					
				}
				
			}
			sqlite3_finalize(statement);
		}
		sqlite3_close(database);
		
	}
	return array.copy;
}

- (NSArray *)getNumberOfAccelerationsOfEverySession
{
	NSMutableArray *array = [NSMutableArray array];
	sqlite3_stmt *statement;
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open (dbPath, &database) == SQLITE_OK) {
		NSString *query = @"select  count(RPM), session_id  from trafficdata_v where cast (rpm as integer)>(SELECT  VALOARE FROM CARPARAM WHERE PARAM='ACC') group by  session_id order by session_id desc";
		const char *query_stmt = [query UTF8String];
		
		if (sqlite3_prepare_v2(database, query_stmt, -1, &statement, NULL) == SQLITE_OK) {
			while (sqlite3_step(statement) == SQLITE_ROW) {
				NSString *numberOfAcc = [NSString stringWithUTF8String:(char *) sqlite3_column_text(statement, 0)];
				[array addObject:numberOfAcc];
			}
			sqlite3_finalize(statement);
		}
		sqlite3_close(database);
	}

	return array.copy;
}

- (NSString *)getErrorInfo:(NSString *)error
{
	NSString *errorInfo = [[NSString alloc] init];
	sqlite3_stmt *statement;
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		NSString *query = [NSString stringWithFormat:@"select error_description from error_code where error_code=\"%@\"", error];
		const char *query_stmt = [query UTF8String];
		
		if (sqlite3_prepare_v2(database, query_stmt, -1, &statement, NULL) == SQLITE_OK) {
			if (sqlite3_step(statement) == SQLITE_ROW) {
				errorInfo = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 0)];
			}
			sqlite3_finalize(statement);
		}
		sqlite3_close(database);
	}
	return errorInfo;
}

- (NSDictionary *)getCarDocument:(NSString *)document
{
	NSMutableDictionary *dictionary = [[NSMutableDictionary alloc] init];
	sqlite3_stmt *statement;
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		NSString *query = [NSString stringWithFormat:@"select init, interval from car_doc where doc = \"%@\"", document];
		const char *query_stmt = [query UTF8String];
		
		if (sqlite3_prepare_v2(database, query_stmt, -1, &statement, NULL) == SQLITE_OK) {
			if (sqlite3_step(statement) == SQLITE_ROW) {
				[dictionary setObject:[NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 0)] forKey:@"initialDate"];
				[dictionary setObject:[NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 1)] forKey:@"duration"];
			}
			sqlite3_finalize(statement);
		}
		sqlite3_close(database);
	}
	return dictionary.copy;
}

- (NSArray *)getCarList
{
	NSMutableArray *arrayToAdd = [[NSMutableArray alloc] init];
	sqlite3_stmt *statement;
	
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		NSString *query = @"select name from car_type";
		const char *query_stmt = [query UTF8String];
		
		if (sqlite3_prepare_v2(database, query_stmt, -1, &statement, NULL) == SQLITE_OK) {
			while (sqlite3_step(statement) == SQLITE_ROW) {
				[arrayToAdd addObject:[NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 0)]];
			}
			sqlite3_finalize(statement);
		}
		sqlite3_close(database);
	}
	return arrayToAdd.copy;
}

- (NSArray *)getContacts
{
	NSMutableArray *arrayToAdd = [[NSMutableArray alloc] init];
	sqlite3_stmt *statement;
	
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		NSString *query = @"select name, phone from contacts";
		const char *query_stmt = [query UTF8String];
		
		if (sqlite3_prepare_v2(database, query_stmt, -1, &statement, NULL) == SQLITE_OK) {
			while (sqlite3_step(statement) == SQLITE_ROW) {
				NSMutableDictionary *dictionary = [NSMutableDictionary dictionary];
				NSString *name = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 0)];
				NSString *phone = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 1)];
				[dictionary setObject:name forKey:@"name"];
				[dictionary setObject:phone forKey:@"phone"];
				[arrayToAdd addObject:dictionary];
			}
			sqlite3_finalize(statement);
		}
		sqlite3_close(database);
	}
	return arrayToAdd.copy;
}

- (Car *)getCurrentCar
{
	sqlite3_stmt *statement;
	Car *selectedCar = [[Car alloc] init];
	
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		NSString *query = @"select owner_name, car_maker, fuel_type, car_model, vin, chassis_no, year, mechanic_tel, carid, car_model_id, car_fuel_id from cars";
		const char *query_stmt = [query UTF8String];
		
		if (sqlite3_prepare_v2(database, query_stmt, -1, &statement, NULL) == SQLITE_OK) {
			if (sqlite3_step(statement) == SQLITE_ROW) {
				NSString *owner = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 0)];
				NSString *maker = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 1)];
				NSString *fuel = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 2)];
				NSString *model = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 3)];
				NSString *vin = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 4)];
				NSString *chassis = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 5)];
				NSString *year = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 6)];
				NSString *mechanic = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 7)];
				NSString *carID = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 8)];
				NSString *carModelID = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 9)];
				NSString *carFuelID = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 10)];
				
				selectedCar.makeName = maker;
				selectedCar.ownerName = owner;
				selectedCar.fuelType = fuel;
				selectedCar.modelName = model;
				selectedCar.vinCode = vin;
				selectedCar.chasisCode = chassis;
				selectedCar.carYear = year;
				selectedCar.mechanicNumber = mechanic;
				selectedCar.carMakeID = carID;
				selectedCar.carModelID = carModelID;
				selectedCar.fuelID = carFuelID;
			}
			sqlite3_finalize(statement);
		}
		sqlite3_close(database);
	}
	return selectedCar;
}

- (NSDictionary *)getParkingSpot
{
	NSMutableDictionary *dictionary = [[NSMutableDictionary alloc] init];
	
	sqlite3_stmt *statement;
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		NSString *query = @"select lat, lng, date, address from carpark_v";
		const char *query_stmt = [query UTF8String];
		
		if (sqlite3_prepare_v2(database, query_stmt, -1, &statement, NULL) == SQLITE_OK) {
			if (sqlite3_step(statement) == SQLITE_ROW) {
				[dictionary setObject:[NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 0)] forKey:@"latitude"];
				[dictionary setObject:[NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 1)] forKey:@"longitude"];
				[dictionary setObject:[NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 2)] forKey:@"date"];
				[dictionary setObject:[NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 3)] forKey:@"address"];
			}
			sqlite3_finalize(statement);
		}
		sqlite3_close(database);
	}
	return dictionary.copy;
}

- (NSArray *)getLastTwoSessions
{
	NSMutableArray *array = [[NSMutableArray alloc] init];
	
	sqlite3_stmt *statement;
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		NSString *query = @"select session_id from (select session_id from trafficdata group by session_id order by session_id desc) limit 2";
		const char *query_stmt = [query UTF8String];
		
		if (sqlite3_prepare_v2(database, query_stmt, -1, &statement, NULL) == SQLITE_OK) {
			while (sqlite3_step(statement) == SQLITE_ROW) {
				@try {
					NSString *sessionID = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 0)];
					[array addObject:sessionID];
				}
				@catch (NSException *exception) {
					
				}
				@finally {
					
				}
				
			}
			sqlite3_finalize(statement);
		}
		sqlite3_close(database);
	}
	NSLog(@"arr = %@", array);
	if (array.count > 0) {
		if ([[array objectAtIndex:0] isEqualToString:@"(null)"]) {
			array = nil;
		}
	}
	return array.copy;
}

- (NSArray *)getTimelineDataFromSessions:(NSArray *)sessions
{
	if (sessions.count == 0) {
		return nil;
	}
	
	NSMutableArray *mainArray = [[NSMutableArray alloc] init];
	
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	for (NSString *session in sessions) {
		sqlite3_stmt *statement;
		NSMutableArray *arrayToAdd = [[NSMutableArray alloc] init];
		if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
//			NSString *query = [NSString stringWithFormat:@"select speed, lat, lng, consumption, address from trafficdata where session_id = %@ order by date", session];
			NSString *query = [NSString stringWithFormat:@"select speed, lat, lng, consumption from trafficdata where session_id = %@ order by date", session];
			const char *query_stmt = [query UTF8String];
			
			if (sqlite3_prepare_v2(database, query_stmt, -1, &statement, NULL) == SQLITE_OK) {
				while (sqlite3_step(statement) == SQLITE_ROW) {
					
					@try {
						NSString *speed = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 0)];
						NSString *lng = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 1)];
						NSString *lat = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 2)];
						NSString *consumption = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 3)];
//						NSString *address = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 4)];
						
						NSMutableDictionary *dictionary = [[NSMutableDictionary alloc] initWithCapacity:4];
						[dictionary setObject:speed forKey:@"speed"];
						[dictionary setObject:lat forKey:@"latitude"];
						[dictionary setObject:lng forKey:@"longitude"];
						[dictionary setObject:consumption forKey:@"consumption"];
//						[dictionary setObject:address forKey:@"address"];
						
						[arrayToAdd addObject:dictionary];
					}
					@catch (NSException *exception) {
						
					}
					@finally {
						
					}
				}
				sqlite3_finalize(statement);
			}
			sqlite3_close(database);
		}
		if (arrayToAdd.count > 0) {
			[mainArray addObject:arrayToAdd];
		}
	}
	return mainArray.copy;
}

- (NSArray *)getAllCarDocuments
{
	NSMutableArray *array = [[NSMutableArray alloc] init];
	sqlite3_stmt *statement;
	
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		NSString *query = @"SELECT doc, init, interval from Car_Doc";
		const char *query_stmt = [query UTF8String];
		
		if (sqlite3_prepare_v2(database, query_stmt, -1, &statement, NULL) == SQLITE_OK) {
			while (sqlite3_step(statement) == SQLITE_ROW) {
				NSString *name = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 0)];
				NSString *init = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 1)];
				NSString *interval = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 2)];
				
				CarDocument *document = [CarDocument carDocumentNamed:name withInitialDate:init andDuration:interval];
				[array addObject:document];
			}
			sqlite3_finalize(statement);
		}
		sqlite3_close(database);
	}
	return array.copy;
}

- (NSString *)getCurrentScore
{
	NSString *rpmo = [[NSString alloc] init];
	NSString *rpmt = [[NSString alloc] init];
	sqlite3_stmt *statement1;
	
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		const char *firstQueryStmt = [@"select rpm_t from rpm_t_v" UTF8String];
		const char *secondQueryStmt = [@"select rpm_o from rpm_o_v" UTF8String];
		
		if (sqlite3_prepare_v2(database, firstQueryStmt, -1, &statement1, NULL) == SQLITE_OK) {
			if (sqlite3_step(statement1) == SQLITE_ROW) {
				rpmt = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement1, 0)];
			}
			sqlite3_finalize(statement1);
		}
		sqlite3_stmt *statement2;
		if (sqlite3_prepare_v2(database, secondQueryStmt, -1, &statement2, NULL) == SQLITE_OK) {
			if (sqlite3_step(statement2) == SQLITE_ROW) {
				rpmo = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement2, 0)];
			}
			sqlite3_finalize(statement2);
		}
		sqlite3_close(database);
	}
	if (rpmt.doubleValue == 0) {
		return @"0";
	}
	double score = rpmo.doubleValue/rpmt.doubleValue*100;
	if (isnan(score)) {
		return @"0";
	}
	return [NSString stringWithFormat:@"%d", 100 - (int)score];
}

- (NSArray *)getAllToDos
{
	NSMutableArray *arrayToAdd = [[NSMutableArray alloc] init];
	sqlite3_stmt *statement;
	
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		const char *query = [@"select carid, name, description, initial_date, expiration_date, rowid from car_doc" UTF8String];
		
		if (sqlite3_prepare_v2(database, query, -1, &statement, NULL) == SQLITE_OK) {
			
			while(sqlite3_step(statement) == SQLITE_ROW) {
				
				NSMutableDictionary *todo = [[NSMutableDictionary alloc] init];
				NSString *name = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 1)];
				NSString *description = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 2)];
				NSString *initialDate = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 3)];
				NSString *expirationDate = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 4)];
				NSString *rowID = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 5)];
				
				[todo setObject:name forKey:@"name"];
				[todo setObject:description forKey:@"description"];
				[todo setObject:initialDate forKey:@"initialDate"];
				[todo setObject:expirationDate forKey:@"expirationDate"];
				[todo setObject:rowID forKey:@"rowID"];
				
				[arrayToAdd addObject:todo];
				
			}
			
			sqlite3_finalize(statement);
		}
		sqlite3_close(database);
	}
	NSLog(@"array = %@", arrayToAdd);
	return arrayToAdd.copy;
}

- (NSArray *)getCarMakes
{
	sqlite3_stmt *statement;
	NSMutableSet *toAdd = [[NSMutableSet alloc] init];
	
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		const char *query = [@"select car_maker from car_model_v" UTF8String];
		
		if (sqlite3_prepare_v2(database, query, -1, &statement, NULL) == SQLITE_OK) {
			while(sqlite3_step(statement) == SQLITE_ROW) {
				NSString *make = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 0)];
				[toAdd addObject:make];
			}
			sqlite3_finalize(statement);
		}
		sqlite3_close(database);
	}
	NSArray *temp = [[toAdd allObjects] sortedArrayUsingSelector:@selector(localizedCaseInsensitiveCompare:)];
	return temp;
}

- (NSArray *)getCarModelsForMake:(NSString *)make
{
	sqlite3_stmt *statement;
	NSMutableArray *toAdd = [[NSMutableArray alloc] init];
	
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		const char *query = [[NSString stringWithFormat:@"select car_model from car_model_v where car_maker = \"%@\"", make] UTF8String];
		
		if (sqlite3_prepare_v2(database, query, -1, &statement, NULL) == SQLITE_OK) {
			while (sqlite3_step(statement) == SQLITE_ROW) {
				NSString *model = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 0)];
				[toAdd addObject:model];
			}
			sqlite3_finalize(statement);
		}
		sqlite3_close(database);
	}
	return toAdd.copy;
}

- (NSArray *)getAllFuelTypes
{
	sqlite3_stmt *statement;
	NSMutableArray *toAdd = [[NSMutableArray alloc] init];
	
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		const char *query = [@"select fuel_type from car_fuel" UTF8String];
		
		if (sqlite3_prepare_v2(database, query, -1, &statement, NULL) == SQLITE_OK) {
			while (sqlite3_step(statement) == SQLITE_ROW) {
				NSString *model = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 0)];
				[toAdd addObject:model];
			}
			sqlite3_finalize(statement);
		}
		sqlite3_close(database);
	}
	return toAdd.copy;
}

- (NSArray *)getAllCoordinates
{
	sqlite3_stmt *statement;
	NSMutableArray *toAdd = [[NSMutableArray alloc] init];
	
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		const char *query = [@"select lat, lng from trafficdata" UTF8String];
	
		if (sqlite3_prepare_v2(database, query, -1, &statement, NULL) == SQLITE_OK) {
			while (sqlite3_step(statement) == SQLITE_ROW) {
				NSString *lat = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 0)];
				NSString *lng = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 1)];
				CLLocation *location = [[CLLocation alloc] initWithLatitude:lat.doubleValue longitude:lng.doubleValue];
				[toAdd addObject:location];
			}
			sqlite3_finalize(statement);
		}
		sqlite3_close(database);
	}
	return toAdd.copy;
}

- (NSArray *)getAllSpeeds
{
	sqlite3_stmt *statement;
	NSMutableArray *toAdd = [[NSMutableArray alloc] init];
	
	const char *dbPath = [self.pathToDatabase UTF8String];
	
	if (sqlite3_open(dbPath, &database) == SQLITE_OK) {
		const char *query = [@"select speed from trafficdata" UTF8String];
		
		if (sqlite3_prepare_v2(database, query, -1, &statement, NULL) == SQLITE_OK) {
			while (sqlite3_step(statement) == SQLITE_ROW) {
				NSString *speed = [NSString stringWithUTF8String:(char *)sqlite3_column_text(statement, 0)];
				[toAdd addObject:speed];
			}
			sqlite3_finalize(statement);
		}
		sqlite3_close(database);
	}
	return toAdd.copy;
}

@end
