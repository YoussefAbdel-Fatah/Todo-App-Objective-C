//
//  AddTaskViewController.m
//  TODO_APP
//
//  Created by Youssef Abd El-Fatah on 27/04/2026.
//

#import "AddTaskViewController.h"
#import "ViewController.h"

@interface AddTaskViewController () <UITextViewDelegate>
@property (weak, nonatomic) IBOutlet UITextField *nameTextField;
@property (weak, nonatomic) IBOutlet UITextView *descTextView;
@property (weak, nonatomic) IBOutlet UISegmentedControl *prioritySegmentControl;


@end

@implementation AddTaskViewController

- (IBAction)addTaskBtn:(id)sender {
    if (self.nameTextField.text.length == 0) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Missing Title" message:@"Please enter a task title." preferredStyle:UIAlertControllerStyleAlert];
        
        [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        
        [self presentViewController:alert animated:YES completion:nil];
        return;
    }
    
    NSString *desc = self.descTextView.text;
    NSString *name = self.nameTextField.text;
    
    TaskPriority priority;
        switch (self.prioritySegmentControl.selectedSegmentIndex) {
            case 0: priority = TaskPriorityLow;   break;
            case 1: priority = TaskPriorityMed;    break;
            case 2: priority = TaskPriorityHigh;    break;
            default: priority = TaskPriorityMed;   break;
        }

    // Don't save the placeholder text as actual content
    if ([desc isEqualToString:@"Enter task description..."] || desc.length == 0) {
        desc = @"";
    }

    Task *task = [[Task alloc] init];
    task.desc = desc;
    task.name = name;
    task.priority = priority;
    task.creationDate = [NSDate date];
    task.status = TaskStatusTodo;
    
    [self.delegate addTaskToLocalDatabase:task];
    
    [self.navigationController popViewControllerAnimated:YES];
    
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    // Description TextView UI Section
    self.descTextView.delegate = self;
    self.descTextView.text     = @"Enter task description...";
    self.descTextView.textColor = [UIColor lightGrayColor]; // placeholder color
    self.descTextView.layer.borderColor = [UIColor lightGrayColor].CGColor;
    self.descTextView.layer.borderWidth = 1.0;
    self.descTextView.layer.cornerRadius = 8.0;
    
    // Default to Medium
    self.prioritySegmentControl.selectedSegmentIndex = 1;
}

// Clear placeholder when user taps in
- (void)textViewDidBeginEditing:(UITextView *)textView {
    if ([textView.text isEqualToString:@"Enter task description..."]) {
        textView.text      = @"";
        textView.textColor = [UIColor labelColor];
    }
}

// Restore placeholder if user leaves it empty
- (void)textViewDidEndEditing:(UITextView *)textView {
    if ([textView.text isEqualToString:@""]) {
        textView.text      = @"Enter task description...";
        textView.textColor = [UIColor lightGrayColor];
    }
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
