@JN @MenoraTrading @Integration @MEN-11 @MetadialogConnection
Feature: IntegrationWithViber
    As an authorized user of Menora-Trading system
    I want to integrate with Viber API so that I can send messages to partners via Viber
    So that I can effectively communicate with our partners through Viber

@p1 @positive @smoke
Scenario: Successfully send a message to a contact via Viber
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click on a specific contact in the Contacts table
	And I click the "Send Message via Viber" button
	Then The message should be sent to the contact's Viber number
	And The Viber API should return a successful delivery status

@p2 @positive
Scenario: Verify sending messages to multiple contacts
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I select multiple contacts in the Contacts table
	And I click the "Send Messages via Viber" button
	Then The messages should be sent to each selected contact's Viber number
	And The Viber API should return successful delivery statuses for each contact

@p3 @positive
Scenario: Confirm successful delivery
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click on a specific contact in the Contacts table
	And I click the "Send Message via Viber" button
	Then The message should be sent to the contact's Viber number
	And The Viber API should return a successful delivery status
	And The delivery status should be reflected in the Contacts table

@p3 @positive
Scenario Outline: Message delivery under various network conditions
	Given User is logged into the Menora-Trading system
	And User has a list of Viber-registered contacts
	When User initiates a message broadcast under <network_condition>
	Then Message delivery is <outcome>
Examples:
	| network_condition | outcome      |
	| good network      | successful   |
	| weak network      | delayed      |
	| no network        | unsuccessful |

@p1 @negative
Scenario: Broadcast failure due to invalid API token
	Given User is logged into the Menora-Trading system
	And User has a list of Viber-registered contacts
	When User initiates a message broadcast with an invalid API token
	Then Message broadcast fails
	And Error message "Invalid API token" is displayed

@p2 @negative
Scenario: Sending a message to a non-Viber contact
	Given User is logged into the Menora-Trading system
	And User selects a non-Viber-registered contact
	When User sends a message "Hello, Partner!" to the contact
	Then Message sending fails
	And Error message "Contact not registered on Viber" is displayed

@p2 @negative
Scenario: Failure to send a message due to invalid Viber number
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click on a specific contact in the Contacts table
	And I click the "Send Message via Viber" button
	But the contact's Viber number is invalid
	Then An error message indicating invalid Viber number should be displayed
	And The message should not be sent

@p3 @negative
Scenario: Viber API returns an error
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click on a specific contact in the Contacts table
	And I click the "Send Message via Viber" button
	But the Viber API returns an error
	Then An error message indicating a problem with the Viber API should be displayed
	And The message should not be sent

@p3 @negative
Scenario: Contact does not have a Viber account
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click on a specific contact in the Contacts table
	And I click the "Send Message via Viber" button
	But the contact does not have a Viber account
	Then An error message indicating the contact does not have a Viber account should be displayed
	And The message should not be sent

@p3 @negative
Scenario: Message broadcast with unsupported message format
	Given User is logged into the Menora-Trading system
	And User selects a Viber-registered contact
	When User sends a message with an unsupported format "GIF"
	Then Message sending fails
	And Error message "Unsupported message format" is displayed

@p3 @positive
Scenario: Viber API is temporarily unavailable
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click on a specific contact in the Contacts table
	And I click the "Send Message via Viber" button
	But the Viber API is temporarily unavailable
	Then An error message indicating the Viber API is temporarily unavailable should be displayed
	And The message should not be sent

@p3 @positive
Scenario: Contact has multiple Viber accounts
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click on a specific contact in the Contacts table
	And I click the "Send Message via Viber" button
	But the contact has multiple Viber accounts
	Then An error message indicating the ambiguity of choosing a Viber account should be displayed
	And The message should not be sent until the user selects a specific Viber account

@p1 @positive
Scenario: Successful sending a message via Viber
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I click on a specific contact in the Contacts table
	And I click the "Send Message via Viber" button
	Then The message should be sent to the contact's Viber number
	And The Viber API should return a successful delivery status

@p2 @positive
Scenario: Sending messages to multiple contacts
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Contacts page
	When I select multiple contacts in the Contacts table
	And I click the "Send Messages via Viber" button
	Then The messages should be sent to each selected contact's Viber number
	And The Viber API should return successful delivery statuses for each contact