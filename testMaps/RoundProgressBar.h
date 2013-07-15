//
// Created by edseventeen on 2/24/13.
//
// To change the template use AppCode | Preferences | File Templates.
//


#import <Foundation/Foundation.h>


@interface RoundProgressBar : UIControl

@property (strong, nonatomic) UIColor *BarColor;
@property (strong, nonatomic) UIColor *CenterBackGroundColor;
@property (strong, nonatomic) UIColor *BorderBackGroundColor;
@property (strong, nonatomic) UIColor *EmptyBarColor;
@property (strong, nonatomic) UIColor *TextColor;
@property (nonatomic) CGFloat value;
@property (nonatomic) CGFloat percentageValue;
@property (nonatomic) CGFloat maxValue;
@property (nonatomic) BOOL hideScreenDecoration;

@end

