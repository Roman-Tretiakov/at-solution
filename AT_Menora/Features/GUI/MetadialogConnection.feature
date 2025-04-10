@JN @MenoraTrading @Integration @MEN-24 @MetadialogConnection
Feature: Metadialog Connection
    As an authorized user of Menora-Trading system
    I want to connect to the Metadialog AI bot and communicate with it on the Playground page
    So that I can test the integration and communication flow between the system and the AI bot

@p1 @positive @smoke
Scenario: Successfully connect to Metadialog bot
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Playground page
	When I click the "Connect to Metadialog Bot" button
	Then The connection status should change to "Connected to Metadialog Bot"
	And The chat interface should be enabled for communication with the bot

@p1 @positive
Scenario: Successful connection establishment
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Playground page
	When I click the "Connect to Metadialog Bot" button
	Then The connection status should change to "Connected to Metadialog Bot"
	And The chat interface should be enabled for communication with the bot

@p2 @positive
Scenario: Sending messages to the connected Metadialog bot
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Playground page
	When I send a message to the connected Metadialog bot
	Then The Metadialog bot should respond with a relevant response
	And The conversation should continue smoothly

@p3 @positive
Scenario: Receiving responses from the connected Metadialog bot
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Playground page
	When I send a message to the connected Metadialog bot
	Then The Metadialog bot should respond with a relevant response
	And The conversation should continue smoothly

@p3 @positive
Scenario Outline: Connection stability under different network conditions
	Given User is logged into the Menora-Trading system
	And User navigates to the Playground page
	When User initiates connection to Metadialog AI bot under <network_condition>
	Then Connection remains <stability>

Examples:
	| network_condition | stability    |
	| good network      | stable       |
	| weak network      | unstable     |
	| no network        | disconnected |

@p2 @positive
Scenario: Send a message to the connected Metadialog bot
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Playground page
	When I send a message to the connected Metadialog bot
	Then The Metadialog bot should respond with a relevant response
	And The conversation should continue smoothly

@p3 @positive
Scenario: Receive a response from the Metadialog bot
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Playground page
	When I send a message to the connected Metadialog bot
	Then The Metadialog bot should respond with a relevant response
	And The conversation should continue smoothly

@p1 @negative
Scenario: Unsuccessful connection to Metadialog bot
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Playground page
	When I click the "Connect to Metadialog Bot" button
	Then The connection status should remain "Disconnected from Metadialog Bot"
	And An error message indicating failed connection should be displayed

@p2 @negative
Scenario: Disconnected from Metadialog bot
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Playground page
	When I click the "Disconnect from Metadialog Bot" button
	Then The connection status should change to "Disconnected from Metadialog Bot"
	And The chat interface should be disabled for communication with the bot

@p2 @negative
Scenario: Sending a message with unsupported language
	Given User is connected to Metadialog AI bot on Playground page
	When User sends a message in unsupported language "Klingon"
	Then AI bot responds with "Unsupported language" message

@p3 @negative
Scenario: No response from the disconnected Metadialog bot
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Playground page
	When I send a message to the disconnected Metadialog bot
	Then No response from the Metadialog bot should be received
	And The chat interface should remain disabled for communication with the bot

@p3 @negative
Scenario: Metadialog bot takes too long to respond
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Playground page
	When I send a message to the connected Metadialog bot
	And The Metadialog bot takes more than 30 seconds to respond
	Then A warning message indicating slow response should be displayed
	And The conversation may become less fluid

@p3 @negative
Scenario: Connection loss during communication
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Playground page
	When I am communicating with the connected Metadialog bot
	And The connection is lost
	Then The connection status should change to "Disconnected from Metadialog Bot"
	And The chat interface should be disabled for further communication with the bot

@p3 @negative
Scenario: Session timeout during communication
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Playground page
	When I am communicating with the connected Metadialog bot
	And I stay idle on the page for more than the session timeout period
	Then I should be prompted to reauthenticate due to session expiration
	And The connection status should change to "Disconnected from Metadialog Bot"
	And The chat interface should be disabled for further communication with the bot

@p3 @positive
Scenario: Metadialog bot becomes unresponsive
	Given I am logged into the Menora-Trading system as an admin
	And I have navigated to the Playground page
	When I am communicating with the connected Metadialog bot
	And The Metadialog bot stops responding
	Then A warning message indicating unresponsiveness should be displayed
	And The conversation should be terminated
