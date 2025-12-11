@isTest
private class TaskTriggerHandlerTest {

    @testSetup
    static void setupTestData() {
        // Create custom setting for Google Sheets configuration
        GoogleSheetsConfig__c config = new GoogleSheetsConfig__c();
        config.SpreadsheetId__c = 'test-spreadsheet-id';
        config.SheetName__c = 'Tasks';
        config.AccessToken__c = 'test-access-token';
        insert config;
    }

    @isTest
    static void testTaskInsertTrigger() {
        // Set up mock response
        Test.setMock(HttpCalloutMock.class, new GoogleSheetsMockSuccess());

        Test.startTest();
        Task newTask = new Task(
            Subject = 'Test Task',
            Description = 'Test Description',
            Status = 'Not Started',
            ActivityDate = Date.today()
        );
        insert newTask;
        Test.stopTest();

        // Verify task was created
        Task insertedTask = [SELECT Id, Subject FROM Task WHERE Id = :newTask.Id];
        System.assertEquals('Test Task', insertedTask.Subject, 'Task should be inserted');
    }

    @isTest
    static void testTaskUpdateTrigger() {
        // Set up mock response
        Test.setMock(HttpCalloutMock.class, new GoogleSheetsMockSuccess());

        // Create a task first
        Task testTask = new Task(
            Subject = 'Original Subject',
            Description = 'Original Description',
            Status = 'Not Started',
            ActivityDate = Date.today()
        );
        insert testTask;

        Test.startTest();
        testTask.Subject = 'Updated Subject';
        testTask.Status = 'In Progress';
        update testTask;
        Test.stopTest();

        // Verify task was updated
        Task updatedTask = [SELECT Id, Subject, Status FROM Task WHERE Id = :testTask.Id];
        System.assertEquals('Updated Subject', updatedTask.Subject, 'Subject should be updated');
        System.assertEquals('In Progress', updatedTask.Status, 'Status should be updated');
    }

    @isTest
    static void testTaskUpdateWithNoRelevantChanges() {
        // Set up mock response
        Test.setMock(HttpCalloutMock.class, new GoogleSheetsMockSuccess());

        // Create a task first
        Task testTask = new Task(
            Subject = 'Test Subject',
            Description = 'Test Description',
            Status = 'Not Started',
            ActivityDate = Date.today(),
            Priority = 'Normal'
        );
        insert testTask;

        Test.startTest();
        // Update a field that doesn't trigger sync
        testTask.Priority = 'High';
        update testTask;
        Test.stopTest();

        // Verify task was updated
        Task updatedTask = [SELECT Id, Priority FROM Task WHERE Id = :testTask.Id];
        System.assertEquals('High', updatedTask.Priority, 'Priority should be updated');
    }

    @isTest
    static void testMultipleTaskInserts() {
        // Set up mock response
        Test.setMock(HttpCalloutMock.class, new GoogleSheetsMockSuccess());

        Test.startTest();
        List<Task> tasks = new List<Task>();
        for (Integer i = 0; i < 5; i++) {
            tasks.add(new Task(
                Subject = 'Test Task ' + i,
                Status = 'Not Started',
                ActivityDate = Date.today()
            ));
        }
        insert tasks;
        Test.stopTest();

        // Verify all tasks were created
        List<Task> insertedTasks = [SELECT Id FROM Task];
        System.assertEquals(5, insertedTasks.size(), 'All tasks should be inserted');
    }

    // Mock class for successful responses
    private class GoogleSheetsMockSuccess implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);

            if (req.getMethod() == 'GET') {
                Map<String, Object> responseBody = new Map<String, Object>();
                List<Object> values = new List<Object>();
                responseBody.put('values', values);
                res.setBody(JSON.serialize(responseBody));
            } else {
                res.setBody('{"updatedCells": 6}');
            }

            return res;
        }
    }
}
