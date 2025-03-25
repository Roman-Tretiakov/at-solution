@JN @MenoraTrading @Contacts @MEN-246
Feature: Tracking the Start of Communication with the Bot for a Contact
    As a system administrator
    I want to track when communication with a contact is initiated
    So that I can analyze bot interaction patterns and user actions

@p1 @positive @smoke
Scenario: Record user-initiated communication start for single contact
	Given User with UUID 'user-123' is authorized in the system
	And Contact with ID 'contact-456' exists with status "Not Defined"
	When User starts communication with contact 'contact-456' via context menu
	Then System records a start event with details:
	| parameter      | value                |
	| action_type    | START_CONVERSATION   |
	| contact_id     | contact-456          |
	| initiator_type | USER                 |
	| initiator_id   | user-123             |
	| messenger_type | <selected_messenger> |
	| sim_card_id    | <selected_sim>       |
	| timestamp      | not null             |
	And Response status from endpoint '/api/v1/system-action/user-123' is 200
	And Event is stored in analytics database with correct correlation ID

@p1 @positive @smoke
Scenario: Record system-initiated communication start from lead conversion
	Given Lead with phone '+380991234567' converts to contact 'contact-789'
	When System automatically initiates bot communication
	Then System records a start event with details:
	| parameter      | value              |
	| action_type    | START_CONVERSATION |
	| contact_id     | contact-789        |
	| initiator_type | SYSTEM             |
	| initiator_id   | lead-converter     |
	| timestamp      | not null           |
	And Response status from endpoint '/api/v1/system-action/lead-converter' is 200

@p2 @positive
Scenario: Verify timestamp accuracy in start event
	Given System clock is synchronized with NTP server
	When Communication starts at "2025-03-25T14:30:00Z"
	Then Recorded event timestamp matches "2025-03-25T14:30:00Z" ±1 second
	And Timestamp includes timezone information

@p2 @negative
Scenario: Handle failed event recording
	Given Analytics service is unavailable
	When User starts communication with any contact
	Then System retries recording 3 times with exponential backoff
	And UI shows warning "Analytics data may be delayed"
	And Operation continues normally after failed recording attempts

@p3 @positive
Scenario: Verify event payload for bulk communication start
	Given User selects 5 contacts for bulk messaging
	When User initiates bulk communication via Telegram using SIM-987654
	Then System records 5 separate start events with:
	| common_field   | value      |
	| initiator_type | USER       |
	| messenger_type | telegram   |
	| sim_card_id    | SIM-987654 |
	And Each event has unique:
	| field          |
	| contact_id     |
	| timestamp      |
	| correlation_id |

@p3 @positive
Scenario: Verify event metadata completeness
	Given Communication is started with any valid contact
	When Event is recorded
	Then Event contains all required metadata:
	| field       |
	| api_version |
	| user_agent  |
	| ip_address  |
	| request_id  |
	| session_id  |