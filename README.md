# Salesforce Task Manager with Google Sheets Sync

A Lightning Web Component (LWC) Task Manager that automatically syncs tasks to Google Sheets in real-time.

## Features

- **Task Management UI**: Create, edit, view, and delete tasks in a Lightning Web Component
- **Table View**: View all tasks in a responsive data table
- **Modal Forms**: User-friendly create/edit modal dialogs
- **Google Sheets Integration**: Automatic sync to Google Sheets when tasks are created or updated
- **Fields Tracked**: Subject, Description, Status, Due Date, Owner
- **Error Handling**: Robust error handling with user-friendly messages
- **Test Coverage**: Comprehensive Apex test classes with >75% coverage

## Project Structure

```
force-app/main/default/
├── classes/
│   ├── TaskController.cls                    # Apex controller for LWC
│   ├── TaskTriggerHandler.cls                # Trigger handler for Task object
│   ├── GoogleSheetsService.cls               # Service class for Google Sheets API
│   ├── TaskControllerTest.cls                # Test class for TaskController
│   ├── TaskTriggerHandlerTest.cls            # Test class for TaskTriggerHandler
│   └── GoogleSheetsServiceTest.cls           # Test class for GoogleSheetsService
├── lwc/
│   └── taskManager/                          # Lightning Web Component
│       ├── taskManager.html
│       ├── taskManager.js
│       └── taskManager.js-meta.xml
├── triggers/
│   └── TaskTrigger.trigger                   # Task trigger
└── objects/
    └── GoogleSheetsConfig__c/                # Custom Setting for Google Sheets config
```

## Setup Instructions

### 1. Prerequisites

- Salesforce Developer Edition org (or any Salesforce org)
- Salesforce CLI installed
- Google Account with access to Google Sheets
- VS Code with Salesforce Extensions (recommended)

### 2. Deploy to Salesforce

The code has already been deployed to your org. To verify:

```bash
sf org open
```

### 3. Add Task Manager Component to a Page

1. In Salesforce, click the **Setup** gear icon
2. Go to **Setup** > **User Interface** > **Lightning App Builder**
3. Click **New** to create a new Lightning Page
4. Select **App Page** and click **Next**
5. Give it a label like "Task Manager" and click **Next**
6. Choose a template and click **Finish**
7. From the components panel on the left, drag the **Task Manager** component onto the page
8. Click **Save**
9. Click **Activate** and assign it to your app
10. Click **Save** again

Alternatively, add it to your home page:
1. Navigate to **Home** in Salesforce
2. Click the **Setup** gear icon and select **Edit Page**
3. Drag the **Task Manager** component from the left panel onto the page
4. Click **Save**

### 4. Configure Google Sheets Integration

#### Step A: Create a Google Sheet

