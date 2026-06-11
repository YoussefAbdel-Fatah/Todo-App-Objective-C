# 📝 iOS Todo & Task Manager

A robust, locally-persisted task management iOS application built with Objective-C and UIKit. This app goes beyond a simple checklist by implementing priority tracking, advanced segmented filtering, and a strict state machine for task progression.

## ✨ Features

### 📋 Core Task Management
* **Create Tasks:** Add new tasks with a title, description, priority level (High, Medium, Low), and an automatically generated creation date.
* **Priority Visuals:** Distinct, custom icons represent each priority level at a glance.
* **Task Details:** Dedicated screens to view comprehensive details of any task.
* **Edit & Delete:** Full control to modify or remove tasks, featuring an explicit user confirmation prompt before saving edits to prevent accidental changes.

### 🔄 State Machine Progression
Tasks follow a strict, one-way progression flow to maintain logical task management:
* `To-Do` ➡️ `In Progress` ➡️ `Done`
* *Logic enforced:* "In Progress" tasks cannot revert to "To-Do", and "Done" tasks cannot revert to "In Progress".

### 🔍 Search & Filtering
* **Dynamic Search:** Search tasks by name in real-time. Features a custom, user-friendly "Empty State" UI when no results match.
* **Segmented Control:** Quickly filter the task list by status: `All`, `To-Do`, `In Progress`, and `Done`.
* **Priority Grouping:** When sorting by `Priority`, tasks are automatically divided into distinct UI sections (High, Medium, Low) for clean data presentation.

### 💾 Data Persistence
* **Local Storage:** All tasks, state changes, and edits are saved locally, ensuring immediate access to data upon app launch without requiring an internet connection.

---

## 🛠 Tech Stack

* **Language:** Objective-C
* **UI Framework:** UIKit (Auto Layout)
* **Data Persistence:** NSUserDefaults / Local Storage
* **Architecture:** Custom State Machine Logic
