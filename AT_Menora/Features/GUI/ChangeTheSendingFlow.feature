@JN @MenoraTrading @ChangeTheSendingFlow @MEN-369
Feature: Change the sending flow to pipeline approach
       As a marketing operator
       I want messages to be sent through a controlled pipeline
       So that we can better manage timing and handle failures gracefully

@p1 @positive @smoke
Scenario Outline: Successful message immediate sending through new pipeline
	Given Contacts with valid phone numbers exist
	And The Contacts have accessible <messenger_name> messenger
	When Operator initiates mass sending campaign through pipeline:
	| Parameter              | Result       |
	| Scheduling             | immediate    |
	| Final delivery attempt | Message sent |
	Then The contacts are marked as "Succeded" in Scheduled activities details
Examples:
	| messenger_name |
	| Telegram       |
	| Viber          |
	| WhatsApp       |

@p1 @positive @smoke
Scenario Outline: Successful message scheduled sending through new pipeline
	Given Contacts with valid phone numbers exist
	And The Contacts have accessible <messenger_name> messenger
	When Operator initiates mass sending campaign through pipeline:
	| Parameter              | Result       |
	| Scheduling             | scheduled    |
	| Final delivery attempt | Message sent |
	Then The contacts are marked as "Succeded" in Scheduled activities details
Examples:
	| messenger_name |
	| Telegram       |
	| Viber          |
	| WhatsApp       |

@p1 @positive
Scenario Outline: Attempt to send to phone number where messenger is not defined
	Given Contacts with valid phone numbers exist
	And The Contacts have no accessible <messenger_name> messenger
	When Operator initiates mass sending campaign through pipeline:
	| Parameter              | Result       |
	| Scheduling             | immidiate    |
	| Final delivery attempt | Message sent |
	Then The contacts are marked as "Warning" in Scheduled activities details
	And Errors contain following text for each contact
	| text                                       |
	| Messenger telegram not defined for contact |
Examples:
	| messenger_name |
	| Telegram       |
	| Viber          |
	| WhatsApp       |

@p2 @positive
Scenario: Campaign progress tracking
	Given Campaign with 100 contacts initiated
	When Pipeline processes contacts
	Then System displays real-time statistics:
	| Metric            | Value |
	| Validated         | 100   |
	| SIM assigned      | 95    |
	| Scheduled         | 95    |
	| Successfully sent | 0     |
	And Updates metrics as contacts progress through pipeline