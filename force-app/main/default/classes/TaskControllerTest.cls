@isTest
private class TaskControllerTest {

    @testSetup
    static void setupTestData() {
        // Create test tasks
        List<Task> testTasks = new List<Task>();
        for (Integer i = 0; i < 5; i++) {
            testTasks.add(new Task(
                Subject = 'Test Task ' + i,
                Description = 'Test Description ' + i,
                Status = 'Not Started',
                ActivityDate = Date.today().addDays(i)
            ));
        }
        insert testTasks;
    }

    @isTest
    static void testGetTasks() {
        Test.startTest();
        List<Task> tasks = TaskController.getTasks();
        Test.stopTest();

        System.assertEquals(5, tasks.size(), 'Should retrieve 5 tasks');
        System.assertNotEquals(null, tasks[0].Subject, 'Task should have a subject');
    }

    @isTest
    static void testCreateTask() {
        Test.startTest();
        Task newTask = TaskController.createTask(
            'New Task',
            'New Description',
            'In Progress',
            Date.today().addDays(7),
            null
        );
        Test.stopTest();

        System.assertNotEquals(null, newTask, 'Task should be created');
        System.assertEquals('New Task', newTask.Subject, 'Subject should match');
        System.assertEquals('In Progress', newTask.Status, 'Status should match');

        // Verify task was inserted
        List<Task> tasks = [SELECT Id FROM Task WHERE Subject = 'New Task'];
        System.assertEquals(1, tasks.size(), 'Task should be in database');
    }

    @isTest
    static void testUpdateTask() {
        Task testTask = [SELECT Id FROM Task LIMIT 1];

        Test.startTest();
        Task updatedTask = TaskController.updateTask(
            testTask.Id,
            'Updated Subject',
            'Updated Description',
            'Completed',
            Date.today().addDays(10),
            null
        );
        Test.stopTest();

        System.assertEquals('Updated Subject', updatedTask.Subject, 'Subject should be updated');
        System.assertEquals('Completed', updatedTask.Status, 'Status should be updated');

        // Verify in database
        Task dbTask = [SELECT Subject, Status FROM Task WHERE Id = :testTask.Id];
        System.assertEquals('Updated Subject', dbTask.Subject, 'Subject should be updated in DB');
        System.assertEquals('Completed', dbTask.Status, 'Status should be updated in DB');
    }

    @isTest
    static void testDeleteTask() {
        Task testTask = [SELECT Id FROM Task LIMIT 1];
        Id taskId = testTask.Id;

        Test.startTest();
        TaskController.deleteTask(taskId);
        Test.stopTest();

        // Verify task was deleted
        List<Task> tasks = [SELECT Id FROM Task WHERE Id = :taskId];
        System.assertEquals(0, tasks.size(), 'Task should be deleted');
    }

    @isTest
    static void testGetTaskStatusOptions() {
        Test.startTest();
        List<String> statusOptions = TaskController.getTaskStatusOptions();
        Test.stopTest();

        System.assertNotEquals(null, statusOptions, 'Status options should not be null');
        System.assert(statusOptions.size() > 0, 'Should have at least one status option');
    }

    @isTest
    static void testCreateTaskWithOwner() {
        User testUser = [SELECT Id FROM User WHERE IsActive = true LIMIT 1];

        Test.startTest();
        Task newTask = TaskController.createTask(
            'Task with Owner',
            'Description',
            'In Progress',
            Date.today(),
            testUser.Id
        );
        Test.stopTest();

        System.assertNotEquals(null, newTask, 'Task should be created');
        System.assertEquals(testUser.Id, newTask.OwnerId, 'Owner should be set correctly');
    }

    @isTest
    static void testUpdateTaskNotFound() {
        Boolean exceptionThrown = false;

        Test.startTest();
        try {
            // Try to update non-existent task
            TaskController.updateTask('001000000000000', 'Subject', 'Description', 'Status', Date.today(), null);
        } catch (Exception e) {
            exceptionThrown = true;
        }
        Test.stopTest();

        System.assert(exceptionThrown, 'Exception should be thrown for non-existent task');
    }

    @isTest
    static void testGetActiveUsers() {
        Test.startTest();
        List<User> users = TaskController.getActiveUsers();
        Test.stopTest();

        System.assertNotEquals(null, users, 'Users list should not be null');
        System.assert(users.size() > 0, 'Should have at least one active user');
    }
}
