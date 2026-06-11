//
//  TaskCellTableViewCell.m
//  TODO_APP
//
//  Created by Youssef Abd El-Fatah on 28/04/2026.
//

#import "TaskCell.h"

@implementation TaskCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (void)configureWithTask:(Task *)task {
    // Name
    self.nameLabel.text = task.name;
    self.nameLabel.font = [UIFont boldSystemFontOfSize:16];

    // Description
    self.descLabel.text      = task.desc.length > 0 ? task.desc : @"No description";
    self.descLabel.textColor = [UIColor lightGrayColor];
    self.descLabel.font      = [UIFont systemFontOfSize:13];

    // Date
    NSDateFormatter *formatter  = [[NSDateFormatter alloc] init];
    formatter.dateFormat        = @"MMM dd, yyyy";
    self.dateLabel.text         = [formatter stringFromDate:task.creationDate];
    self.dateLabel.textColor    = [UIColor lightGrayColor];
    self.dateLabel.font         = [UIFont systemFontOfSize:12];

    // Priority image
    self.priorityImageView.image = [self priorityImage:task.priority];

    // Status badge
    [self configureStatusLabel:task.status];

    // Priority badge
    [self configurePriorityLabel:task.priority];
}

// ─── Status Badge ─────────────────────────────────────────────
- (void)configureStatusLabel:(TaskStatus)status {
    self.statusLabel.layer.cornerRadius = 8;
    self.statusLabel.layer.masksToBounds = YES;
    self.statusLabel.textColor = [UIColor whiteColor];
    self.statusLabel.font      = [UIFont systemFontOfSize:11];
    self.statusLabel.textAlignment = NSTextAlignmentCenter;

    switch (status) {
        case TaskStatusTodo:
            self.statusLabel.text            = @" To Do ";
            self.statusLabel.backgroundColor = [UIColor systemBlueColor];
            break;
        case TaskStatusInProgress:
            self.statusLabel.text            = @" In Progress ";
            self.statusLabel.backgroundColor = [UIColor systemOrangeColor];
            break;
        case TaskStatusDone:
            self.statusLabel.text            = @" Done ";
            self.statusLabel.backgroundColor = [UIColor systemGreenColor];
            break;
    }
}

// ─── Priority Badge ───────────────────────────────────────────
- (void)configurePriorityLabel:(TaskPriority)priority {
    self.priorityLabel.layer.cornerRadius  = 8;
    self.priorityLabel.layer.masksToBounds = YES;
    self.priorityLabel.textColor           = [UIColor whiteColor];
    self.priorityLabel.font                = [UIFont systemFontOfSize:11];
    self.priorityLabel.textAlignment       = NSTextAlignmentCenter;

    switch (priority) {
        case TaskPriorityHigh:
            self.priorityLabel.text            = @" High ";
            self.priorityLabel.backgroundColor = [UIColor systemRedColor];
            break;
        case TaskPriorityMed:
            self.priorityLabel.text            = @" Medium ";
            self.priorityLabel.backgroundColor = [UIColor systemYellowColor];
            break;
        case TaskPriorityLow:
            self.priorityLabel.text            = @" Low ";
            self.priorityLabel.backgroundColor = [UIColor systemGreenColor];
            break;
    }
}

// ─── Priority Image ───────────────────────────────────────────
- (UIImage *)priorityImage:(TaskPriority)priority {
    switch (priority) {
        case TaskPriorityHigh:   return [UIImage imageNamed:@"high_priority"];
        case TaskPriorityMed:    return [UIImage imageNamed:@"medium_priority"];
        case TaskPriorityLow:    return [UIImage imageNamed:@"low_priority"];
    }
}

@end
