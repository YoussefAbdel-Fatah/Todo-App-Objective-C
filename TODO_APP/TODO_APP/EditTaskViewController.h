//
//  EditTaskViewController.h
//  TODO_APP
//
//  Created by Youssef Abd El-Fatah on 27/04/2026.
//

#import <UIKit/UIKit.h>
#import "Task.h"
#import "EditTaskProtocol.h"

NS_ASSUME_NONNULL_BEGIN

@interface EditTaskViewController : UIViewController

@property Task* task;
@property id<EditTaskProtocol> delegate;

@end

NS_ASSUME_NONNULL_END
