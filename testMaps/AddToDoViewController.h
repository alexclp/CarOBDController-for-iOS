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
@property (strong, nonatomic) id <ToDoDelegate> delegate;
@property (strong, nonatomic) UIDatePicker *datePicker;
@property (strong, nonatomic) NSMutableDictionary *formData;
@property (strong, nonatomic) BSKeyboardControls *keyboardControls;

@property (strong, nonatomic) IBOutlet UITextField *name;
@property (strong, nonatomic) IBOutlet UITextField *expirationDate;
@property (strong, nonatomic) IBOutlet UIPlaceHolderTextView *description;

- (IBAction)formDone:(UIButton *)button;

@end
