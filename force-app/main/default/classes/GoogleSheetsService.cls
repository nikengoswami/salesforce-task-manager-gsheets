public class GoogleSheetsService {

    private static final String SHEETS_API_ENDPOINT = 'https://sheets.googleapis.com/v4/spreadsheets/';

    public class GoogleSheetsException extends Exception {}

    // Method to append a new row to Google Sheets
    @Future(callout=true)
    public static void appendTaskToSheet(String taskId, String subject, String description,
                                          String status, String dueDate, String ownerName) {
        try {
            // Get configuration from Custom Metadata or Custom Settings
            GoogleSheetsConfig__c config = GoogleSheetsConfig__c.getOrgDefaults();

            if (config == null || String.isBlank(config.SpreadsheetId__c) ||
                String.isBlank(config.AccessToken__c)) {
                System.debug('Google Sheets configuration not found or incomplete');
                return;
            }

            String spreadsheetId = config.SpreadsheetId__c;
            String range = config.SheetName__c + '!A:F'; // A to F columns
            String accessToken = config.AccessToken__c;

            // Prepare the values to append
            List<List<String>> values = new List<List<String>>();
            values.add(new List<String>{
                taskId,
                subject != null ? subject : '',
                description != null ? description : '',
                status != null ? status : '',
                dueDate != null ? dueDate : '',
                ownerName != null ? ownerName : ''
            });

            // Create request body
            Map<String, Object> requestBody = new Map<String, Object>();
            requestBody.put('values', values);

            // Make the API call
            HttpRequest req = new HttpRequest();
            req.setEndpoint(SHEETS_API_ENDPOINT + spreadsheetId + '/values/' +
                           EncodingUtil.urlEncode(range, 'UTF-8') + ':append?valueInputOption=RAW');
            req.setMethod('POST');
            req.setHeader('Authorization', 'Bearer ' + accessToken);
            req.setHeader('Content-Type', 'application/json');
            req.setBody(JSON.serialize(requestBody));
            req.setTimeout(120000);

            Http http = new Http();
            HttpResponse res = http.send(req);

            if (res.getStatusCode() != 200) {
                System.debug('Error appending to Google Sheets: ' + res.getBody());
                logError('Append', taskId, res.getStatusCode(), res.getBody());
            } else {
                System.debug('Successfully appended task to Google Sheets: ' + taskId);
            }
        } catch (Exception e) {
            System.debug('Exception in appendTaskToSheet: ' + e.getMessage());
            logError('Append', taskId, 0, e.getMessage());
        }
    }

    // Method to update an existing row in Google Sheets
    @Future(callout=true)
    public static void updateTaskInSheet(String taskId, String subject, String description,
                                          String status, String dueDate, String ownerName) {
        try {
            GoogleSheetsConfig__c config = GoogleSheetsConfig__c.getOrgDefaults();

            if (config == null || String.isBlank(config.SpreadsheetId__c) ||
                String.isBlank(config.AccessToken__c)) {
                System.debug('Google Sheets configuration not found or incomplete');
                return;
            }

            String spreadsheetId = config.SpreadsheetId__c;
            String sheetName = config.SheetName__c;
            String accessToken = config.AccessToken__c;

            // First, find the row with the matching Task ID
            Integer rowIndex = findTaskRow(spreadsheetId, sheetName, taskId, accessToken);

            if (rowIndex == null) {
                // If task not found, append it instead
                System.debug('Task not found in sheet, appending instead');
                appendTaskToSheet(taskId, subject, description, status, dueDate, ownerName);
                return;
            }

            // Update the specific row
            String range = sheetName + '!A' + rowIndex + ':F' + rowIndex;

            List<List<String>> values = new List<List<String>>();
            values.add(new List<String>{
                taskId,
                subject != null ? subject : '',
                description != null ? description : '',
                status != null ? status : '',
                dueDate != null ? dueDate : '',
                ownerName != null ? ownerName : ''
            });

            Map<String, Object> requestBody = new Map<String, Object>();
            requestBody.put('values', values);

            HttpRequest req = new HttpRequest();
            req.setEndpoint(SHEETS_API_ENDPOINT + spreadsheetId + '/values/' +
                           EncodingUtil.urlEncode(range, 'UTF-8') + '?valueInputOption=RAW');
            req.setMethod('PUT');
            req.setHeader('Authorization', 'Bearer ' + accessToken);
            req.setHeader('Content-Type', 'application/json');
            req.setBody(JSON.serialize(requestBody));
            req.setTimeout(120000);

            Http http = new Http();
            HttpResponse res = http.send(req);

            if (res.getStatusCode() != 200) {
                System.debug('Error updating Google Sheets: ' + res.getBody());
                logError('Update', taskId, res.getStatusCode(), res.getBody());
            } else {
                System.debug('Successfully updated task in Google Sheets: ' + taskId);
            }
        } catch (Exception e) {
            System.debug('Exception in updateTaskInSheet: ' + e.getMessage());
            logError('Update', taskId, 0, e.getMessage());
        }
    }

    // Helper method to find the row index of a task by ID
    private static Integer findTaskRow(String spreadsheetId, String sheetName,
                                       String taskId, String accessToken) {
        try {
            String range = sheetName + '!A:A'; // Search in column A (Task ID column)

            HttpRequest req = new HttpRequest();
            req.setEndpoint(SHEETS_API_ENDPOINT + spreadsheetId + '/values/' +
                           EncodingUtil.urlEncode(range, 'UTF-8'));
            req.setMethod('GET');
            req.setHeader('Authorization', 'Bearer ' + accessToken);
            req.setTimeout(120000);

            Http http = new Http();
            HttpResponse res = http.send(req);

            if (res.getStatusCode() == 200) {
                Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                List<Object> values = (List<Object>) responseMap.get('values');

                if (values != null) {
                    for (Integer i = 0; i < values.size(); i++) {
                        List<Object> row = (List<Object>) values[i];
                        if (row != null && row.size() > 0 && row[0] == taskId) {
                            return i + 1; // Sheet rows are 1-indexed
                        }
                    }
                }
            }
        } catch (Exception e) {
            System.debug('Exception in findTaskRow: ' + e.getMessage());
        }
        return null;
    }

    // Log errors for debugging
    private static void logError(String operation, String taskId, Integer statusCode, String message) {
        System.debug(LoggingLevel.ERROR,
                    'Google Sheets ' + operation + ' Error - Task: ' + taskId +
                    ', Status: ' + statusCode + ', Message: ' + message);
    }
}