1. Go to [Google Sheets](https://sheets.google.com)
2. Create a new spreadsheet
3. Name the first sheet "Tasks" (or any name you prefer)
4. Add headers in the first row:
   - A1: Task ID
   - B1: Subject
   - C1: Description
   - D1: Status
   - E1: Due Date
   - F1: Owner
5. Copy the Spreadsheet ID from the URL:
   - URL format: `https://docs.google.com/spreadsheets/d/SPREADSHEET_ID/edit`
   - Copy the `SPREADSHEET_ID` part

#### Step B: Get Google API Credentials

**Option 1: Using Google Cloud Console (Recommended)**

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select an existing one
3. Enable the **Google Sheets API**:
   - Navigate to **APIs & Services** > **Library**
   - Search for "Google Sheets API"
   - Click **Enable**
4. Create credentials:
   - Go to **APIs & Services** > **Credentials**
   - Click **Create Credentials** > **OAuth 2.0 Client ID**
   - If prompted, configure the OAuth consent screen
   - Choose **Web application**
   - Add authorized redirect URI: `https://developers.google.com/oauthplayground`
   - Click **Create** and save the Client ID and Client Secret
5. Get Access Token using OAuth 2.0 Playground:
   - Go to [OAuth 2.0 Playground](https://developers.google.com/oauthplayground)
   - Click the settings gear icon (top right)
   - Check "Use your own OAuth credentials"
   - Enter your Client ID and Client Secret
   - In the left panel, select **Google Sheets API v4**
   - Check `https://www.googleapis.com/auth/spreadsheets`
   - Click **Authorize APIs**
   - Sign in with your Google account and grant permissions
   - Click **Exchange authorization code for tokens**
   - Copy the **Access Token** (note: tokens expire, see note below)

**Option 2: Using Service Account (For Production)**

For production use, consider using a Service Account with a refresh token mechanism. This requires additional setup but provides longer-lasting authentication.

**Important Note**: Access tokens expire after 1 hour. For production use, you should implement OAuth 2.0 refresh token flow or use a service account. For testing, you can manually refresh the token in the Custom Setting.

#### Step C: Configure Salesforce Custom Setting

1. In Salesforce, go to **Setup**
2. In Quick Find, search for **Custom Settings**
3. Click **Manage** next to **Google Sheets Config**
4. Click **New** (at the organization level)
5. Fill in the fields:
   - **Spreadsheet Id**: Paste your Google Spreadsheet ID
   - **Sheet Name**: Enter "Tasks" (or whatever you named your sheet)
   - **Access Token**: Paste your Google API access token
6. Click **Save**

#### Step D: Add Remote Site Setting

1. In Salesforce Setup, search for **Remote Site Settings**
2. Click **New Remote Site**
3. Enter the following:
   - **Remote Site Name**: Google_Sheets_API
   - **Remote Site URL**: `https://sheets.googleapis.com`
   - **Active**: Check the box
4. Click **Save**

### 5. Test the Application

1. Navigate to the page where you added the Task Manager component
2. Click **New Task** button
3. Fill in the task details:
   - Subject (required)
   - Description (optional)
   - Status (required)
   - Due Date (optional)
4. Click **Save**
5. Check your Google Sheet - the task should appear as a new row
6. Try editing the task and verify the sheet updates
7. Try creating multiple tasks

### 6. Run Apex Tests

To verify test coverage:

```bash
cd TaskManager
sf apex run test --test-level RunLocalTests --result-format human --output-dir ./test-results
```

Or in Salesforce UI:
1. Go to **Setup** > **Apex Test Execution**
2. Click **Select Tests**
3. Select all test classes (TaskControllerTest, TaskTriggerHandlerTest, GoogleSheetsServiceTest)
4. Click **Run**

Expected coverage: >75%

## Architecture

### Component Architecture

- **TaskController**: Handles CRUD operations for tasks, called by the LWC
- **TaskManager LWC**: User interface for task management
- **TaskTrigger**: Fires on Task insert/update
- **TaskTriggerHandler**: Processes trigger events and calls Google Sheets service
- **GoogleSheetsService**: Makes HTTP callouts to Google Sheets API
- **GoogleSheetsConfig__c**: Custom Setting to store API configuration

### Data Flow

1. User creates/updates task in LWC
2. LWC calls TaskController
3. TaskController performs DML operation
4. TaskTrigger fires
5. TaskTriggerHandler processes the event
6. GoogleSheetsService makes async callout to Google Sheets API
7. Google Sheet is updated with task data

## Troubleshooting

### Tasks not syncing to Google Sheets

1. **Check Debug Logs**:
   - Setup > Debug Logs
   - Create a debug log for your user
   - Perform a task create/update
   - Check the log for errors

2. **Verify Configuration**:
   - Ensure Custom Setting has all three fields populated
   - Verify Spreadsheet ID is correct
   - Check that Sheet Name matches exactly (case-sensitive)
   - Verify Access Token hasn't expired

3. **Check Remote Site Settings**:
   - Ensure `https://sheets.googleapis.com` is added and active

4. **API Permissions**:
   - Verify your Google account has edit access to the spreadsheet
   - Ensure Google Sheets API is enabled in Google Cloud Console

### Access Token Expired

If you see authentication errors:
1. Generate a new access token using OAuth 2.0 Playground
2. Update the Custom Setting with the new token
3. Try creating/updating a task again

### Component Not Visible

1. Ensure you've activated the Lightning Page
2. Check that the component is added to a visible region
3. Verify the component metadata has `isExposed` set to `true`

## Future Enhancements

- Implement OAuth 2.0 refresh token flow for persistent authentication
- Add bulk sync functionality
- Support for task deletion sync
- Add custom fields to sync
- Implement bidirectional sync (Google Sheets → Salesforce)
- Add configuration UI for Google Sheets settings
- Support multiple sheet tabs
- Add sync status indicators in UI

## Technical Notes

- Uses Salesforce's standard Task object
- Google Sheets API calls are asynchronous (@future) to avoid governor limits
- Test classes use HTTP callout mocks to avoid actual API calls
- Follows Salesforce best practices for trigger handlers
- Uses Lightning Data Service principles in LWC
- Error handling includes user-friendly toast messages

## Demo

### Screenshots

The Task Manager component includes:
- A data table showing all tasks with columns for Subject, Description, Status, Due Date, and Owner
- Action buttons for Edit and Delete on each row
- A "New Task" button to open the create modal
- Modal forms for creating and editing tasks
- Real-time updates after create/edit/delete operations

### Test Coverage

All test classes provide comprehensive coverage:
- **TaskControllerTest**: Tests all CRUD operations and error handling
- **TaskTriggerHandlerTest**: Tests trigger logic and field change detection
- **GoogleSheetsServiceTest**: Tests API callouts with mock responses

## Support

For issues or questions:
1. Check the Debug Logs in Salesforce
2. Verify all setup steps have been completed
3. Review the Troubleshooting section
4. Check that your Google API credentials are valid

## License

This project is created for demonstration purposes as part of a Salesforce developer assessment.
