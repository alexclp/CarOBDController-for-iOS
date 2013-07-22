//
//  CarDocument.h
//  CarOBDController
//
//  Created by Alexandru Clapa on 22.07.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface CarDocument : NSObject

@property (strong, nonatomic) NSString *name;
@property (strong, nonatomic) NSString *initialDate;
@property (strong, nonatomic) NSString *duration;
@property (strong, nonatomic) NSString *expirationDate;

+ (CarDocument *)carDocumentNamed:(NSString *)name withInitialDate:(NSString *)initial andDuration:(NSString *)duration;

@end
