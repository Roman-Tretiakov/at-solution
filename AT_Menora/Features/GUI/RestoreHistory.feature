@JN @MenoraTrading @RestoreHistory @ASK-9311
Feature: Restore conversation history from Event Store
       As a system user
       I want to restore missing conversation history from the database
       So that I can view complete dialogue records even when partial data is missing

@p1 @positive @smoke
Scenario: Access history restore functionality from conversation view
	Given User is on Contacts page
	And Contact has existing conversation history
	When User clicks "View" button for the contact
	And Conversation history modal opens
	Then "Restore history" button is available in the modal
	And Button is clearly visible and accessible

@p1 @positive
Scenario: Open history restore modal with options
	Given User is viewing conversation history for a contact
	When User clicks "Restore history" button
	Then "History restore" modal opens with title "Rebuild the conversation state from the Event Store"
	And Modal contains two restore options:
	| Option                  | Description                                              |
	| Cleanup before restore  | Existing records will be removed before replaying events |
	| Restore without cleanup | Add missing messages without removing existing ones      |
	And Both options are clearly explained

@p2 @positive
Scenario: Restore history with cleanup option
	Given Conversation history is incomplete (missing 5 messages)
	And User opens "History restore" modal
	When User selects "Cleanup before restore" option
	And Confirms the restoration process
	Then System removes all existing messages from the conversation view
	And Replays all events from Event Store for this dialog
	And Displays complete conversation history with all missing messages
	And Shows success message "History restored successfully"

@p2 @positive
Scenario: Restore history without cleanup option
	Given Conversation history is incomplete (missing 3 messages)
	And User opens "History restore" modal
	When User selects "Restore without cleanup" option
	And Confirms the restoration process
	Then System preserves existing messages in conversation view
	And Adds only missing messages from Event Store
	And Displays complete conversation history
	And Shows success message "Missing history added successfully"

@p3 @positive
Scenario: Verify complete history restoration from Event Store
	Given Dialog has 50 events in Event Store
	And Current conversation view shows only 40 messages
	When User performs history restoration with cleanup
	Then System retrieves all 50 events from database
	And Reconstructs complete conversation timeline
	And All 50 messages are displayed in correct chronological order
	And Message types are preserved (bot messages, contact messages, system events)

@p2 @negative
Scenario: Attempt history restore when no missing data exists
	Given Conversation history is already complete
	And No missing messages in Event Store
	When User attempts history restoration
	Then System detects no missing data
	And Shows message "No missing history found. Current view is complete."
	And No changes are made to conversation history

@p3 @positive
Scenario: Handle large conversation history restoration
	Given Dialog has 10,000+ events in Event Store
	When User performs history restoration
	Then System processes restoration within 2 minutes
	And UI remains responsive during processing
	And Progress indicator shows restoration status
	And All messages are loaded with proper pagination

@p2 @negative
Scenario: Handle Event Store connection issues during restoration
	Given User initiates history restoration process
	When Database connection fails during Event Store access
	Then System handles error gracefully
	And Shows appropriate error message "Unable to access Event Store. Please try again later."
	And Restoration process is safely aborted
	And No data corruption occurs

@p3 @positive
Scenario: Restore different message types and attachments
	Given Event Store contains various message types:
	| Message Type   | Included in Restoration |
	| Text messages  | Yes                     |
	| Images         | Yes                     |
	| Documents      | Yes                     |
	| Voice messages | Yes                     |
	| System events  | Yes                     |
	When User performs complete history restoration
	Then All message types are restored and displayed correctly
	And Attachments are accessible and downloadable
	And Message metadata (timestamps, sender) is preserved

@p2 @positive
Scenario: Cancel history restoration process
	Given User has opened "History restore" modal
	When User clicks "Cancel" button
	Then Modal closes without performing any restoration
	And Conversation history remains unchanged
	And No data modifications occur

@p3 @positive
Scenario: Audit logging of history restoration operations
	Given User performs history restoration
	When Restoration process completes
	Then System logs audit trail with details:
	| Information          | Logged                        |
	| User who performed   | Yes                           |
	| Contact ID           | Yes                           |
	| Restoration type     | Yes (cleanup/without cleanup) |
	| Timestamp            | Yes                           |
	| Messages restored    | Yes (count)                   |
	| Restoration duration | Yes                           |

@p2 @positive
Scenario: Restore history for multiple contacts sequentially
	Given Multiple contacts have incomplete conversation history
	When User restores history for Contact A
	And Then restores history for Contact B
	Then Both restoration processes complete successfully
	And No interference between different contact histories
	And Each contact's conversation view shows complete history

@p3 @positive
Scenario: Performance impact during concurrent history restorations
	Given Multiple users restoring history simultaneously
	When System processes concurrent restoration requests
	Then Each restoration operates independently
	And Database performance remains stable
	And No resource contention or deadlocks occur