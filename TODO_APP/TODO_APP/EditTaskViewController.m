//
//  EditTaskViewController.m
//  TODO_APP
//
//  Created by Youssef Abd El-Fatah on 27/04/2026.
//

#import "EditTaskViewController.h"
#import "EditTaskProtocol.h"

@interface EditTaskViewController () <UITextViewDelegate>

@property (weak, nonatomic) IBOutlet UITextField *titleTextField;
@property (weak, nonatomic) IBOutlet UITextView *descTextView;
@property (weak, nonatomic) IBOutlet UISegmentedControl *prioritySegmentControl;
@property (weak, nonatomic) IBOutlet UISegmentedControl *statusSegmentControl;

@end

@implementation EditTaskViewController


- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    self.descTextView.delegate = self;

    // Style the text view
    self.descTextView.layer.borderColor  = [UIColor lightGrayColor].CGColor;
    self.descTextView.layer.borderWidth  = 1.0;
    self.descTextView.layer.cornerRadius = 8.0;
    
    [self populateFields];
    [self setupEditButton];
    [self setEditingMode:NO];
}


-(void) saveChanges {
    
    // Apply edits to the task object
    self.task.name = self.titleTextField.text;
    self.task.desc = self.descTextView.text;

    switch (self.statusSegmentControl.selectedSegmentIndex) {
        case 0: self.task.status = TaskStatusTodo;       break;
        case 1: self.task.status = TaskStatusInProgress; break;
        case 2: self.task.status = TaskStatusDone;       break;
    }

    switch (self.prioritySegmentControl.selectedSegmentIndex) {
        case 0: self.task.priority = TaskPriorityLow; break;
        case 1: self.task.priority = TaskPriorityMed;  break;
        case 2: self.task.priority = TaskPriorityHigh;  break;
    }

    [self.delegate editTask:self.task];

    [self.navigationController popViewControllerAnimated:YES];
}



- (void)populateFields {
    self.titleTextField.text = self.task.name;
    self.descTextView.text   = self.task.desc;
    self.descTextView.textColor = [UIColor labelColor];

    switch (self.task.status) {
        case TaskStatusTodo:
            self.statusSegmentControl.selectedSegmentIndex   = 0;
            break;
        case TaskStatusInProgress:
            self.statusSegmentControl.selectedSegmentIndex   = 1;
            [self.statusSegmentControl setEnabled:NO forSegmentAtIndex:0];
            break;
        case TaskStatusDone:
            self.statusSegmentControl.selectedSegmentIndex   = 2;
            [self.statusSegmentControl setEnabled:NO forSegmentAtIndex:0];
            [self.statusSegmentControl setEnabled:NO forSegmentAtIndex:1];
            break;
    }

    switch (self.task.priority) {
        case TaskPriorityLow: self.prioritySegmentControl.selectedSegmentIndex = 0; break;
        case TaskPriorityMed:  self.prioritySegmentControl.selectedSegmentIndex = 1; break;
        case TaskPriorityHigh:  self.prioritySegmentControl.selectedSegmentIndex = 2; break;
    }
    
    // Lock fields if task is Done
    if (self.task.status == TaskStatusDone) {
        self.titleTextField.enabled    = NO;
        self.descTextView.editable     = NO;
        self.prioritySegmentControl.enabled = NO;
        self.titleTextField.textColor  = [UIColor lightGrayColor];
        self.descTextView.textColor    = [UIColor lightGrayColor];
        self.titleTextField.backgroundColor = [UIColor systemGray5Color];
        self.descTextView.backgroundColor   = [UIColor systemGray5Color];
            
    } else {
        self.titleTextField.enabled    = YES;
        self.descTextView.editable     = YES;
        self.prioritySegmentControl.enabled = YES;
        self.titleTextField.textColor  = [UIColor labelColor];
        self.descTextView.textColor    = [UIColor labelColor];
        self.titleTextField.backgroundColor = [UIColor systemBackgroundColor];
        self.descTextView.backgroundColor   = [UIColor systemBackgroundColor];
        self.navigationItem.prompt = nil;
    }
}

