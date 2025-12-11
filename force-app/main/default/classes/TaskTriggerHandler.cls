public class TaskTriggerHandler {

    public static void handleAfterInsert(List<Task> newTasks) {
        for (Task t : newTasks) {
            syncTaskToGoogleSheets(t, true);
        }
    }

    public static void handleAfterUpdate(List<Task> newTasks, Map<Id, Task> oldTasksMap) {
        for (Task t : newTasks) {
            Task oldTask = oldTasksMap.get(t.Id);

            // Check if relevant fields changed
            if (hasRelevantFieldsChanged(t, oldTask)) {
                syncTaskToGoogleSheets(t, false);
            }
        }
    }

    private static Boolean hasRelevantFieldsChanged(Task newTask, Task oldTask) {
        return newTask.Subject != oldTask.Subject ||
               newTask.Description != oldTask.Description ||
               newTask.Status != oldTask.Status ||
               newTask.ActivityDate != oldTask.ActivityDate ||
               newTask.OwnerId != oldTask.OwnerId;
    }

    private static void syncTaskToGoogleSheets(Task t, Boolean isInsert) {
        // Format the due date
        String dueDateStr = '';
        if (t.ActivityDate != null) {
            dueDateStr = String.valueOf(t.ActivityDate);
        }

        // Get owner name (requires a query if not already available)
        String ownerName = '';
        try {
            User owner = [SELECT Name FROM User WHERE Id = :t.OwnerId LIMIT 1];
            ownerName = owner.Name;
        } catch (Exception e) {
            System.debug('Could not retrieve owner name: ' + e.getMessage());
        }

        if (isInsert) {
            GoogleSheetsService.appendTaskToSheet(
                t.Id,
                t.Subject,
                t.Description,
                t.Status,
                dueDateStr,
                ownerName
            );
        } else {
            GoogleSheetsService.updateTaskInSheet(
                t.Id,
                t.Subject,
                t.Description,
                t.Status,
                dueDateStr,
                ownerName
            );
        }
    }
}
