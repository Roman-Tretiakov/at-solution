@JN @MenoraTrading @CreateRead-OnlyUserRole
Feature: Create Read-Only User Role
       As a system administrator
       I want to create a read-only user role with restricted access
       So that users can view information without modifying or deleting data

@p1 @positive @smoke
Scenario: Read-only user can view contacts table
	Given User with "Read-Only" role is logged in
	When User navigates to Contacts page
	Then Contacts table is displayed with all data
	And All view-only functionalities are available:
	| Functionality   | Available |
	| View contacts   | Yes       |
	| Filter contacts | Yes       |
	| Sort contacts   | Yes       |
	And All modification buttons are hidden or disabled

@p1 @positive
Scenario: Read-only user cannot edit contacts
	Given User with "Read-Only" role is on Contacts page
	When User attempts to edit any contact
	Then Edit functionality is disabled
	And Context menu does not show "Edit" option
	And System displays "Read-only access" message if attempted

@p1 @positive
Scenario: Read-only user can view contact conversations
	Given User with "Read-Only" role is on Contacts page
	When User selects "View messages" for a contact
	Then Conversation history is displayed in read-only mode
	And Copy functionality is available
	And Reply/send message options are disabled

@p2 @positive
Scenario: Read-only user can view contact phone numbers
	Given User with "Read-Only" role is on Contacts page
	When User clicks on phone number field
	Then Phone number is displayed
	And Call/SMS initiation buttons are disabled
	And Number can be copied to clipboard

@p2 @positive
Scenario: Read-only user can view contact details
	Given User with "Read-Only" role is on Contacts page
	When User opens contact details view
	Then All contact information is displayed:
	| Information Type | Visible |
	| Full Name        | Yes     |
	| Position         | Yes     |
	| Status           | Yes     |
	| EDRPOU           | Yes     |
	| KVED             | Yes     |
	| Created At       | Yes     |
	And Edit/Save buttons are disabled

@p1 @positive
Scenario: Read-only user can follow notification links to contacts
	Given User receives Telegram notification with contact link
	When User clicks the notification link
	Then System opens Contacts page
	And Focuses on the specific contact
	And Contact details are displayed in read-only mode

@p1 @negative
Scenario: Read-only user cannot access other system tabs
	Given User with "Read-Only" role is logged in
	Then Only Contacts tab is available in navigation
	And Other tabs are hidden or disabled:
	| Tab Name  | Accessible |
	| Prices    | No         |
	| Leads     | No         |
	| Analytics | No         |
	| Settings  | No         |
	| Testing   | No         |
	And Attempting to access restricted tabs shows "Access denied"

@p2 @negative
Scenario: Read-only user cannot create new contacts
	Given User with "Read-Only" role is on Contacts page
	When User looks for "Create" button
	Then Create button is hidden or disabled
	And Import functionality is unavailable

@p2 @negative
Scenario: Read-only user cannot delete contacts
	Given User with "Read-Only" role is on Contacts page
	When User attempts to select contacts for deletion
	Then Selection checkboxes are disabled or hidden
	And Delete button is not available
	And Bulk operations are disabled

@p3 @positive
Scenario: Read-only user can use all filter options
	Given User with "Read-Only" role is on Contacts page
	When User applies various filters:
	| Filter Type       | Available |
	| Status filter     | Yes       |
	| Date range filter | Yes       |
	| EDRPOU filter     | Yes       |
	| KVED filter       | Yes       |
	Then Filter results are displayed correctly
	And Filter functionality works in read-only mode

@p3 @positive
Scenario: Read-only user can use sorting functionality
	Given User with "Read-Only" role is on Contacts page
	When User sorts by different columns:
	| Column Name   | Sortable |
	| Full Name     | Yes      |
	| Status        | Yes      |
	| Created At    | Yes      |
	| Phone Numbers | Yes      |
	Then Sorting works correctly
	And Data is displayed in sorted order

@p2 @negative
Scenario: Read-only user cannot change contact status
	Given User with "Read-Only" role is viewing contact
	When User attempts to change contact status
	Then Status dropdown is disabled
	And Status change options are unavailable
	And System prevents status modifications

@p3 @positive
Scenario: Read-only user session maintains permissions
	Given User with "Read-Only" role is actively using system
	When User refreshes page or navigates
	Then Read-only permissions are maintained
	And No elevation of privileges occurs
	And All restrictions remain in place

@p2 @negative
Scenario: Read-only user cannot access API endpoints directly
	Given User with "Read-Only" role
	When User attempts direct API calls to modify endpoints:
	| Endpoint Type         | Allowed |
	| POST /contacts        | No      |
	| PUT /contacts/{id}    | No      |
	| DELETE /contacts/{id} | No      |
	Then API returns 403 Forbidden status	
	And Changes are not executed