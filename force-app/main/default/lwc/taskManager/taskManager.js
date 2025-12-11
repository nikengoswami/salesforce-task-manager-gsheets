import { LightningElement, wire, track } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getTasks from '@salesforce/apex/TaskController.getTasks';
import createTask from '@salesforce/apex/TaskController.createTask';
import updateTask from '@salesforce/apex/TaskController.updateTask';
import deleteTask from '@salesforce/apex/TaskController.deleteTask';
import getTaskStatusOptions from '@salesforce/apex/TaskController.getTaskStatusOptions';
import getActiveUsers from '@salesforce/apex/TaskController.getActiveUsers';

export default class TaskManager extends LightningElement {
    @track isModalOpen = false;
    @track isEditMode = false;
    @track isLoading = false;
    @track errorMessage = '';

    @track taskId = '';
    @track taskSubject = '';
    @track taskDescription = '';
    @track taskStatus = 'Not Started';
    @track taskDueDate = '';
    @track taskOwnerId = '';

    @track statusOptions = [];
    @track ownerOptions = [];
    tasks;

    @wire(getTasks)
    wiredTasks(result) {
        this.tasks = result;
        if (result.data) {
            // Transform data to include Owner name
            this.tasks = {
                ...result,
                data: result.data.map(task => ({
                    ...task,
                    OwnerName: task.Owner?.Name || 'N/A'
                }))
            };
        }
    }

    @wire(getTaskStatusOptions)
    wiredStatusOptions({ data, error }) {
        if (data) {
            this.statusOptions = data.map(option => ({
                label: option,
                value: option
            }));
        } else if (error) {
            this.showToast('Error', 'Failed to load status options', 'error');
        }
    }

    @wire(getActiveUsers)
    wiredOwnerOptions({ data, error }) {
        if (data) {
            this.ownerOptions = data.map(user => ({
                label: user.Name,
                value: user.Id
            }));
        } else if (error) {
            this.showToast('Error', 'Failed to load users', 'error');
        }
    }

    get modalTitle() {
        return this.isEditMode ? 'Edit Task' : 'Create Task';
    }

    handleNewTask() {
        this.isEditMode = false;
        this.resetForm();
        this.isModalOpen = true;
    }

    handleEditClick(event) {
        const taskId = event.currentTarget.value;
        const task = this.tasks.data.find(t => t.Id === taskId);
        if (task) {
            this.isEditMode = true;
            this.taskId = task.Id;
            this.taskSubject = task.Subject;
            this.taskDescription = task.Description || '';
            this.taskStatus = task.Status;
            this.taskDueDate = task.ActivityDate || '';
            this.taskOwnerId = task.OwnerId || '';
            this.isModalOpen = true;
        }
    }

    handleDeleteClick(event) {
        const taskId = event.currentTarget.value;
        if (confirm('Are you sure you want to delete this task?')) {
            this.isLoading = true;
            deleteTask({ taskId: taskId })
                .then(() => {
                    this.showToast('Success', 'Task deleted successfully', 'success');
                    return refreshApex(this.tasks);
                })
                .catch(error => {
                    this.showToast('Error', error.body.message, 'error');
                })
                .finally(() => {
                    this.isLoading = false;
                });
        }
    }

    handleSave() {
        if (!this.validateForm()) {
            return;
        }

        this.isLoading = true;
        this.errorMessage = '';

        const taskData = {
            subject: this.taskSubject,
            description: this.taskDescription,
            status: this.taskStatus,
            dueDate: this.taskDueDate || null,
            ownerId: this.taskOwnerId || null
        };

        const savePromise = this.isEditMode
            ? updateTask({ taskId: this.taskId, ...taskData })
            : createTask(taskData);

        savePromise
            .then(() => {
                this.showToast(
                    'Success',
                    `Task ${this.isEditMode ? 'updated' : 'created'} successfully`,
                    'success'
                );
                this.closeModal();
                return refreshApex(this.tasks);
            })
            .catch(error => {
                this.errorMessage = error.body.message;
                this.showToast('Error', error.body.message, 'error');
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    validateForm() {
        if (!this.taskSubject || !this.taskStatus) {
            this.errorMessage = 'Please fill in all required fields';
            return false;
        }
        return true;
    }

    closeModal() {
        this.isModalOpen = false;
        this.resetForm();
    }

    resetForm() {
        this.taskId = '';
        this.taskSubject = '';
        this.taskDescription = '';
        this.taskStatus = 'Not Started';
        this.taskDueDate = '';
        this.taskOwnerId = '';
        this.errorMessage = '';
    }

    handleSubjectChange(event) {
        this.taskSubject = event.target.value;
    }

    handleDescriptionChange(event) {
        this.taskDescription = event.target.value;
    }

    handleStatusChange(event) {
        this.taskStatus = event.target.value;
    }

    handleDueDateChange(event) {
        this.taskDueDate = event.target.value;
    }

    handleOwnerChange(event) {
        this.taskOwnerId = event.target.value;
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant
            })
        );
    }
}