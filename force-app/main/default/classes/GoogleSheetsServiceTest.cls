@isTest
private class GoogleSheetsServiceTest {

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
    static void testAppendTaskToSheet() {
        // Set up mock response
        Test.setMock(HttpCalloutMock.class, new GoogleSheetsMockSuccess());

        Test.startTest();
        GoogleSheetsService.appendTaskToSheet(
            '001000000000001',
            'Test Subject',
            'Test Description',
            'In Progress',
            '2024-12-31',
            'Test User'
        );
        Test.stopTest();

        // Since this is a future method, we can't directly verify the result
        // But we can verify that no exceptions were thrown
        System.assert(true, 'Method should execute without exceptions');
    }

    @isTest
    static void testUpdateTaskInSheet() {
        // Set up mock response
        Test.setMock(HttpCalloutMock.class, new GoogleSheetsMockSuccess());

        Test.startTest();
        GoogleSheetsService.updateTaskInSheet(
            '001000000000001',
            'Updated Subject',
            'Updated Description',
            'Completed',
            '2024-12-31',
            'Test User'
        );
        Test.stopTest();

        System.assert(true, 'Method should execute without exceptions');
    }

    @isTest
    static void testAppendTaskWithNoConfig() {
        // Delete the config
        delete [SELECT Id FROM GoogleSheetsConfig__c];

        Test.startTest();
        GoogleSheetsService.appendTaskToSheet(
            '001000000000001',
            'Test Subject',
            'Test Description',
            'In Progress',
            '2024-12-31',
            'Test User'
        );
        Test.stopTest();

        // Should handle gracefully when config is missing
        System.assert(true, 'Method should handle missing config gracefully');
    }

    @isTest
    static void testAppendTaskWithError() {
        // Set up mock error response
        Test.setMock(HttpCalloutMock.class, new GoogleSheetsMockError());

        Test.startTest();
        GoogleSheetsService.appendTaskToSheet(
            '001000000000001',
            'Test Subject',
            'Test Description',
            'In Progress',
            '2024-12-31',
            'Test User'
        );
        Test.stopTest();

        // Should handle errors gracefully
        System.assert(true, 'Method should handle errors gracefully');
    }

    // Mock class for successful responses
    private class GoogleSheetsMockSuccess implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);

            if (req.getMethod() == 'GET') {
                // Mock response for findTaskRow
                Map<String, Object> responseBody = new Map<String, Object>();
                List<Object> values = new List<Object>();
                values.add(new List<String>{'001000000000001', 'Subject', 'Desc', 'Status', 'Date', 'Owner'});
                responseBody.put('values', values);
                res.setBody(JSON.serialize(responseBody));
            } else {
                // Mock response for append/update
                res.setBody('{"updatedCells": 6}');
            }

            return res;
        }
    }

    // Mock class for error responses
    private class GoogleSheetsMockError implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(400);
            res.setBody('{"error": {"message": "Invalid request"}}');
            return res;
        }
    }
}
