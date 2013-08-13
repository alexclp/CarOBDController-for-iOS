//
//  AddToDoViewController.h
//  CarOBDController
//
//  Created by Alexandru Clapa on 26.07.2013.
//  Copyright (c) 2013 Alexandru Clapa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "BSKeyboardControls.h"

@class AddToDoViewController;
@class UIPlaceHolderTextView;

@protocol ToDoDelegate <NSObject>

- (void)userDidFinishedAddingDocument;
- (void)userDidPressCancelButton;

@end

@interface AddToDoViewController : UIViewController <BSKeyboardControlsDelegate, UITextFieldDelegate, UITextViewDelegate>

@property (assign, nonatomic) BOOL initial;
@property (retain, nonatomic) id <ToDoDelegate> delegate;
@property (retain, nonatomic) UIDatePicker *datePicker;
@property (retain, nonatomic) NSMutableDictionary *formData;
@property (retain, nonatomic) BSKeyboardControls *keyboardControls;

@property (retain, nonatomic) IBOutlet UITextField *name;
@property (retain, nonatomic) IBOutlet UITextField *expirationDate;
@property (retain, nonatomic) IBOutlet UIPlaceHolderTextView *description;

- (IBAction)formDone:(UIButton *)button;
- (IBAction)formCanceled:(UIButton *)button;

@end
