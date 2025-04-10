@JN @MenoraTrading @Integration @MEN-25 @ViberBotSettings
Feature: Viber bot settings

As an authorized user of the Menora-Trading system
  I want to integrate with the Viber API
  So that I can send messages to contacts registered on Viber

@p1 @positive @smoke
Scenario: Successful configuration of Viber bot settings
	Given I am logged into the admin panel as an administrator
	When I navigate to the Viber bot settings page
	And I enter valid API credentials for AI Metadialog integration
	And I save the settings
	Then The Viber bot settings should be successfully saved
	And A confirmation message should be displayed

@p2 @positive
Scenario: Verification of Viber bot settings after successful configuration
	Given I have previously configured the Viber bot settings
	When I navigate to the Viber bot settings page
	Then The previously entered API credentials should be pre-filled
	And The save button should be disabled until changes are made

@p1 @negative
Scenario: Incorrect API credentials provided during configuration
	Given I am logged into the admin panel as an administrator
	When I navigate to the Viber bot settings page
	And I enter invalid API credentials for AI Metadialog integration
	And I save the settings
	Then An error message indicating incorrect API credentials should be displayed
	And The Viber bot settings should not be saved

@p2 @negative
Scenario: Missing required fields during configuration
	Given I am logged into the admin panel as an administrator
	When I navigate to the Viber bot settings page
	And I leave one or more required fields blank
	And I attempt to save the settings
	Then An error message indicating missing required fields should be displayed
	And The Viber bot settings should not be saved

@p3 @negative
Scenario: Insufficient permissions to access Viber bot settings
	Given I am logged into the admin panel as a regular user without administrative privileges
	When I try to navigate to the Viber bot settings page
	Then An error message indicating insufficient permissions should be displayed
	And Access to the Viber bot settings page should be denied

@p3 @negative
Scenario: Maximum length exceeded for API credentials field
	Given I am logged into the admin panel as an administrator
	When I navigate to the Viber bot settings page
	And I enter API credentials exceeding the maximum allowed length
	And I save the settings
	Then An error message indicating the maximum length exceeded should be displayed
	And The Viber bot settings should not be saved

@p3 @negative
Scenario: Special characters in API credentials field
	Given I am logged into the admin panel as an administrator
	When I navigate to the Viber bot settings page
	And I enter API credentials containing special characters
	And I save the settings
	Then An error message indicating invalid characters should be displayed
	And The Viber bot settings should not be saved
