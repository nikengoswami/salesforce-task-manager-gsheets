public with sharing class TaskController {

    @AuraEnabled(cacheable=true)
    public static List<Task> getTasks() {
        try {
            return [
                SELECT Id, Subject, Description, Status, ActivityDate,
                       OwnerId, Owner.Name, CreatedDate, LastModifiedDate
                FROM Task
                ORDER BY CreatedDate DESC
                LIMIT 100
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving tasks: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static Task createTask(String subject, String description, String status, Date dueDate, String ownerId) {
        try {
            Task newTask = new Task(
                Subject = subject,
                Description = description,
                Status = status,
                ActivityDate = dueDate,
                OwnerId = String.isNotBlank(ownerId) ? ownerId : UserInfo.getUserId()
            );
            insert newTask;

            // Query to get the full task with Owner name
            return [
                SELECT Id, Subject, Description, Status, ActivityDate,
                       OwnerId, Owner.Name, CreatedDate, LastModifiedDate
                FROM Task
                WHERE Id = :newTask.Id
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error creating task: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static Task updateTask(String taskId, String subject, String description, String status, Date dueDate, String ownerId) {
        try {
            Task taskToUpdate = [SELECT Id FROM Task WHERE Id = :taskId LIMIT 1];
            taskToUpdate.Subject = subject;
            taskToUpdate.Description = description;
            taskToUpdate.Status = status;
            taskToUpdate.ActivityDate = dueDate;
            if (String.isNotBlank(ownerId)) {
                taskToUpdate.OwnerId = ownerId;
            }

            update taskToUpdate;

            // Query to get the updated task with Owner name
            return [
                SELECT Id, Subject, Description, Status, ActivityDate,
                       OwnerId, Owner.Name, CreatedDate, LastModifiedDate
                FROM Task
                WHERE Id = :taskId
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error updating task: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static void deleteTask(String taskId) {
        try {
            Task taskToDelete = [SELECT Id FROM Task WHERE Id = :taskId LIMIT 1];
            delete taskToDelete;
        } catch (Exception e) {
            throw new AuraHandledException('Error deleting task: ' + e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<String> getTaskStatusOptions() {
        List<String> statusOptions = new List<String>();
        Schema.DescribeFieldResult fieldResult = Task.Status.getDescribe();
        List<Schema.PicklistEntry> picklistValues = fieldResult.getPicklistValues();

        for(Schema.PicklistEntry entry : picklistValues) {
            statusOptions.add(entry.getValue());
        }

        return statusOptions;
    }

    @AuraEnabled(cacheable=true)
    public static List<User> getActiveUsers() {
        try {
            return [
                SELECT Id, Name
                FROM User
                WHERE IsActive = true
                ORDER BY Name
                LIMIT 50
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error retrieving users: ' + e.getMessage());
        }
    }
}