- (void)setupEditButton {
    // Don't show edit button at all if task is Done
    if (self.task.status == TaskStatusDone) {
        self.navigationItem.rightBarButtonItem = nil;
        self.navigationItem.prompt = @"Completed tasks cannot be edited.";
        return;
    }

    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc]
        initWithTitle:@"Edit"
                style:UIBarButtonItemStylePlain
               target:self
               action:@selector(tappedEditButton)];
}



- (void)tappedEditButton {
    BOOL isCurrentlyEditing = self.titleTextField.enabled;

    if (isCurrentlyEditing) {
        // They are in edit mode and pressed "Save"
        [self confirmSave];
    } else {
        // They are in view mode and pressed "Edit"
        [self setEditingMode:YES];
    }
}



- (void)setEditingMode:(BOOL)editing {
    if (editing) {
        // ─── Edit Mode ─────────────────────────────
        self.title = @"Edit Task";
        self.navigationItem.rightBarButtonItem.title = @"Save";

        self.titleTextField.enabled         = YES;
        self.descTextView.editable          = YES;
        self.prioritySegmentControl.enabled = YES;
        self.titleTextField.backgroundColor = [UIColor systemBackgroundColor];
        self.descTextView.backgroundColor   = [UIColor systemBackgroundColor];
        self.titleTextField.textColor       = [UIColor labelColor];
        self.descTextView.textColor         = [UIColor labelColor];

        // Add cancel button when in edit mode
        self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc]
            initWithTitle:@"Cancel"
                    style:UIBarButtonItemStylePlain
                   target:self
                   action:@selector(tappedCancel)];

    } else {
        // View Details Mode
        self.title = @"Task Details";
        self.navigationItem.rightBarButtonItem.title = @"Edit";

        self.titleTextField.enabled         = NO;
        self.descTextView.editable          = NO;
        self.prioritySegmentControl.enabled = NO;
        self.statusSegmentControl.enabled   = NO;
        self.titleTextField.backgroundColor = [UIColor systemGray6Color];
        self.descTextView.backgroundColor   = [UIColor systemGray6Color];
        self.titleTextField.textColor       = [UIColor labelColor];
        self.descTextView.textColor         = [UIColor labelColor];

        // Remove cancel button in view mode
        self.navigationItem.leftBarButtonItem = nil;
    }

    // Status segment — always respect the progression rule
    [self applyStatusRestrictions];
}



- (void)confirmSave {
    if (self.titleTextField.text.length == 0) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Missing Title" message:@"Please enter a task title." preferredStyle:UIAlertControllerStyleAlert];
        
        [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        
        [self presentViewController:alert animated:YES completion:nil];
        return;
    }

    UIAlertController *alert = [UIAlertController
        alertControllerWithTitle:@"Save Changes"
                         message:@"Are you sure you want to save these changes?"
                  preferredStyle:UIAlertControllerStyleAlert];

    [alert addAction:[UIAlertAction
        actionWithTitle:@"Save"
                  style:UIAlertActionStyleDefault
                handler:^(UIAlertAction *action) {
                    [self saveChanges];
                }]];

    [alert addAction:[UIAlertAction
        actionWithTitle:@"Cancel"
                  style:UIAlertActionStyleCancel
                handler:nil]];

    [self presentViewController:alert animated:YES completion:nil];
}



- (void)tappedCancel {
    // Reset fields to original task data
    [self populateFields];
    [self setEditingMode:NO];
}



- (void)applyStatusRestrictions {
    BOOL isEditing = self.titleTextField.enabled;

    // If not in edit mode, disable status entirely
    if (!isEditing) {
        self.statusSegmentControl.enabled = NO;
        return;
    }

    // In edit mode, apply progression rules
    self.statusSegmentControl.enabled = YES;
    switch (self.task.status) {
        case TaskStatusTodo:
            [self.statusSegmentControl setEnabled:YES forSegmentAtIndex:0];
            [self.statusSegmentControl setEnabled:YES forSegmentAtIndex:1];
            [self.statusSegmentControl setEnabled:YES forSegmentAtIndex:2];
            break;
        case TaskStatusInProgress:
            [self.statusSegmentControl setEnabled:NO  forSegmentAtIndex:0];
            [self.statusSegmentControl setEnabled:YES forSegmentAtIndex:1];
            [self.statusSegmentControl setEnabled:YES forSegmentAtIndex:2];
            break;
        case TaskStatusDone:
            self.statusSegmentControl.enabled = NO;
            break;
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
