//
//  CarInfoDatabase.h
//  CarController
//
//  Created by Alexandru Clapa on 16.06.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreLocation/CoreLocation.h>
#import "sqlite3.h"

@class Car;

@interface CarInfoDatabase : NSObject
{
	sqlite3 *database;
}

@property (strong, nonatomic) NSString *pathToDatabase;
@property (strong, nonatomic) NSString *currentDate;


+ (CarInfoDatabase *)database;

- (void)checkIfDatabaseExists;
- (void)createDatabaseAtPath:(NSString *)path;

- (void)deleteToDoWithData:(NSDictionary *)data;

- (void)insertData:(NSArray *)data withSessionID:(NSString *)ID;
- (void)insertNewSessionWithDate:(NSString *)date;
- (void)insertCarDocument:(NSDictionary *)document;
- (void)insertContact:(NSDictionary *)contacts;
- (void)insertCar:(Car *)car;
- (void)insertParkingSpotWithData:(NSDictionary *)data;
- (void)insertToDo:(NSDictionary *)toDo;

- (NSString *)getErrorInfo:(NSString *)error;
- (NSString *)getSessionID;
- (NSString *)getAverageSpeedFromSession:(NSString *)sessionID;
- (NSArray *)getLastSessions;
- (NSArray *)getLastTwoSessions;
- (NSArray *)getNumberOfAccelerationsOfEverySession;
- (NSArray *)getDataBaseInfoWithSessionID:(NSString *)sessionID;
- (NSDictionary *)getCarDocument:(NSString *)document;
- (NSArray *)getAllCarDocuments;
- (NSArray *)getCarList;
- (NSArray *)getContacts;
- (Car *)getCurrentCar;
- (NSDictionary *)getParkingSpot;
- (NSArray *)getTimelineDataFromSessions:(NSArray *)sessions;
- (NSString *)getCurrentScore;
- (NSArray *)getAllToDos;
- (NSArray *)getCarMakes;
- (NSArray *)getCarModelsForMake:(NSString *)make;
- (NSArray *)getAllFuelTypes;
- (NSArray *)getAllCoordinates;
- (NSArray *)getAllSpeeds;

- (void)updateCarDocumentWithData:(NSDictionary *)data;
- (void)updateCarInfoWithData:(Car *)car;
- (void)updateToDoWithInfo:(NSDictionary *)data;
- (void)updateTrafficDataWithAddress:(NSDictionary *)traffic;

@end
