@JN @MenoraTrading @Contacts @MEN-245
Feature: TrackingStatusChangesToTookInWorkForAContact
    As a system administrator
    I want to track when communication with a contact is initiated
    So that I can analyze bot interaction patterns and user actions

@p1 @positive @smoke
Scenario: Record user-initiated take in work for single contact
	Given User with UUID 'user-123' is authorized in the system
	And Contact with ID 'contact-456' exists with status "Not Defined"
	When User change status the contact to "Took in Work" via context menu
	Then System records a changr status event with details:
	| parameter      | value                |
	| action_type    | TOOK_IN_WORK         |
	| contact_id     | contact-456          |
	| initiator_id   | user-123             |
	| messenger_type | <selected_messenger> |
	| timestamp      | not null             |
	And Response status from endpoint '/api/v1/system-action/user-123' is 200
	And Event is stored in analytics database with correct correlation ID

@p2 @positive
Scenario: Verify timestamp accuracy in change status event
	Given System clock is synchronized with NTP server
	When Contact status changed to "Took in Work" at "unique current time"
	Then Recorded event timestamp matches "used unique current time" ±1 second
	And Timestamp includes timezone information